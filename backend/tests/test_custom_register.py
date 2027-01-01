from pathlib import Path

MIGRATION = (
    Path(__file__).resolve().parents[2]
    / "supabase"
    / "migrations"
    / "20270102000002_custom_register_and_rpc.sql"
)


def test_custom_register_rls_and_security():
    sql = MIGRATION.read_text(encoding="utf-8")
    assert "ENABLE ROW LEVEL SECURITY" in sql
    assert sql.count("ENABLE ROW LEVEL SECURITY") == 2
    assert sql.count("SET search_path = public") == 2
    assert "REVOKE ALL ON FUNCTION public.save_sheet_config_rpc" in sql
    assert "REVOKE ALL ON FUNCTION public.sync_custom_register_day_rpc" in sql
    assert "transaction_reference LIKE 'SHEET-%'" in sql
    assert "total_customers = EXCLUDED.total_customers" in sql
    assert "'custom_register_synced'" in sql
