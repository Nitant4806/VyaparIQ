"""Multi-tenant business management service."""
from __future__ import annotations

from typing import Optional
import uuid
from pydantic import BaseModel

from ..security.auth import (
    ActorContext,
    filter_owner_business_updates,
    require_business_read_access,
    require_super_admin,
)
from ..security.audit import InMemoryAuditSink

ALLOWED_CATEGORIES = {"restaurant", "cafe", "salon", "spa", "gym", "retail", "other"}
ACTIVE_CATEGORIES = {"restaurant", "cafe", "salon"}


class BusinessRecord(BaseModel):
    id: str
    business_name: str
    category: str
    owner_id: str
    address: Optional[str] = None
    city: Optional[str] = None
    state: Optional[str] = None
    currency: str = "INR"
    timezone: str = "Asia/Kolkata"
    status: str = "active"


class BusinessService:
    def __init__(self, audit_sink: Optional[InMemoryAuditSink] = None) -> None:
        self._audit = audit_sink or InMemoryAuditSink()
        self._store: dict[str, BusinessRecord] = {}

    def create_business(
        self,
        actor: ActorContext,
        *,
        business_name: str,
        category: str,
        owner_id: str,
        city: Optional[str] = None,
        state: Optional[str] = None,
    ) -> BusinessRecord:
        require_super_admin(actor)
        if category not in ALLOWED_CATEGORIES:
            raise ValueError(f"Unsupported category: {category}")
        biz = BusinessRecord(
            id=str(uuid.uuid4()),
            business_name=business_name.strip(),
            category=category,
            owner_id=owner_id,
            city=city,
            state=state,
        )
        self._store[biz.id] = biz
        self._audit.record(
            actor,
            "business_created",
            "business",
            business_id=biz.id,
            entity_id=biz.id,
            metadata={"business_name": biz.business_name, "category": biz.category},
        )
        return biz

    def get_business(self, actor: ActorContext, business_id: str) -> BusinessRecord:
        require_business_read_access(actor, business_id)
        if business_id not in self._store:
            raise KeyError(f"Business {business_id} not found")
        return self._store[business_id]

    def update_business(self, actor: ActorContext, business_id: str, updates: dict) -> BusinessRecord:
        biz = self.get_business(actor, business_id)
        safe_updates = updates if actor.is_super_admin else filter_owner_business_updates(updates)
        updated = biz.model_copy(update=safe_updates)
        self._store[business_id] = updated
        self._audit.record(
            actor,
            "business_updated",
            "business",
            business_id=business_id,
            entity_id=business_id,
            metadata={"updated_fields": sorted(safe_updates.keys())},
        )
        return updated
