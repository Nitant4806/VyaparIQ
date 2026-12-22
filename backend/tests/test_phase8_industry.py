"""Unit tests for Phase 8 industry-specific modules & campaign lift."""
from backend.app.analytics.industry_modules import (
    beverage_vs_food_split,
    channel_profitability,
    classify_menu_engineering,
    evaluate_campaign_lift,
    low_stock_alerts,
    salon_utilization_and_ranking,
)


def test_menu_engineering_quadrants() -> None:
    items = [
        {"item_name": "Paneer Butter Masala", "qty_sold": 100, "unit_price_paise": 30000, "unit_cost_paise": 10000},  # high qty, high margin -> star
        {"item_name": "Dal Fry", "qty_sold": 120, "unit_price_paise": 15000, "unit_cost_paise": 9000},              # high qty, low margin -> plowhorse
        {"item_name": "Truffle Pasta", "qty_sold": 20, "unit_price_paise": 45000, "unit_cost_paise": 15000},        # low qty, high margin -> puzzle
        {"item_name": "Plain Toast", "qty_sold": 10, "unit_price_paise": 6000, "unit_cost_paise": 4000},            # low qty, low margin -> dog
    ]
    res = {r["item_name"]: r["quadrant"] for r in classify_menu_engineering(items)}
    assert res["Paneer Butter Masala"] == "star"
    assert res["Dal Fry"] == "plowhorse"
    assert res["Truffle Pasta"] == "puzzle"
    assert res["Plain Toast"] == "dog"


def test_channel_profitability_and_low_stock() -> None:
    ch = channel_profitability([
        {"channel": "dine_in", "net_amount_paise": 100000, "commission_paise": 0},
        {"channel": "delivery", "net_amount_paise": 100000, "commission_paise": 22000},
    ])
    assert ch["dine_in"]["realized_paise"] == 100000
    assert ch["delivery"]["realized_paise"] == 78000

    alerts = low_stock_alerts([
        {"item_name": "Coffee Beans", "current_quantity": 1.5, "reorder_level": 2.0, "unit": "kg"},
        {"item_name": "Sugar", "current_quantity": 10.0, "reorder_level": 3.0, "unit": "kg"},
    ])
    assert [a["item_name"] for a in alerts] == ["Coffee Beans"]


def test_cafe_split_salon_utilization_and_campaign_lift() -> None:
    split = beverage_vs_food_split([
        {"item_name": "Iced Latte", "category": "Coffee", "revenue_paise": 50000, "total_cost_paise": 15000},
        {"item_name": "Veg Croissant", "category": "Bakery", "revenue_paise": 40000, "total_cost_paise": 24000},
    ])
    assert split["beverage"]["gross_margin_pct"] == 70.0
    assert split["food"]["gross_margin_pct"] == 40.0

    salon = salon_utilization_and_ranking(
        appointments=[
            {"status": "completed", "duration_minutes": 60},
            {"status": "booked", "duration_minutes": 60},
            {"status": "no_show", "duration_minutes": 30},
        ],
        shifts=[{"employee_id": "stylist-1", "hours_worked": 4.0}],
        transactions=[{"employee_id": "stylist-1", "net_amount_paise": 240000}],
    )
    assert salon["utilization_pct"] == 50.0
    assert salon["no_show_rate_pct"] == 33.33
    assert salon["stylist_ranking"][0]["revenue_per_hour_paise"] == 60000

    assert evaluate_campaign_lift(100.0, 125.0) == {"delta_percent": 25.0, "outcome": "improved"}
    assert evaluate_campaign_lift(0.0, 50.0)["outcome"] == "insufficient_data"
