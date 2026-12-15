"""Deterministic, evidence-backed recommendations engine (no LLM promises)."""
from __future__ import annotations

from typing import Any, Dict, List


def generate_deterministic_recommendations(analytics: Dict[str, Any]) -> List[Dict[str, str]]:
    """
    Generate structured recommendations solely from observed period analytics.
    Every recommendation names what happened, the supporting metric, action to test,
    and explicit data limitations.
    """
    if not analytics.get("has_data"):
        return []

    recs: List[Dict[str, str]] = []
    gross = int(analytics.get("gross_sales_paise", 0))
    discounts = int(analytics.get("discounts_paise", 0))
    net = int(analytics.get("net_revenue_paise", 0))
    orders = int(analytics.get("orders", 0))

    if gross > 0 and (discounts / gross) >= 0.08:
        disc_pct = round((discounts / gross) * 100.0, 1)
        recs.append({
            "title": "Review Discount Ratio",
            "what_happened": f"Discounts represented {disc_pct}% of gross sales.",
            "supporting_metric": f"Discounts ₹{discounts/100:,.2f} on Gross Sales ₹{gross/100:,.2f}",
            "why_it_matters": "High discounting reduces realized average order value without necessarily lifting repeat visits.",
            "suggested_action": "Consider replacing blanket discounts with minimum-order combos or targeted slow-hour bundles.",
            "limitation": "Order-level elasticity cannot be verified without item-level cost margins.",
            "priority": "high",
        })

    growth = analytics.get("revenue_growth_percent")
    if growth is not None and growth <= -10.0:
        recs.append({
            "title": "Investigate Period Revenue Contraction",
            "what_happened": f"Net revenue changed by {growth}% compared to the equivalent previous period.",
            "supporting_metric": f"Net Revenue ₹{net/100:,.2f} across {orders} orders ({growth}%)",
            "why_it_matters": "A drop exceeding 10% across equal periods warrants reviewing operating days and top-item availability.",
            "suggested_action": "Compare weekday footfall and check whether any holiday closures or POS import gaps occurred.",
            "limitation": "Seasonal calendar shifts (festivals/holidays) may explain part of the variance.",
            "priority": "high",
        })

    busy = analytics.get("busy_hours", {})
    if busy.get("available") and busy.get("hourly_revenue_paise"):
        hr_map: Dict[int, int] = busy["hourly_revenue_paise"]
        peak_hr = max(hr_map, key=lambda h: hr_map[h])
        peak_val = hr_map[peak_hr]
        recs.append({
            "title": f"Optimize Staffing Around Peak Hour ({peak_hr:02d}:00)",
            "what_happened": f"Hour {peak_hr:02d}:00–{peak_hr:02d}:59 generated the highest hourly revenue.",
            "supporting_metric": f"Peak hour revenue ₹{peak_val/100:,.2f}",
            "why_it_matters": "Aligning prep/staff capacity to peak demand avoids queue delays during high-intent hours.",
            "suggested_action": "Review prep readiness 30 minutes prior and consider off-peak offers for slower afternoon slots.",
            "limitation": "Only transactions carrying valid timestamps contribute to hourly buckets.",
            "priority": "medium",
        })

    return recs
