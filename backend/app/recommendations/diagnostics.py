"""Deterministic diagnostics & outcome evaluation engine (mirrors Phase 6 SQL RPC)."""
from __future__ import annotations

from typing import Any, Dict, List, Optional


def run_diagnostics(
    current_kpi: Dict[str, Any],
    prev_kpi: Optional[Dict[str, Any]] = None,
    owner_notes: Optional[List[Dict[str, str]]] = None,
) -> List[Dict[str, Any]]:
    """
    Detect problems, segment changes, gather evidence, propose neutral hypotheses,
    and emit actionable recommendations with measurable success_metrics.
    Never makes guaranteed financial claims.
    """
    findings: List[Dict[str, Any]] = []
    notes = owner_notes or []

    gross = int(current_kpi.get("gross_sales_paise", 0))
    net = int(current_kpi.get("net_revenue_paise", 0))
    discounts = int(current_kpi.get("discounts_paise", 0))
    rev_growth = current_kpi.get("revenue_growth_pct")
    expense_ratio = current_kpi.get("expense_ratio_pct")
    noshow_rate = (current_kpi.get("salon_metrics") or {}).get("no_show_rate_pct")
    customers = current_kpi.get("customers") or {}
    repeat_rate = customers.get("repeat_purchase_rate")
    identified = int(customers.get("total_customers", 0))

    # 1. Revenue contraction >= 10%
    if rev_growth is not None and rev_growth <= -10.0:
        findings.append({
            "kpi_key": "net_revenue",
            "severity": "critical" if rev_growth <= -20.0 else "high",
            "delta_percent": rev_growth,
            "segmentation": {
                "weekday_avg_paise": current_kpi.get("weekday_avg_revenue_paise", 0),
                "prev_weekday_avg_paise": (prev_kpi or {}).get("weekday_avg_revenue_paise", 0),
                "weekend_avg_paise": current_kpi.get("weekend_avg_revenue_paise", 0),
                "prev_weekend_avg_paise": (prev_kpi or {}).get("weekend_avg_revenue_paise", 0),
            },
            "evidence": {
                "current_net_paise": net,
                "previous_net_paise": (prev_kpi or {}).get("net_revenue_paise", 0),
                "owner_notes": notes,
            },
            "hypotheses": [
                {"hypothesis": "Possible slowdown in weekday footfall or paused promotions.", "confidence": "low"},
                {"hypothesis": "Weather, holidays, or fewer operating days may explain part of the change.", "confidence": "medium"},
            ],
            "owner_context_question": "Did you change opening hours, pricing, or promotions this period?",
            "recommendation": {
                "title": "Test Targeted Slow-Period Offer",
                "proposed_action": "Consider testing a time-bound weekday bundle and measure order volume.",
                "expected_outcome": "Hypothesis to evaluate: stabilize weekday order volume next period.",
                "priority": "high",
                "success_metric": "weekday_avg_revenue_paise",
            },
        })

    # 2. Discount ratio >= 8%
    if gross > 0 and (discounts / gross) >= 0.08:
        pct = round((discounts / gross) * 100.0, 2)
        findings.append({
            "kpi_key": "discount_ratio",
            "severity": "high",
            "delta_percent": pct,
            "evidence": {"gross_sales_paise": gross, "discounts_paise": discounts, "discount_ratio_pct": pct},
            "hypotheses": [
                {"hypothesis": "Blanket promos or delivery platform discounts may lower realized AOV.", "confidence": "medium"},
            ],
            "owner_context_question": "Were discounts driven by delivery apps, seasonal offers, or staff overrides?",
            "recommendation": {
                "title": "Shift to Minimum-Order Bundles",
                "proposed_action": "Consider replacing flat discounts with minimum-bill threshold combos.",
                "expected_outcome": "Hypothesis to evaluate: reduce discount share while keeping orders steady.",
                "priority": "high",
                "success_metric": "discount_ratio",
            },
        })

    # 3. Salon no-show rate >= 15%
    if noshow_rate is not None and noshow_rate >= 15.0:
        findings.append({
            "kpi_key": "no_show_rate",
            "severity": "medium",
            "delta_percent": noshow_rate,
            "evidence": current_kpi.get("salon_metrics", {}),
            "hypotheses": [
                {"hypothesis": "Clients may be forgetting appointments without reminder messages.", "confidence": "medium"},
            ],
            "owner_context_question": "Do you send confirmation reminders before scheduled appointments?",
            "recommendation": {
                "title": "Test Same-Day Booking Reminders",
                "proposed_action": "Pilot a consent-based reminder 2 hours before appointment slots.",
                "expected_outcome": "Hypothesis to evaluate: compare no-show rate next period vs baseline.",
                "priority": "medium",
                "success_metric": "no_show_rate",
            },
        })

    # 4. Expense ratio >= 45%
    if expense_ratio is not None and expense_ratio >= 45.0:
        findings.append({
            "kpi_key": "expense_ratio",
            "severity": "medium",
            "delta_percent": expense_ratio,
            "evidence": {"expenses_by_category": current_kpi.get("expenses_by_category", {})},
            "hypotheses": [
                {"hypothesis": "One-time bills or bulk purchases may have occurred this period.", "confidence": "low"},
            ],
            "owner_context_question": "Were there any one-time repairs or bulk purchases recorded this period?",
            "recommendation": None,
        })

    # 5. Low repeat rate < 30% with >= 10 identified customers
    if identified >= 10 and repeat_rate is not None and repeat_rate < 30.0:
        findings.append({
            "kpi_key": "repeat_rate",
            "severity": "medium",
            "delta_percent": repeat_rate,
            "evidence": customers,
            "hypotheses": [
                {"hypothesis": "Low QR scan coverage or lack of follow-up nudges may contribute.", "confidence": "low"},
            ],
            "owner_context_question": "Did staff invite returning guests to scan the check-in QR?",
            "recommendation": None,
        })

    return findings


def evaluate_outcome(metric: str, baseline: float, actual: float) -> str:
    """Evaluate recommendation metric movement neutrally."""
    if metric in {"discount_ratio", "no_show_rate"}:
        if actual < baseline:
            return "improved"
        if actual > baseline:
            return "declined"
        return "unchanged"
    if actual > baseline:
        return "improved"
    if actual < baseline:
        return "declined"
    return "unchanged"
