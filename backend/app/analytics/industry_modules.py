"""Industry-specific deterministic analytics for Restaurants, Cafés, and Salons."""
from __future__ import annotations

from statistics import median
from typing import Any, Dict, List, Optional


def classify_menu_engineering(items: List[Dict[str, Any]]) -> List[Dict[str, Any]]:
    """
    Classify items/services into Menu Engineering quadrants:
      - star:      high qty, high unit margin
      - plowhorse: high qty, low unit margin
      - puzzle:    low qty,  high unit margin
      - dog:       low qty,  low unit margin
    """
    if not items:
        return []

    enriched: List[Dict[str, Any]] = []
    for item in items:
        qty = int(item.get("qty_sold", 0))
        price = int(item.get("unit_price_paise", 0))
        cost = int(item.get("unit_cost_paise", 0))
        unit_margin = price - cost
        enriched.append({
            **item,
            "qty_sold": qty,
            "unit_margin_paise": unit_margin,
            "contribution_margin_paise": unit_margin * qty,
        })

    med_qty = median(x["qty_sold"] for x in enriched)
    med_margin = median(x["unit_margin_paise"] for x in enriched)

    for row in enriched:
        high_pop = row["qty_sold"] >= med_qty
        high_margin = row["unit_margin_paise"] >= med_margin
        if high_pop and high_margin:
            row["quadrant"] = "star"
        elif high_pop and not high_margin:
            row["quadrant"] = "plowhorse"
        elif not high_pop and high_margin:
            row["quadrant"] = "puzzle"
        else:
            row["quadrant"] = "dog"

    return sorted(enriched, key=lambda r: r["contribution_margin_paise"], reverse=True)


def channel_profitability(transactions: List[Dict[str, Any]]) -> Dict[str, Dict[str, int]]:
    """Compute net revenue after platform commissions per sales channel."""
    summary: Dict[str, Dict[str, int]] = {}
    for tx in transactions:
        ch = str(tx.get("channel") or "other")
        net = int(tx.get("net_amount_paise", 0))
        comm = int(tx.get("commission_paise", 0))
        bucket = summary.setdefault(ch, {"orders": 0, "net_sales_paise": 0, "commission_paise": 0, "realized_paise": 0})
        bucket["orders"] += 1
        bucket["net_sales_paise"] += net
        bucket["commission_paise"] += comm
        bucket["realized_paise"] += net - comm
    return summary


def low_stock_alerts(inventory_items: List[Dict[str, Any]]) -> List[Dict[str, Any]]:
    """Return inventory items at or below reorder_level."""
    return [
        {
            "item_name": i["item_name"],
            "current_quantity": float(i.get("current_quantity", 0)),
            "reorder_level": float(i.get("reorder_level", 0)),
            "unit": i.get("unit", "units"),
        }
        for i in inventory_items
        if float(i.get("current_quantity", 0)) <= float(i.get("reorder_level", 0))
    ]


def beverage_vs_food_split(items: List[Dict[str, Any]]) -> Dict[str, Dict[str, Any]]:
    """Café profitability split: beverage vs food vs other."""
    bev_keywords = ("coffee", "tea", "chai", "latte", "espresso", "shake", "juice", "beverage", "drink", "cold brew", "cappuccino")
    buckets: Dict[str, Dict[str, Any]] = {}
    for item in items:
        cat = str(item.get("category") or "").lower()
        name = str(item.get("item_name") or "").lower()
        group = "beverage" if any(k in cat or k in name for k in bev_keywords) else "food"
        rev = int(item.get("revenue_paise", 0))
        cost = int(item.get("total_cost_paise", 0))
        b = buckets.setdefault(group, {"revenue_paise": 0, "cost_paise": 0, "gross_profit_paise": 0, "gross_margin_pct": 0.0})
        b["revenue_paise"] += rev
        b["cost_paise"] += cost
        b["gross_profit_paise"] += rev - cost

    for b in buckets.values():
        b["gross_margin_pct"] = round((b["gross_profit_paise"] / b["revenue_paise"]) * 100.0, 2) if b["revenue_paise"] > 0 else 0.0
    return buckets


def salon_utilization_and_ranking(
    appointments: List[Dict[str, Any]],
    shifts: List[Dict[str, Any]],
    transactions: List[Dict[str, Any]],
) -> Dict[str, Any]:
    """Compute Salon appointment utilization %, no-show %, and stylist revenue/hr."""
    total_appts = len(appointments)
    no_shows = sum(1 for a in appointments if a.get("status") == "no_show")
    booked_minutes = sum(int(a.get("duration_minutes", 0)) for a in appointments if a.get("status") in {"booked", "completed"})
    shift_minutes = sum(float(s.get("hours_worked", 0)) * 60.0 for s in shifts)

    rev_by_emp: Dict[str, int] = {}
    for tx in transactions:
        eid = tx.get("employee_id")
        if eid:
            rev_by_emp[eid] = rev_by_emp.get(eid, 0) + int(tx.get("net_amount_paise", 0))

    hrs_by_emp: Dict[str, float] = {}
    for sh in shifts:
        eid = sh.get("employee_id")
        if eid:
            hrs_by_emp[eid] = hrs_by_emp.get(eid, 0.0) + float(sh.get("hours_worked", 0))

    stylists = []
    for eid in set(rev_by_emp) | set(hrs_by_emp):
        rev = rev_by_emp.get(eid, 0)
        hrs = hrs_by_emp.get(eid, 0.0)
        stylists.append({
            "employee_id": eid,
            "revenue_paise": rev,
            "hours_worked": round(hrs, 2),
            "revenue_per_hour_paise": round(rev / hrs) if hrs > 0 else None,
        })
    stylists.sort(key=lambda r: r["revenue_paise"], reverse=True)

    return {
        "appointments_total": total_appts,
        "no_show_rate_pct": round((no_shows / total_appts) * 100.0, 2) if total_appts > 0 else 0.0,
        "utilization_pct": round((booked_minutes / shift_minutes) * 100.0, 2) if shift_minutes > 0 else 0.0,
        "stylist_ranking": stylists,
    }


def evaluate_campaign_lift(baseline_value: Optional[float], actual_value: Optional[float]) -> Dict[str, Any]:
    """Measure loyalty / combo / happy-hour campaign outcome."""
    if baseline_value is None or actual_value is None or baseline_value <= 0:
        return {"delta_percent": None, "outcome": "insufficient_data"}
    delta = round(((actual_value - baseline_value) / baseline_value) * 100.0, 2)
    outcome = "improved" if delta > 0 else ("declined" if delta < 0 else "unchanged")
    return {"delta_percent": delta, "outcome": outcome}
