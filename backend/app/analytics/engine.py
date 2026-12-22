"""Deterministic Pandas/NumPy integer-paise analytics engine for VyaparIQ."""
from __future__ import annotations

from datetime import date
from typing import Any, Dict, List, Optional
import pandas as pd


INDUSTRY_CONFIG = {
    "restaurant": {"item_label": "Menu Items", "primary_kpi": "Orders", "supports_busy_hours": True},
    "cafe": {"item_label": "Menu Items", "primary_kpi": "Orders", "supports_busy_hours": True},
    "salon": {"item_label": "Services", "primary_kpi": "Bookings", "supports_busy_hours": True},
    "spa": {"item_label": "Treatments", "primary_kpi": "Bookings", "supports_busy_hours": True},
    "gym": {"item_label": "Memberships & Plans", "primary_kpi": "Transactions", "supports_busy_hours": False},
    "retail": {"item_label": "Products & SKUs", "primary_kpi": "Bills", "supports_busy_hours": True},
}


def calculate_daily_summary_from_transactions(
    transactions: List[Dict[str, Any]],
    *,
    business_id: str,
    summary_date: str,
) -> Dict[str, Any]:
    """
    Aggregate daily KPIs strictly in integer paise without double-counting multi-line orders.
    """
    day_rows = [
        tx for tx in transactions
        if tx.get("business_id") == business_id and tx.get("transaction_date") == summary_date
    ]
    if not day_rows:
        return {
            "business_id": business_id,
            "summary_date": summary_date,
            "total_revenue_paise": 0,
            "net_revenue_paise": 0,
            "total_discounts_paise": 0,
            "total_refunds_paise": 0,
            "total_orders": 0,
            "total_quantity": 0,
            "average_order_value_paise": 0,
        }

    df = pd.DataFrame(day_rows)
    gross = int(df["gross_amount_paise"].fillna(0).astype(int).sum())
    discounts = int(df["discount_paise"].fillna(0).astype(int).sum())
    refunds = int(df["refund_paise"].fillna(0).astype(int).sum())
    net = gross - discounts - refunds
    orders = int(df["transaction_reference"].dropna().nunique()) if "transaction_reference" in df else len(df)
    total_qty = int(df["quantity"].fillna(1).astype(int).sum()) if "quantity" in df else len(df)
    aov = net // orders if orders > 0 else 0

    return {
        "business_id": business_id,
        "summary_date": summary_date,
        "total_revenue_paise": gross,
        "net_revenue_paise": net,
        "total_discounts_paise": discounts,
        "total_refunds_paise": refunds,
        "total_orders": orders,
        "total_quantity": total_qty,
        "average_order_value_paise": aov,
    }


