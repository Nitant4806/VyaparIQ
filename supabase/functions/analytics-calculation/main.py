"""
VyaparIQ Analytics Calculation Edge Function
Performs heavy analytics calculations server-side
"""
import os
import json
from datetime import datetime, timedelta
from typing import Dict, List, Any, Optional
from supabase import create_client, Client
from pydantic import BaseModel, Field
import pandas as pd
import numpy as np


class AnalyticsRequest(BaseModel):
    business_id: str
    start_date: str
    end_date: str
    previous_start_date: Optional[str] = None
    previous_end_date: Optional[str] = None
    calculation_type: str = "full"  # full, sales, product, profitability, highlights


class AnalyticsResponse(BaseModel):
    success: bool
    data: Optional[Dict[str, Any]] = None
    error: Optional[str] = None


def get_supabase_client() -> Client:
    url = os.environ.get("SUPABASE_URL")
    key = os.environ.get("SUPABASE_SERVICE_ROLE_KEY")
    if not url or not key:
        raise ValueError("Missing Supabase credentials")
    return create_client(url, key)


def get_daily_summaries(supabase: Client, business_id: str, start_date: str, end_date: str) -> pd.DataFrame:
    """Fetch daily summaries as DataFrame"""
    response = supabase.table("daily_summaries").select("*").eq(
        "business_id", business_id
    ).gte("summary_date", start_date).lte("summary_date", end_date).order("summary_date").execute()
    
    if hasattr(response, "error") and response.error:
        raise Exception(f"Failed to fetch daily summaries: {response.error}")
    
    df = pd.DataFrame(response.data)
    if not df.empty:
        df["summary_date"] = pd.to_datetime(df["summary_date"])
    return df


def get_sales_transactions(supabase: Client, business_id: str, start_date: str, end_date: str) -> pd.DataFrame:
    """Fetch sales transactions as DataFrame"""
    response = supabase.table("sales_transactions").select("*").eq(
        "business_id", business_id
    ).gte("transaction_date", start_date).lte("transaction_date", end_date).execute()
    
    if hasattr(response, "error") and response.error:
        raise Exception(f"Failed to fetch transactions: {response.error}")
    
    df = pd.DataFrame(response.data)
    if not df.empty:
        df["transaction_date"] = pd.to_datetime(df["transaction_date"])
    return df


def get_sales_items(supabase: Client, business_id: str, start_date: str, end_date: str) -> pd.DataFrame:
    """Fetch sales items with product info filtered by transaction_date"""
    response = supabase.table("sales_items").select(
        "*, products(unit_cost_paise), sales_transactions!inner(transaction_date)"
    ).eq("business_id", business_id).gte(
        "sales_transactions.transaction_date", start_date
    ).lte("sales_transactions.transaction_date", end_date).execute()
    
    if hasattr(response, "error") and response.error:
        raise Exception(f"Failed to fetch sales items: {response.error}")
    
    return pd.DataFrame(response.data)


def get_expenses(supabase: Client, business_id: str, start_date: str, end_date: str) -> pd.DataFrame:
    """Fetch expenses"""
    response = supabase.table("expenses").select("*").eq(
        "business_id", business_id
    ).gte("expense_date", start_date).lte("expense_date", end_date).execute()
    
    if hasattr(response, "error") and response.error:
        raise Exception(f"Failed to fetch expenses: {response.error}")
    
    return pd.DataFrame(response.data)


