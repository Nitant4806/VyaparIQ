"""Automated tests for RBAC, disabled accounts, multi-tenant isolation, and SQL hardening."""
from __future__ import annotations

from pathlib import Path
import pytest

from backend.app.auth.service import AuthService, UserRecord
from backend.app.businesses.service import BusinessService
from backend.app.security.audit import InMemoryAuditSink
from backend.app.security.auth import ActorContext, AuthorizationError, sanitize_audit_metadata


ADMIN = ActorContext(user_id="admin-1", role="admin", account_status="active")
OWNER_A = ActorContext(
    user_id="owner-a", role="shopkeeper", account_status="active", authorized_business_ids=frozenset({"biz-a"})
)
OWNER_B = ActorContext(
    user_id="owner-b", role="shopkeeper", account_status="active", authorized_business_ids=frozenset({"biz-b"})
)
DISABLED_OWNER = ActorContext(
    user_id="owner-a", role="shopkeeper", account_status="inactive", authorized_business_ids=frozenset({"biz-a"})
)


def test_tenant_isolation_between_business_a_and_b():
    svc = BusinessService()
    biz_a = svc.create_business(ADMIN, business_name="Keshav Kathiyawadi", category="restaurant", owner_id="owner-a")
    biz_b = svc.create_business(ADMIN, business_name="Aura Salon", category="salon", owner_id="owner-b")

    owner_a = ActorContext(
        user_id="owner-a", role="shopkeeper", account_status="active", authorized_business_ids=frozenset({biz_a.id})
    )
    assert svc.get_business(owner_a, biz_a.id).business_name == "Keshav Kathiyawadi"

    # Cross-tenant read & update blocked
    with pytest.raises(AuthorizationError):
        svc.get_business(owner_a, biz_b.id)
    with pytest.raises(AuthorizationError):
        svc.update_business(owner_a, biz_b.id, {"business_name": "Hacked"})


def test_owner_cannot_create_business_or_modify_restricted_fields():
    svc = BusinessService()
    biz_a = svc.create_business(ADMIN, business_name="Keshav", category="restaurant", owner_id="owner-a")
    owner_a = ActorContext(
        user_id="owner-a", role="shopkeeper", account_status="active", authorized_business_ids=frozenset({biz_a.id})
    )

    with pytest.raises(AuthorizationError):
        svc.create_business(owner_a, business_name="Unauthorized", category="retail", owner_id="owner-a")

    with pytest.raises(AuthorizationError):
        svc.update_business(owner_a, biz_a.id, {"status": "suspended"})

    updated = svc.update_business(owner_a, biz_a.id, {"city": "Gandhinagar"})
    assert updated.city == "Gandhinagar"


def test_disabled_user_session_blocked_and_admin_can_toggle_status():
    auth = AuthService()
    with pytest.raises(AuthorizationError):
        auth.verify_session_active(DISABLED_OWNER)

    user = UserRecord(id="owner-a", full_name="Owner A", email="a@test.com", role="shopkeeper")
    with pytest.raises(AuthorizationError):
        auth.set_account_status(OWNER_A, user, "inactive", "Unauthorized attempt")

    suspended = auth.set_account_status(ADMIN, user, "suspended", "Billing hold")
    assert suspended.account_status == "suspended"


def test_audit_metadata_never_retains_secrets():
    cleaned = sanitize_audit_metadata({
        "owner_email": "a@vyapariq.in",
        "password": "my-secret-password",
        "service_role_key": "sb_secret_xyz",
        "nested": {"token": "jwt-123"},
    })
    assert cleaned["password"] == "[REDACTED]"
    assert cleaned["service_role_key"] == "[REDACTED]"
    assert cleaned["nested"]["token"] == "[REDACTED]"
    assert cleaned["owner_email"] == "a@vyapariq.in"


def test_sql_hardening_migration_locks_promote_to_admin_and_views():
    sql = Path(__file__).resolve().parents[2].joinpath(
        "supabase/migrations/20241202000001_security_hardening_and_staging.sql"
    ).read_text(encoding="utf-8")

    assert "REVOKE ALL ON FUNCTION public.promote_to_admin(UUID) FROM PUBLIC, anon, authenticated;" in sql
    assert "trg_guard_user_sensitive_columns" in sql
    assert "trg_guard_business_sensitive_columns" in sql
    assert "SET (security_invoker = true)" in sql
    assert "CREATE TABLE IF NOT EXISTS public.import_rows" in sql
