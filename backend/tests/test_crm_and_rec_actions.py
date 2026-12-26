from pathlib import Path

MIGRATION = Path(__file__).resolve().parents[2] / "supabase" / "migrations" / "20241227000001_customer_crm_and_rec_actions.sql"


def test_crm_migration_exists_and_sets_search_path():
    sql = MIGRATION.read_text(encoding="utf-8")
    assert "SET search_path = public" in sql
    assert sql.count("SECURITY DEFINER") == 3
    assert "REVOKE ALL ON FUNCTION public.update_recommendation_action_rpc" in sql
    assert "REVOKE ALL ON FUNCTION public.get_customer_crm_rpc" in sql
    assert "REVOKE ALL ON FUNCTION public.rotate_business_qr_token_rpc" in sql


def test_crm_rpc_never_exposes_raw_phone_or_customers_table():
    sql = MIGRATION.read_text(encoding="utf-8")
    crm_section = sql.split("CREATE OR REPLACE FUNCTION public.get_customer_crm_rpc", 1)[1].split(
        "CREATE OR REPLACE FUNCTION public.rotate_business_qr_token_rpc", 1
    )[0]
    assert "FROM public.customers " not in crm_section
    assert "phone_hash" not in crm_section
    assert "phone_number" not in crm_section
    assert "user_has_business_access(p_business_id)" in crm_section
    assert "'inactive'" in crm_section
    assert "'at_risk'" in crm_section
    assert "'frequent'" in crm_section


def test_rec_action_rpc_enforces_role_transitions_and_audit_log():
    sql = MIGRATION.read_text(encoding="utf-8")
    assert "user_has_business_role(v_rec.business_id, ARRAY['owner', 'manager'])" in sql
    assert "p_new_status = 'cancelled' AND v_clean_note IS NULL" in sql
    assert "'recommendation_status_updated'" in sql
    assert "'qr_token_rotated'" in sql
    # Owners must not be allowed to set evaluated status directly
    assert "p_new_status NOT IN ('approved', 'in_progress', 'completed', 'cancelled')" in sql
