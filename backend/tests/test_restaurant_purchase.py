from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
MIGRATION = ROOT / "supabase" / "migrations" / "20270102000003_restaurant_purchase_sheet.sql"
ROLLBACK = ROOT / "supabase" / "rollbacks" / "20270102000003_rollback.sql"


def test_restaurant_purchase_migration_security_and_rls():
    sql = MIGRATION.read_text(encoding="utf-8")
    assert "ENABLE ROW LEVEL SECURITY" in sql
    assert "restaurant_purchase_configs" in sql
    assert "restaurant_purchase_days" in sql
    assert "SECURITY DEFINER" in sql
    assert "SET search_path = public" in sql
    assert "REVOKE ALL ON FUNCTION public.save_restaurant_purchase_config_rpc" in sql
    assert "REVOKE ALL ON FUNCTION public.sync_restaurant_purchase_day_rpc" in sql
    assert "FROM PUBLIC, anon" in sql
    assert "Asia/Kolkata" in sql
    assert "expense_category" in sql
    assert "[KITCHEN-SHEET]" in sql


def test_restaurant_purchase_rollback_exists_and_is_safe():
    sql = ROLLBACK.read_text(encoding="utf-8")
    assert "DROP FUNCTION IF EXISTS public.sync_restaurant_purchase_day_rpc" in sql
    assert "DROP TABLE IF EXISTS public.restaurant_purchase_days" in sql
    assert "DELETE FROM public.expenses" not in sql
