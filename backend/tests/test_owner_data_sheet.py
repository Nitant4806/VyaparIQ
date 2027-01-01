from pathlib import Path

MIGRATION = (
    Path(__file__).resolve().parents[2]
    / "supabase"
    / "migrations"
    / "20270102000001_owner_data_sheet_rpcs.sql"
)


def test_owner_data_sheet_rpcs_are_hardened():
    sql = MIGRATION.read_text(encoding="utf-8")
    assert sql.count("SECURITY DEFINER") == 3
    assert sql.count("SET search_path = public") == 3
    assert sql.count("user_has_business_role(p_business_id, ARRAY['owner', 'manager'])") == 3
    assert "REVOKE ALL ON FUNCTION public.shopkeeper_upsert_expense_rpc" in sql
    assert "REVOKE ALL ON FUNCTION public.shopkeeper_delete_expense_rpc" in sql
    assert "REVOKE ALL ON FUNCTION public.shopkeeper_upsert_product_rpc" in sql
    assert "'expense_created'" in sql
    assert "'expense_updated'" in sql
    assert "'expense_deleted'" in sql
    assert "'product_created'" in sql
    assert "'product_updated'" in sql


def test_owner_data_sheet_validates_business_rules():
    sql = MIGRATION.read_text(encoding="utf-8")
    assert "p_expense_date > (NOW() AT TIME ZONE 'Asia/Kolkata')::DATE" in sql
    assert "p_amount_paise <= 0" in sql
    assert "p_selling_price_paise < 0" in sql
    assert "p_unit_cost_paise < 0" in sql
    assert "WHERE id = p_expense_id\n    AND business_id = p_business_id" in sql
