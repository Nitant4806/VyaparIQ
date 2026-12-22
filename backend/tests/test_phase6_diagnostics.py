"""Synthetic scenario tests for Phase 6 diagnostics & outcome tracking."""
from pathlib import Path

from backend.app.recommendations.diagnostics import evaluate_outcome, run_diagnostics

ROOT = Path(__file__).resolve().parents[2]
MIGRATION = ROOT / "supabase" / "migrations" / "20241222000003_phase6_diagnostics_engine.sql"


def test_phase6_migration_security_and_rules() -> None:
    sql = MIGRATION.read_text(encoding="utf-8")
    assert "CREATE OR REPLACE FUNCTION public.run_diagnostics_rpc" in sql
    assert "CREATE OR REPLACE FUNCTION public.evaluate_recommendation_outcomes_rpc" in sql
    assert "IF NOT public.is_admin() THEN" in sql
    assert "REVOKE ALL ON FUNCTION public.run_diagnostics_rpc" in sql
    assert "guaranteed" not in sql.lower() or "no guaranteed" in sql.lower()


def test_weekday_revenue_drop_generates_segmented_diagnostic() -> None:
    current = {
        "gross_sales_paise": 1000000,
        "net_revenue_paise": 800000,
        "discounts_paise": 30000,
        "revenue_growth_pct": -18.5,
        "weekday_avg_revenue_paise": 18000,
        "weekend_avg_revenue_paise": 52000,
    }
    prev = {"net_revenue_paise": 981600, "weekday_avg_revenue_paise": 28000, "weekend_avg_revenue_paise": 53000}
    notes = [{"date": "2026-12-03", "comment": "Heavy rain evening"}]

    findings = run_diagnostics(current, prev, owner_notes=notes)
    keys = [f["kpi_key"] for f in findings]
    assert "net_revenue" in keys
    rev_diag = next(f for f in findings if f["kpi_key"] == "net_revenue")
    assert rev_diag["segmentation"]["weekday_avg_paise"] == 18000
    assert rev_diag["evidence"]["owner_notes"] == notes
    assert rev_diag["recommendation"]["success_metric"] == "weekday_avg_revenue_paise"
    # Neutral wording check (no guaranteed claims)
    text = str(rev_diag).lower()
    assert "will increase" not in text
    assert "guaranteed" not in text


def test_discount_and_noshow_and_healthy_scenarios() -> None:
    combo = {
        "gross_sales_paise": 100000,
        "net_revenue_paise": 88000,
        "discounts_paise": 12000,  # 12%
        "salon_metrics": {"no_show_rate_pct": 22.0},
    }
    keys = {f["kpi_key"] for f in run_diagnostics(combo)}
    assert {"discount_ratio", "no_show_rate"}.issubset(keys)

    healthy = {
        "gross_sales_paise": 100000,
        "net_revenue_paise": 96000,
        "discounts_paise": 4000,  # 4%
        "revenue_growth_pct": 6.5,
        "expense_ratio_pct": 32.0,
        "salon_metrics": {"no_show_rate_pct": 5.0},
        "customers": {"total_customers": 25, "repeat_purchase_rate": 48.0},
    }
    assert run_diagnostics(healthy) == []


def test_outcome_evaluation_loop() -> None:
    assert evaluate_outcome("discount_ratio", 12.0, 6.5) == "improved"
    assert evaluate_outcome("no_show_rate", 20.0, 25.0) == "declined"
    assert evaluate_outcome("weekday_avg_revenue_paise", 20000, 26000) == "improved"
    assert evaluate_outcome("weekday_avg_revenue_paise", 20000, 20000) == "unchanged"