def calculate_sales_analytics(df_summaries: pd.DataFrame, df_prev: Optional[pd.DataFrame] = None) -> Dict[str, Any]:
    """Calculate sales analytics from daily summaries"""
    if df_summaries.empty:
        return {
            "gross_sales_paise": 0,
            "net_sales_paise": 0,
            "total_orders": 0,
            "average_order_value_paise": 0,
            "daily_sales_average_paise": 0,
            "weekly_revenue_paise": 0,
            "monthly_revenue_paise": 0,
            "revenue_growth_percent": 0.0,
            "total_discounts_paise": 0,
            "total_refunds_paise": 0,
            "payment_method_breakdown": {},
            "daily_trend": {},
            "weekday_comparison": {},
        }
    
    gross_sales = int(df_summaries["total_sales_paise"].sum())
    net_sales = int(df_summaries["net_sales_paise"].sum())
    total_orders = int(df_summaries["total_orders"].sum())
    total_discounts = int(df_summaries["total_discounts_paise"].sum())
    total_refunds = int(df_summaries["total_refunds_paise"].sum())
    
    days = len(df_summaries)
    daily_avg = net_sales // days if days > 0 else 0
    aov = net_sales // total_orders if total_orders > 0 else 0
    
    # Daily trend
    daily_trend = df_summaries.set_index("summary_date")["net_sales_paise"].to_dict()
    daily_trend = {k.strftime("%Y-%m-%d"): int(v) for k, v in daily_trend.items()}
    
    # Weekday comparison
    df_summaries["weekday"] = df_summaries["summary_date"].dt.day_name()
    weekday_comp = df_summaries.groupby("weekday")["net_sales_paise"].sum().to_dict()
    weekday_comp = {k: int(v) for k, v in weekday_comp.items()}
    
    # Growth calculation
    revenue_growth = 0.0
    if df_prev is not None and not df_prev.empty:
        prev_net = int(df_prev["net_sales_paise"].sum())
        if prev_net > 0:
            revenue_growth = ((net_sales - prev_net) / prev_net) * 100
    
    return {
        "gross_sales_paise": gross_sales,
        "net_sales_paise": net_sales,
        "total_orders": total_orders,
        "average_order_value_paise": aov,
        "daily_sales_average_paise": daily_avg,
        "weekly_revenue_paise": net_sales,
        "monthly_revenue_paise": net_sales,
        "revenue_growth_percent": round(revenue_growth, 2),
        "total_discounts_paise": total_discounts,
        "total_refunds_paise": total_refunds,
        "payment_method_breakdown": {},
        "daily_trend": daily_trend,
        "weekday_comparison": weekday_comp,
    }


def calculate_product_analytics(df_items: pd.DataFrame) -> Dict[str, Any]:
    """Calculate product analytics from sales items"""
    if df_items.empty:
        return {
            "top_products": [],
            "bottom_products": [],
            "total_products_sold": 0,
            "total_revenue_paise": 0,
            "average_selling_price_paise": 0,
            "category_breakdown": {},
        }
    
    # Extract unit cost from products JSON
    def extract_unit_cost(row):
        products = row.get("products")
        if isinstance(products, dict):
            return products.get("unit_cost_paise")
        elif isinstance(products, list) and products:
            return products[0].get("unit_cost_paise")
        return None
    
    df_items["unit_cost_paise"] = df_items.apply(extract_unit_cost, axis=1)
    
    # Fill missing grouping keys so rows with null product_id or category aren't dropped
    df_items["product_id"] = df_items["product_id"].fillna("unlinked")
    df_items["category"] = df_items["category"].fillna("Uncategorized")
    
    # Aggregate by product
    agg = df_items.groupby(["product_id", "product_name", "category"], dropna=False).agg(
        quantity_sold=("quantity", "sum"),
        revenue_paise=("line_total_paise", "sum"),
        discount_paise=("discount_paise", "sum"),
        unit_price_paise=("unit_price_paise", "mean"),
        unit_cost_paise=("unit_cost_paise", "first"),
    ).reset_index()
    
    agg["average_price_paise"] = (agg["revenue_paise"] / agg["quantity_sold"]).round().astype(int)
    
    # Contribution margin
    agg["contribution_margin_paise"] = None
    agg["contribution_margin_percent"] = None
    mask = agg["unit_cost_paise"].notna()
    agg.loc[mask, "contribution_margin_paise"] = (
        agg.loc[mask, "revenue_paise"] - agg.loc[mask, "quantity_sold"] * agg.loc[mask, "unit_cost_paise"]
    )
    agg.loc[mask, "contribution_margin_percent"] = (
        agg.loc[mask, "contribution_margin_paise"] / agg.loc[mask, "revenue_paise"] * 100
    ).round(2)
    
    # Sort by revenue
    agg = agg.sort_values("revenue_paise", ascending=False)
    
    top_products = agg.head(10).to_dict("records")
    bottom_products = agg.tail(5).to_dict("records")
    
    # Convert numpy types
    for prod in top_products + bottom_products:
        for k, v in prod.items():
            if isinstance(v, (np.integer, np.floating)):
                prod[k] = float(v) if isinstance(v, np.floating) else int(v)
    
    total_products = int(agg["quantity_sold"].sum())
    total_revenue = int(agg["revenue_paise"].sum())
    avg_price = total_revenue // total_products if total_products > 0 else 0
    
    # Category breakdown
    cat_breakdown = agg.groupby("category")["revenue_paise"].sum().to_dict()
    cat_breakdown = {k: int(v) for k, v in cat_breakdown.items()}
    
    return {
        "top_products": top_products,
        "bottom_products": bottom_products,
        "total_products_sold": total_products,
        "total_revenue_paise": total_revenue,
        "average_selling_price_paise": avg_price,
        "category_breakdown": cat_breakdown,
    }


