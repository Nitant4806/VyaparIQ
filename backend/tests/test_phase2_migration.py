"""Static security & integrity checks for the Phase 2 Supabase migration."""
from pathlib import Path
import re

ROOT = Path(__file__).resolve().parents[2]
MIGRATION = ROOT / "supabase" / "migrations" / "20241222000001_phase2_core_schema_and_rls.sql"
ROLLBACK = ROOT / "supabase" / "rollbacks" / "20241222000001_phase2_rollback.sql"
RLS_TEST = ROOT / "supabase" / "tests" / "rls_isolation_test.sql"

EXPECTED_NEW_TABLES = [
    "branches",
    "services",
    "ingredients",
    "recipes",
    "inventory_items",
    "stock_movements",
    "employees",
    "shifts",
    "customers",
    "business_customers",
    "customer_visits",
    "appointments",
    "feedback",
    "targets",
    "diagnostics",
    "campaigns",
    "campaign_results",
]


def test_phase2_files_exist() -> None:
    assert MIGRATION.exists()
    assert ROLLBACK.exists()
    assert RLS_TEST.exists()


def test_all_new_tables_created_and_rls_enabled() -> None:
    sql = MIGRATION.read_text(encoding="utf-8")
    for table in EXPECTED_NEW_TABLES:
        assert f"CREATE TABLE IF NOT EXISTS public.{table}" in sql, f"Missing table {table}"
        assert f"ALTER TABLE public.{table} ENABLE ROW LEVEL SECURITY;" in sql, f"RLS missing on {table}"
        assert f'DROP POLICY IF EXISTS "{table}_admin_all" ON public.{table};' in sql, f"Admin policy missing on {table}"


def test_no_recursive_admin_policies_in_phase2() -> None:
    sql = MIGRATION.read_text(encoding="utf-8")
    # Every admin policy must call public.is_admin() instead of querying public.users directly
    assert "EXISTS (SELECT 1 FROM public.users" not in sql
    assert "ALTER FUNCTION public.promote_to_admin(UUID) SET search_path = public;" in sql
    assert "REVOKE ALL ON FUNCTION public.promote_to_admin(UUID) FROM PUBLIC, anon, authenticated;" in sql


def test_global_customers_table_has_no_tenant_select_policy() -> None:
    sql = MIGRATION.read_text(encoding="utf-8")
    assert not re.search(r'ON\s+public\.customers\s+FOR\s+SELECT', sql, re.IGNORECASE)
    assert '"customers_tenant_read"' not in sql


def test_cafe_category_and_hardened_rpcs_present() -> None:
    sql = MIGRATION.read_text(encoding="utf-8")
    assert "'restaurant', 'cafe', 'salon'" in sql
    assert "p_total_sales_paise BIGINT" in sql
    assert "user_has_business_role(p_business_id, ARRAY['owner', 'manager'])" in sql
    assert "submit_diagnostic_context_rpc" in sql
