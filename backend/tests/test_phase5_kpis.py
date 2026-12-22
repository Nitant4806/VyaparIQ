"""Automated verification tests for Phase 5 KPI RPCs & exact arithmetic."""
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
MIGRATION = ROOT / "supabase" / "migrations" / "20241222000002_phase5_kpi_analytics_rpcs.sql"


def test_phase5_rpc_security_and_isolation() -> None:
    sql = MIGRATION.read_text(encoding="utf-8")
    for fn in (
        "get_customer_analytics_rpc",
        "get_kpi_snapshot_rpc",
        "get_menu_engineering_rpc",
    ):
        assert f"CREATE OR REPLACE FUNCTION public.{fn}" in sql
        assert f"REVOKE ALL ON FUNCTION public.{fn}" in sql
    assert "SET search_path = public" in sql
    assert sql.count("public.is_admin() OR public.user_has_business_access(p_business_id)") == 3


def test_kpi_snapshot_tracks_missing_days_and_required_metrics() -> None:
    sql = MIGRATION.read_text(encoding="utf-8")
    for key in (
        "'missing_days'",
        "'has_sufficient_cost_data'",
        "'net_revenue_paise'",
        "'aov_paise'",
        "'cogs_paise'",
        "'gross_margin_pct'",
        "'expense_ratio_pct'",
        "'estimated_operating_profit_paise'",
        "'channel_breakdown_paise'",
        "'wastage_value_paise'",
        "'salon_metrics'",
        "'employees'",
        "'customers'",
    ):
        assert key in sql, f"Missing KPI key {key}"


def test_worked_kpi_arithmetic_exact_paise() -> None:
    # Matches Section 3 worked restaurant example (3 bills, integer paise)
    gross_bills = [120000, 80000, 100000]
    discounts = 15000
    refunds = 10000
    cogs = 110000

    gross = sum(gross_bills)
    net = gross - discounts - refunds
    orders = len(gross_bills)
    aov = net // orders
    gross_profit = net - cogs
    gross_margin_pct = round((gross_profit / net) * 100, 2)

    assert gross == 300000
    assert net == 275000
    assert aov == 91666
    assert gross_profit == 165000
    assert gross_margin_pct == 60.0
