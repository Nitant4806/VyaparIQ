"""Audit logging helper for administrative and security-sensitive actions."""
from __future__ import annotations

from datetime import datetime, timezone
from typing import Any, Optional
import uuid

from pydantic import BaseModel, Field
from .auth import ActorContext, sanitize_audit_metadata


class AuditLogEntry(BaseModel):
    id: str = Field(default_factory=lambda: str(uuid.uuid4()))
    actor_user_id: str
    business_id: Optional[str] = None
    action: str
    entity_type: str
    entity_id: Optional[str] = None
    metadata: dict[str, Any] = Field(default_factory=dict)
    reason: Optional[str] = None
    created_at: str = Field(default_factory=lambda: datetime.now(timezone.utc).isoformat())


class InMemoryAuditSink:
    """In-memory sink for deterministic verification in unit tests."""
    def __init__(self) -> None:
        self.entries: list[AuditLogEntry] = []

    def record(
        self,
        actor: ActorContext,
        action: str,
        entity_type: str,
        *,
        business_id: Optional[str] = None,
        entity_id: Optional[str] = None,
        metadata: Optional[dict[str, Any]] = None,
        reason: Optional[str] = None,
    ) -> AuditLogEntry:
        entry = AuditLogEntry(
            actor_user_id=actor.user_id,
            business_id=business_id,
            action=action,
            entity_type=entity_type,
            entity_id=entity_id,
            metadata=sanitize_audit_metadata(metadata),
            reason=reason,
        )
        self.entries.append(entry)
        return entry
