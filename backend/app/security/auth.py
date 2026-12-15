"""Server-side RBAC, disabled-account enforcement, and tenant-isolation guards."""
from __future__ import annotations

from dataclasses import dataclass
from typing import Iterable, Optional


class AuthorizationError(PermissionError):
    """Raised when caller lacks permission or tenant membership."""


@dataclass(frozen=True)
class ActorContext:
    user_id: str
    role: str  # 'admin' | 'shopkeeper' | 'analyst' | 'manager'
    account_status: str  # 'active' | 'inactive' | 'suspended'
    authorized_business_ids: frozenset[str] = frozenset()

    @property
    def is_active(self) -> bool:
        return self.account_status == "active"

    @property
    def is_super_admin(self) -> bool:
        return self.is_active and self.role == "admin"

    def can_read_business(self, business_id: str) -> bool:
        if not self.is_active:
            return False
        if self.is_super_admin:
            return True
        return business_id in self.authorized_business_ids


def require_super_admin(actor: Optional[ActorContext]) -> ActorContext:
    """Reject any non-admin or disabled/suspended account."""
    if actor is None:
        raise AuthorizationError("Authentication required")
    if not actor.is_active:
        raise AuthorizationError("Account is disabled or suspended")
    if not actor.is_super_admin:
        raise AuthorizationError("Super Admin authorization required")
    return actor


def require_business_read_access(actor: Optional[ActorContext], business_id: str) -> ActorContext:
    """Enforce strict multi-tenant isolation on read operations."""
    if actor is None:
        raise AuthorizationError("Authentication required")
    if not actor.is_active:
        raise AuthorizationError("Account is disabled or suspended")
    if not actor.can_read_business(business_id):
        raise AuthorizationError(f"Tenant access denied for business {business_id}")
    return actor


def sanitize_audit_metadata(payload: Optional[dict]) -> dict:
    """Strip passwords, tokens, keys, or OTPs before storing audit logs."""
    if not payload:
        return {}
    sensitive_keys = {"password", "token", "access_token", "refresh_token", "secret", "service_role_key", "otp"}
    cleaned = {}
    for k, v in payload.items():
        if str(k).lower() in sensitive_keys:
            cleaned[k] = "[REDACTED]"
        elif isinstance(v, dict):
            cleaned[k] = sanitize_audit_metadata(v)
        else:
            cleaned[k] = v
    return cleaned


def filter_owner_business_updates(updates: dict, allowed: Iterable[str] = ("business_name", "address", "city", "state", "logo_url")) -> dict:
    """Prevent shopkeepers from updating owner_id, status, category, or currency."""
    allowed_set = set(allowed)
    blocked = [k for k in updates if k not in allowed_set]
    if blocked:
        raise AuthorizationError(f"Restricted fields cannot be modified by owner: {', '.join(sorted(blocked))}")
    return dict(updates)
