"""
VyaparIQ Daily Summary Recalculation Edge Function
Recalculates daily summaries from source transactions
"""
import os
import json
from datetime import datetime, date, timedelta
from typing import Dict, List, Any, Optional
from supabase import create_client, Client
from pydantic import BaseModel, Field


class DailySummaryRequest(BaseModel):
    business_id: str
    specific_date: Optional[str] = None  # If provided, recalculate only this date
    recalculate_all: bool = False


class DailySummaryResponse(BaseModel):
    success: bool
    processed_dates: List[str] = Field(default_factory=list)
    error: Optional[str] = None


def get_supabase_client() -> Client:
    url = os.environ.get("SUPABASE_URL")
    key = os.environ.get("SUPABASE_SERVICE_ROLE_KEY")
    if not url or not key:
        raise ValueError("Missing Supabase credentials")
    return create_client(url, key)


def recalculate_daily_summary(supabase: Client, business_id: str, summary_date: date) -> bool:
    """Recalculate daily summary for a specific date"""
    date_str = summary_date.isoformat()
    
    try:
        # Get transactions for the day
        response = supabase.table("sales_transactions").select(
            "gross_amount_paise, discount_paise, refund_paise, net_amount_paise"
        ).eq("business_id", business_id).eq("transaction_date", date_str).execute()
        
        if hasattr(response, "error") and response.error:
            raise Exception(f"Failed to fetch transactions: {response.error}")
        
        transactions = response.data
        
        total_sales = 0
        total_orders = len(transactions)
        total_discounts = 0
        total_refunds = 0
        net_sales = 0
        
        for t in transactions:
            total_sales += t.get("gross_amount_paise", 0)
            total_discounts += t.get("discount_paise", 0)
            total_refunds += t.get("refund_paise", 0)
            net_sales += t.get("net_amount_paise", 0)
        
        # Customer count is only set when a consented customer identifier exists
        total_customers = None
        
        # Determine data completeness
        data_completeness = "complete" if total_orders > 0 else "partial"
        
        # Upsert daily summary
        summary_data = {
            "business_id": business_id,
            "summary_date": date_str,
            "total_sales_paise": total_sales,
            "total_orders": total_orders,
            "total_discounts_paise": total_discounts,
            "total_refunds_paise": total_refunds,
            "net_sales_paise": net_sales,
            "total_customers": total_customers,
            "data_completeness": data_completeness,
            "calculated_at": datetime.utcnow().isoformat(),
        }
        
        upsert_response = supabase.table("daily_summaries").upsert(
            summary_data, on_conflict="business_id,summary_date"
        ).execute()
        
        if hasattr(upsert_response, "error") and upsert_response.error:
            raise Exception(f"Failed to upsert daily summary: {upsert_response.error}")
        
        return True
        
    except Exception as e:
        print(f"Error recalculating {date_str}: {e}")
        return False


def process_daily_summary(request: DailySummaryRequest) -> DailySummaryResponse:
    """Main daily summary processing function"""
    supabase = get_supabase_client()
    processed = []
    
    try:
        if request.specific_date:
            # Recalculate specific date
            target_date = datetime.fromisoformat(request.specific_date).date()
            success = recalculate_daily_summary(supabase, request.business_id, target_date)
            if success:
                processed.append(request.specific_date)
        
        elif request.recalculate_all:
            # Get all unique dates with transactions
            response = supabase.table("sales_transactions").select("transaction_date").eq(
                "business_id", request.business_id
            ).execute()
            
            if hasattr(response, "error") and response.error:
                raise Exception(f"Failed to fetch transaction dates: {response.error}")
            
            dates = set()
            for row in response.data:
                try:
                    dates.add(datetime.fromisoformat(row["transaction_date"]).date())
                except Exception:
                    pass
            
            # Recalculate each date
            for d in sorted(dates):
                success = recalculate_daily_summary(supabase, request.business_id, d)
                if success:
                    processed.append(d.isoformat())
        
        else:
            # Default: recalculate last 7 days
            end_date = date.today()
            start_date = end_date - timedelta(days=7)
            
            current = start_date
            while current <= end_date:
                success = recalculate_daily_summary(supabase, request.business_id, current)
                if success:
                    processed.append(current.isoformat())
                current += timedelta(days=1)
        
        return DailySummaryResponse(success=True, processed_dates=processed)
        
    except Exception as e:
        return DailySummaryResponse(success=False, error=str(e))


def _verify_admin(supabase: Client, req) -> str:
    auth_header = (getattr(req, "headers", None) or {}).get("authorization") or ""
    if not auth_header.lower().startswith("bearer "):
        raise PermissionError("Missing Bearer token")
    token = auth_header.split(" ", 1)[1].strip()
    user_res = supabase.auth.get_user(token)
    caller = getattr(user_res, "user", None)
    if caller is None:
        raise PermissionError("Invalid caller session")
    profile = supabase.table("users").select("role,account_status").eq("id", caller.id).single().execute()
    data = getattr(profile, "data", None) or {}
    if data.get("role") != "admin" or data.get("account_status") != "active":
        raise PermissionError("Active Super Admin privileges required")
    return caller.id


def main(req):
    """Entry point for Edge Function"""
    try:
        supabase = get_supabase_client()
        _verify_admin(supabase, req)
        body = req.json()
        request = DailySummaryRequest(**body)
        result = process_daily_summary(request)
        return {"statusCode": 200, "body": result.model_dump()}
    except PermissionError as e:
        return {"statusCode": 403, "body": {"success": False, "error": str(e)}}
    except Exception as e:
        return {"statusCode": 500, "body": {"success": False, "error": str(e)}}


if __name__ == "__main__":
    import sys
    from datetime import timedelta
    if len(sys.argv) > 1:
        with open(sys.argv[1]) as f:
            body = json.load(f)
        request = DailySummaryRequest(**body)
        result = process_daily_summary(request)
        print(json.dumps(result.model_dump(), indent=2))