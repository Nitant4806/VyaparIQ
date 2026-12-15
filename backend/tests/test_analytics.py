"""Automated tests for deterministic SQL/Python analytics formulas and edge cases."""
from __future__ import annotations

from backend.app.analytics.engine import (
    calculate_daily_summary_from_transactions,
    calculate_period_analytics,
)


def _sample_transactions():
    return [
        # Two line rows sharing same Bill INV-1 -> distinct order count must be 1, not 2!
        {
            "business_id": "biz-1",
            "transaction_reference": "INV-1",
            "transaction_date": "2026-10-10",
            "transaction_time": "13:15:00",
            "item_name": "Gujarati Thali",
            "category": "Meals",
            "quantity": 2,
            "gross_amount_paise": 50000,
            "discount_paise": 5000,
            "refund_paise": 0,
            "payment_method": "upi",
            "customer_ref_hash": "cust-h1",
        },
        {
            "business_id": "biz-1",
            "transaction_reference": "INV-1",
            "transaction_date": "2026-10-10",
            "transaction_time": "13:15:00",
            "item_name": "Chaas",
            "category": "Beverages",
            "quantity": 2,
            "gross_amount_paise": 8000,
            "discount_paise": 0,
            "refund_paise": 0,
            "payment_method": "upi",
            "customer_ref_hash": "cust-h1",
        },
        {
            "business_id": "biz-1",
            "transaction_reference": "INV-2",
            "transaction_date": "2026-10-11",
            "transaction_time": "20:05:00",
            "item_name": "Gujarati Thali",
            "category": "Meals",
            "quantity": 1,
            "gross_amount_paise": 25000,
            "discount_paise": 0,
            "refund_paise": 5000,
            "payment_method": "cash",
            "customer_ref_hash": "cust-h1",  # Repeat visit!
        },
        # Isolated different business (must NEVER bleed into biz-1)
        {
            "business_id": "biz-2",
            "transaction_reference": "OTHER-1",
            "transaction_date": "2026-10-10",
            "gross_amount_paise": 999900,
            "discount_paise": 0,
            "refund_paise": 0,
        },
    ]


def test_daily_summary_exact_paise_and_no_double_counting():
    txs = _sample_transactions()
    day1 = calculate_daily_summary_from_transactions(txs, business_id="biz-1", summary_date="2026-10-10")
    assert day1["total_revenue_paise"] == 58000
    assert day1["total_discounts_paise"] == 5000
    assert day1["net_revenue_paise"] == 53000
    assert day1["total_orders"] == 1  # Distinct bill INV-1 counted once
    assert day1["total_quantity"] == 4
    assert day1["average_order_value_paise"] == 53000


def test_period_analytics_comparison_missing_fields_and_profitability():
    txs = _sample_transactions()
    # Add baseline previous-period row (net 50,000 paise)
    txs.append({
        "business_id": "biz-1",
        "transaction_reference": "PREV-1",
        "transaction_date": "2026-09-10",
        "gross_amount_paise": 50000,
        "discount_paise": 0,
        "refund_paise": 0,
    })

    # Without cost or staff data -> profitability & staff explicitly unavailable
    res = calculate_period_analytics(
        txs,
        business_id="biz-1",
        business_type="restaurant",
        start_date="2026-10-01",
        end_date="2026-10-31",
        prev_start_date="2026-09-01",
        prev_end_date="2026-09-30",
    )
    assert res["has_data"] is True
    assert res["gross_sales_paise"] == 83000
    assert res["discounts_paise"] == 5000
    assert res["refunds_paise"] == 5000
    assert res["net_revenue_paise"] == 73000
    assert res["orders"] == 2
    assert res["average_order_value_paise"] == 36500
    assert res["revenue_growth_percent"] == 46.0  # (73000 - 50000)/50000 * 100
    assert res["staff_performance"]["available"] is False
    assert res["profitability"]["available"] is False
    assert res["repeat_customers"]["available"] is True
    assert res["repeat_customers"]["repeat_rate_percent"] == 100.0
    assert res["busy_hours"]["available"] is True
    assert res["payment_methods"]["breakdown_paise"] == {"cash": 20000, "upi": 53000}

    # With unit cost data -> gross profit calculated cleanly in paise
    with_costs = calculate_period_analytics(
        txs,
        business_id="biz-1",
        business_type="restaurant",
        start_date="2026-10-01",
        end_date="2026-10-31",
        catalog_costs={"Gujarati Thali": 9000, "Chaas": 1000},
        expenses_paise=10000,
    )
    # COGS = 3*9000 + 2*1000 = 29000; gross profit = 73000 - 29000 = 44000; operating = 34000
    assert with_costs["profitability"]["available"] is True
    assert with_costs["profitability"]["cogs_paise"] == 29000
    assert with_costs["profitability"]["gross_profit_paise"] == 44000
    assert with_costs["profitability"]["operating_profit_paise"] == 34000