def calculate_profitability(df_items: pd.DataFrame, df_expenses: pd.DataFrame) -> Dict[str, Any]:
    """Calculate profitability analytics"""
    total_revenue = 0
    total_cogs = 0
    items_with_cost = 0
    
    if not df_items.empty:
        def extract_unit_cost(row):
            products = row.get("products")
            if isinstance(products, dict):
                return products.get("unit_cost_paise")
            elif isinstance(products, list) and products:
                return products[0].get("unit_cost_paise")
            return None
        
        df_items["unit_cost_paise"] = df_items.apply(extract_unit_cost, axis=1)
        
        for _, row in df_items.iterrows():
            line_total = row["line_total_paise"]
            total_revenue += line_total
            
            unit_cost = row["unit_cost_paise"]
            if pd.notna(unit_cost):
                qty = row["quantity"]
                total_cogs += unit_cost * qty
                items_with_cost += 1
    
    has_sufficient_cost_data = items_with_cost > 0 and items_with_cost == len(df_items) if not df_items.empty else False
    
    gross_profit = total_revenue - total_cogs
    gross_margin = (gross_profit / total_revenue * 100) if total_revenue > 0 else 0.0
    
    # Operating expenses
    operating_expenses = {}
    total_opex = 0
    if not df_expenses.empty:
        for _, row in df_expenses.iterrows():
            cat = row["expense_category"]
            amt = row["amount_paise"]
            operating_expenses[cat] = operating_expenses.get(cat, 0) + amt
            total_opex += amt
    
    estimated_operating_profit = None
    operating_margin = None
    if has_sufficient_cost_data:
        estimated_operating_profit = gross_profit - total_opex
        operating_margin = (estimated_operating_profit / total_revenue * 100) if total_revenue > 0 else None
    
    food_cost_percent = None
    if has_sufficient_cost_data and total_revenue > 0:
        food_cost_percent = (total_cogs / total_revenue * 100)
    
    return {
        "gross_profit_paise": gross_profit,
        "gross_margin_percent": round(gross_margin, 2),
        "contribution_margin_paise": gross_profit,
        "food_cost_percent": round(food_cost_percent, 2) if food_cost_percent is not None else None,
        "operating_expenses": operating_expenses,
        "estimated_operating_profit_paise": estimated_operating_profit,
        "operating_margin_percent": round(operating_margin, 2) if operating_margin is not None else None,
        "has_sufficient_cost_data": has_sufficient_cost_data,
    }


def calculate_highlights(df_summaries: pd.DataFrame) -> Dict[str, Any]:
    """Calculate business highlights"""
    if df_summaries.empty:
        return {"highlights": [], "top_performing_day": None, "worst_performing_day": None}
    
    # Top/worst days
    sorted_by_revenue = df_summaries.sort_values("net_sales_paise", ascending=False)
    top_day = sorted_by_revenue.iloc[0]
    bottom_day = sorted_by_revenue.iloc[-1]
    
    top_day_name = top_day["summary_date"].strftime("%A")
    bottom_day_name = bottom_day["summary_date"].strftime("%A")
    
    highlights = [
        f"Top performing day: {top_day_name} (₹{top_day['net_sales_paise']/100:,.0f})",
        f"Lowest performing day: {bottom_day_name} (₹{bottom_day['net_sales_paise']/100:,.0f})",
    ]
    
    # Growth trend (first week vs last week)
    start_date = df_summaries["summary_date"].min()
    end_date = df_summaries["summary_date"].max()
    
    first_week = df_summaries[df_summaries["summary_date"] <= start_date + timedelta(days=6)]
    last_week = df_summaries[df_summaries["summary_date"] >= end_date - timedelta(days=6)]
    
    if len(first_week) > 0 and len(last_week) > 0:
        first_avg = first_week["net_sales_paise"].mean()
        last_avg = last_week["net_sales_paise"].mean()
        
        if first_avg > 0:
            if last_avg > first_avg:
                pct = ((last_avg - first_avg) / first_avg * 100)
                highlights.append(f"Revenue trending upward: +{pct:.1f}% vs first week")
            elif last_avg < first_avg:
                pct = ((last_avg - first_avg) / first_avg * 100)
                highlights.append(f"Revenue trending downward: {pct:.1f}% vs first week")
    
    return {
        "highlights": highlights,
        "top_performing_day": top_day_name,
        "worst_performing_day": bottom_day_name,
        "best_selling_product": None,
        "growth_area": None,
        "concern_area": None,
    }


