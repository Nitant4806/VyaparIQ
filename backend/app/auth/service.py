"""Auth & user lifecycle service."""
from __future__ import annotations

from typing import Optional
from pydantic import BaseModel

from ..security.auth import ActorContext, AuthorizationError, require_super_admin
from ..security.audit import InMemoryAuditSink


class UserRecord(BaseModel):
    id: str
    full_name: str
    email: str
    role: str
    account_status: str = "active"
    preferred_language: str = "en"


class AuthService:
    """Admin-controlled account lifecycle (no public self-registration)."""

    def __init__(self, audit_sink: Optional[InMemoryAuditSink] = None) -> None:
        self._audit = audit_sink or InMemoryAuditSink()

    def set_account_status(
        self,
        actor: ActorContext,
        target_user: UserRecord,
        new_status: str,
        reason: str,
    ) -> UserRecord:
        require_super_admin(actor)
        if new_status not in {"active", "inactive", "suspended"}:
            raise ValueError(f"Invalid account_status: {new_status}")
        updated = target_user.model_copy(update={"account_status": new_status})
        self._audit.record(
            actor,
            f"user_status_{new_status}",
            "user",
            entity_id=target_user.id,
            metadata={"old_status": target_user.account_status, "new_status": new_status},
            reason=reason,
        )
        return updated

    @staticmethod
    def verify_session_active(actor: Optional[ActorContext]) -> ActorContext:
        if actor is None:
            raise AuthorizationError("No active session")
        if not actor.is_active:
            raise AuthorizationError("User account is disabled or suspended")
        return actor