def calculate_period_analytics(
    transactions: List[Dict[str, Any]],
    *,
    business_id: str,
    business_type: str,
    start_date: str,
    end_date: str,
    prev_start_date: Optional[str] = None,
    prev_end_date: Optional[str] = None,
    catalog_costs: Optional[Dict[str, int]] = None,
    expenses_paise: Optional[int] = None,
) -> Dict[str, Any]:
    """
    Compute verified analytics for [start_date, end_date] and optional comparison period.
    Returns explicit {available: False} when optional source dimensions are absent.
    """
    start_d = date.fromisoformat(start_date)
    end_d = date.fromisoformat(end_date)

    biz_tx = [tx for tx in transactions if tx.get("business_id") == business_id]
    current = [
        tx for tx in biz_tx
        if start_d <= date.fromisoformat(tx["transaction_date"]) <= end_d
    ]

    if not current:
        return {
            "has_data": False,
            "industry": INDUSTRY_CONFIG.get(business_type, INDUSTRY_CONFIG["retail"]),
            "gross_sales_paise": 0,
            "discounts_paise": 0,
            "refunds_paise": 0,
            "net_revenue_paise": 0,
            "orders": 0,
            "quantity_sold": 0,
            "average_order_value_paise": 0,
            "revenue_growth_percent": None,
            "daily_trend": {},
            "top_items": {"available": False, "reason": "No transactions in selected date range"},
            "category_performance": {"available": False, "reason": "No transactions in selected date range"},
            "busy_hours": {"available": False, "reason": "No transactions in selected date range"},
            "payment_methods": {"available": False, "reason": "No transactions in selected date range"},
            "staff_performance": {"available": False, "reason": "No transactions in selected date range"},
            "repeat_customers": {"available": False, "reason": "No transactions in selected date range"},
            "profitability": {"available": False, "reason": "Insufficient cost data"},
        }

    df = pd.DataFrame(current)
    gross = int(df["gross_amount_paise"].fillna(0).astype(int).sum())
    discounts = int(df["discount_paise"].fillna(0).astype(int).sum())
    refunds = int(df["refund_paise"].fillna(0).astype(int).sum())
    net = gross - discounts - refunds
    orders = int(df["transaction_reference"].dropna().nunique()) if "transaction_reference" in df else len(df)
    qty = int(df["quantity"].fillna(1).astype(int).sum()) if "quantity" in df else len(df)
    aov = net // orders if orders > 0 else 0

    df["net_amount_paise"] = (
        df["gross_amount_paise"].fillna(0).astype(int)
        - df["discount_paise"].fillna(0).astype(int)
        - df["refund_paise"].fillna(0).astype(int)
    )
    daily_series = df.groupby("transaction_date")["net_amount_paise"].sum().sort_index()
    daily_trend = {str(k): int(v) for k, v in daily_series.to_dict().items()}

    # Period comparison
    growth_pct: Optional[float] = None
    if prev_start_date and prev_end_date:
        p_start = date.fromisoformat(prev_start_date)
        p_end = date.fromisoformat(prev_end_date)
        prev_rows = [tx for tx in biz_tx if p_start <= date.fromisoformat(tx["transaction_date"]) <= p_end]
        if prev_rows:
            pdf = pd.DataFrame(prev_rows)
            prev_net = int(
                pdf["gross_amount_paise"].fillna(0).astype(int).sum()
                - pdf["discount_paise"].fillna(0).astype(int).sum()
                - pdf["refund_paise"].fillna(0).astype(int).sum()
            )
            if prev_net > 0:
                growth_pct = round(((net - prev_net) / prev_net) * 100.0, 2)

    # Top items / services
    if "item_name" in df and df["item_name"].dropna().any():
        item_grp = (
            df.dropna(subset=["item_name"])
            .groupby("item_name", dropna=False)
            .agg(quantity=("quantity", "sum"), revenue_paise=("net_amount_paise", "sum"))
            .sort_values("revenue_paise", ascending=False)
        )
        top_items: Dict[str, Any] = {
            "available": True,
            "items": [
                {"name": str(idx), "quantity": int(r["quantity"]), "revenue_paise": int(r["revenue_paise"])}
                for idx, r in item_grp.head(10).iterrows()
            ],
        }
    else:
        top_items = {"available": False, "reason": "Item names unavailable in source dataset"}

    # Category performance
    if "category" in df and df["category"].dropna().any():
        cat_grp = df.dropna(subset=["category"]).groupby("category")["net_amount_paise"].sum()
        cat_perf: Dict[str, Any] = {
            "available": True,
            "categories": {str(k): int(v) for k, v in cat_grp.to_dict().items()},
        }
    else:
        cat_perf = {"available": False, "reason": "Category column unavailable in source dataset"}

    # Busy hours (only when transaction_time exists)
    if "transaction_time" in df and df["transaction_time"].dropna().any():
        times = pd.to_datetime(df["transaction_time"].dropna(), format="%H:%M:%S", errors="coerce").dropna()
        if not times.empty:
            valid_idx = times.index
            hour_df = df.loc[valid_idx].copy()
            hour_df["hour"] = times.dt.hour
            hr_rev = hour_df.groupby("hour")["net_amount_paise"].sum()
            busy_hours: Dict[str, Any] = {
                "available": True,
                "hourly_revenue_paise": {int(k): int(v) for k, v in hr_rev.to_dict().items()},
            }
        else:
            busy_hours = {"available": False, "reason": "No parseable timestamps"}
    else:
        busy_hours = {"available": False, "reason": "Timestamps unavailable in source dataset"}

    # Payment methods
    if "payment_method" in df and df["payment_method"].dropna().any():
        pm_grp = df.dropna(subset=["payment_method"]).groupby("payment_method")["net_amount_paise"].sum()
        payment_methods: Dict[str, Any] = {
            "available": True,
            "breakdown_paise": {str(k): int(v) for k, v in pm_grp.to_dict().items()},
        }
    else:
        payment_methods = {"available": False, "reason": "Payment methods unavailable"}

    # Staff performance
    if "staff_ref" in df and df["staff_ref"].dropna().any():
        st_grp = df.dropna(subset=["staff_ref"]).groupby("staff_ref")["net_amount_paise"].sum()
        staff_perf: Dict[str, Any] = {
            "available": True,
            "by_staff_paise": {str(k): int(v) for k, v in st_grp.to_dict().items()},
        }
    else:
        staff_perf = {"available": False, "reason": "Staff identifiers unavailable"}

    # Repeat customer metrics (only when reliable consented customer_ref_hash exists)
    if "customer_ref_hash" in df and df["customer_ref_hash"].dropna().any():
        cust_counts = df.dropna(subset=["customer_ref_hash"]).groupby("customer_ref_hash")["transaction_reference"].nunique()
        unique_custs = int(len(cust_counts))
        repeat_custs = int((cust_counts > 1).sum())
        repeat_rate = round((repeat_custs / unique_custs) * 100.0, 2) if unique_custs > 0 else 0.0
        repeat_customers: Dict[str, Any] = {
            "available": True,
            "unique_customers": unique_custs,
            "repeat_customers": repeat_custs,
            "repeat_rate_percent": repeat_rate,
        }
    else:
        repeat_customers = {"available": False, "reason": "Customer identifiers unavailable"}

    # Profitability (strictly requires unit cost or expense data)
    if catalog_costs:
        cogs = 0
        covered = 0
        for row in current:
            name = (row.get("item_name") or "").strip()
            if name in catalog_costs:
                cogs += int(catalog_costs[name]) * int(row.get("quantity", 1))
                covered += 1
        if covered > 0:
            gross_profit = net - cogs
            gm_pct = round((gross_profit / net) * 100.0, 2) if net > 0 else 0.0
            op_exp = int(expenses_paise or 0)
            profitability: Dict[str, Any] = {
                "available": True,
                "cogs_paise": cogs,
                "gross_profit_paise": gross_profit,
                "gross_margin_percent": gm_pct,
                "operating_expenses_paise": op_exp if expenses_paise is not None else None,
                "operating_profit_paise": (gross_profit - op_exp) if expenses_paise is not None else None,
            }
        else:
            profitability = {"available": False, "reason": "No matching unit costs in catalog"}
    else:
        profitability = {"available": False, "reason": "Cost data unavailable"}

    return {
        "has_data": True,
        "industry": INDUSTRY_CONFIG.get(business_type, INDUSTRY_CONFIG["retail"]),
        "gross_sales_paise": gross,
        "discounts_paise": discounts,
        "refunds_paise": refunds,
        "net_revenue_paise": net,
        "orders": orders,
        "quantity_sold": qty,
        "average_order_value_paise": aov,
        "revenue_growth_percent": growth_pct,
        "daily_trend": daily_trend,
        "top_items": top_items,
        "category_performance": cat_perf,
        "busy_hours": busy_hours,
        "payment_methods": payment_methods,
        "staff_performance": staff_perf,
        "repeat_customers": repeat_customers,
        "profitability": profitability,
    }