def process_analytics(request: AnalyticsRequest) -> AnalyticsResponse:
    """Main analytics processing function"""
    supabase = get_supabase_client()
    
    try:
        start_date = request.start_date
        end_date = request.end_date
        
        # Fetch current period data
        df_summaries = get_daily_summaries(supabase, request.business_id, start_date, end_date)
        df_transactions = get_sales_transactions(supabase, request.business_id, start_date, end_date)
        df_items = get_sales_items(supabase, request.business_id, start_date, end_date)
        df_expenses = get_expenses(supabase, request.business_id, start_date, end_date)
        
        # Fetch previous period data if provided
        df_prev_summaries = None
        if request.previous_start_date and request.previous_end_date:
            df_prev_summaries = get_daily_summaries(
                supabase, request.business_id, 
                request.previous_start_date, request.previous_end_date
            )
        
        result = {}
        
        if request.calculation_type in ["full", "sales"]:
            result["sales"] = calculate_sales_analytics(df_summaries, df_prev_summaries)
        
        if request.calculation_type in ["full", "product"]:
            result["product"] = calculate_product_analytics(df_items)
        
        if request.calculation_type in ["full", "profitability"]:
            result["profitability"] = calculate_profitability(df_items, df_expenses)
        
        if request.calculation_type in ["full", "highlights"]:
            result["highlights"] = calculate_highlights(df_summaries)
        
        # Time comparisons
        if request.calculation_type == "full":
            comparisons = []
            if df_prev_summaries is not None and not df_prev_summaries.empty:
                curr_net = int(df_summaries["net_sales_paise"].sum())
                prev_net = int(df_prev_summaries["net_sales_paise"].sum())
                curr_orders = int(df_summaries["total_orders"].sum())
                prev_orders = int(df_prev_summaries["total_orders"].sum())
                
                comparisons = [
                    {
                        "period": "Revenue",
                        "current_value": curr_net,
                        "previous_value": prev_net,
                        "change_percent": round(((curr_net - prev_net) / prev_net * 100), 2) if prev_net > 0 else 0,
                        "trend": "up" if curr_net > prev_net else ("down" if curr_net < prev_net else "neutral"),
                    },
                    {
                        "period": "Orders",
                        "current_value": curr_orders,
                        "previous_value": prev_orders,
                        "change_percent": round(((curr_orders - prev_orders) / prev_orders * 100), 2) if prev_orders > 0 else 0,
                        "trend": "up" if curr_orders > prev_orders else ("down" if curr_orders < prev_orders else "neutral"),
                    },
                    {
                        "period": "Average Order Value",
                        "current_value": (curr_aov := (curr_net // curr_orders if curr_orders > 0 else 0)),
                        "previous_value": (prev_aov := (prev_net // prev_orders if prev_orders > 0 else 0)),
                        "change_percent": round(((curr_aov - prev_aov) / prev_aov * 100), 2) if prev_aov > 0 else 0,
                        "trend": "up" if curr_aov > prev_aov else ("down" if curr_aov < prev_aov else "neutral"),
                    },
                ]
            result["time_comparisons"] = comparisons
        
        return AnalyticsResponse(success=True, data=result)
        
    except Exception as e:
        return AnalyticsResponse(success=False, error=str(e))


def main(req):
    """Entry point for Edge Function"""
    try:
        body = req.json()
        request = AnalyticsRequest(**body)
        result = process_analytics(request)
        return {"statusCode": 200, "body": result.model_dump()}
    except Exception as e:
        return {"statusCode": 500, "body": {"success": False, "error": str(e)}}


if __name__ == "__main__":
    import sys
    if len(sys.argv) > 1:
        with open(sys.argv[1]) as f:
            body = json.load(f)
        request = AnalyticsRequest(**body)
        result = process_analytics(request)
        print(json.dumps(result.model_dump(), indent=2))