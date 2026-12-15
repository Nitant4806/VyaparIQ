"""Report draft -> reviewed -> published -> archived workflow + immutable version history."""
from __future__ import annotations

from datetime import datetime, timezone
from typing import Any, Dict, List, Optional
import uuid
from pydantic import BaseModel, Field

from ..security.auth import ActorContext, require_business_read_access, require_super_admin
from ..security.audit import InMemoryAuditSink


class ReportVersionRecord(BaseModel):
    id: str = Field(default_factory=lambda: str(uuid.uuid4()))
    report_id: str
    version_number: int
    report_content: Dict[str, Any]
    revision_reason: Optional[str] = None
    created_by: str
    created_at: str = Field(default_factory=lambda: datetime.now(timezone.utc).isoformat())


class ReportRecord(BaseModel):
    id: str = Field(default_factory=lambda: str(uuid.uuid4()))
    business_id: str
    title: str
    report_type: str
    report_period_start: str
    report_period_end: str
    report_status: str = "draft"  # draft | reviewed | published | archived
    current_version: int = 1
    report_content: Dict[str, Any]
    generated_by: str
    published_at: Optional[str] = None
    created_at: str = Field(default_factory=lambda: datetime.now(timezone.utc).isoformat())
    updated_at: str = Field(default_factory=lambda: datetime.now(timezone.utc).isoformat())


class ReportWorkflowService:
    def __init__(self, audit_sink: Optional[InMemoryAuditSink] = None) -> None:
        self._audit = audit_sink or InMemoryAuditSink()
        self.reports: Dict[str, ReportRecord] = {}
        self.versions: Dict[str, List[ReportVersionRecord]] = {}

    def create_draft(
        self,
        actor: ActorContext,
        *,
        business_id: str,
        title: str,
        report_type: str,
        period_start: str,
        period_end: str,
        report_content: Dict[str, Any],
    ) -> ReportRecord:
        require_super_admin(actor)
        report = ReportRecord(
            business_id=business_id,
            title=title,
            report_type=report_type,
            report_period_start=period_start,
            report_period_end=period_end,
            report_status="draft",
            current_version=1,
            report_content=report_content,
            generated_by=actor.user_id,
        )
        self.reports[report.id] = report
        self.versions[report.id] = [
            ReportVersionRecord(
                report_id=report.id,
                version_number=1,
                report_content=report_content,
                revision_reason="Initial draft",
                created_by=actor.user_id,
            )
        ]
        self._audit.record(actor, "report_draft_created", "report", business_id=business_id, entity_id=report.id)
        return report

    def mark_reviewed(self, actor: ActorContext, report_id: str, updated_content: Optional[Dict[str, Any]] = None) -> ReportRecord:
        require_super_admin(actor)
        report = self.reports[report_id]
        if updated_content is not None:
            next_ver = report.current_version + 1
            self.versions[report_id].append(
                ReportVersionRecord(
                    report_id=report_id,
                    version_number=next_ver,
                    report_content=updated_content,
                    revision_reason="Admin review edits",
                    created_by=actor.user_id,
                )
            )
            report = report.model_copy(
                update={
                    "report_status": "reviewed",
                    "current_version": next_ver,
                    "report_content": updated_content,
                    "updated_at": datetime.now(timezone.utc).isoformat(),
                }
            )
        else:
            report = report.model_copy(
                update={"report_status": "reviewed", "updated_at": datetime.now(timezone.utc).isoformat()}
            )
        self.reports[report_id] = report
        self._audit.record(actor, "report_reviewed", "report", business_id=report.business_id, entity_id=report_id)
        return report

    def publish(self, actor: ActorContext, report_id: str) -> ReportRecord:
        require_super_admin(actor)
        report = self.reports[report_id]
        if report.report_status not in {"draft", "reviewed"}:
            raise ValueError(f"Cannot publish report in status {report.report_status}")
        now = datetime.now(timezone.utc).isoformat()
        published = report.model_copy(
            update={"report_status": "published", "published_at": now, "updated_at": now}
        )
        self.reports[report_id] = published
        self._audit.record(
            actor,
            "report_published",
            "report",
            business_id=report.business_id,
            entity_id=report_id,
            metadata={"version": published.current_version},
        )
        return published

    def revise_published(
        self,
        actor: ActorContext,
        report_id: str,
        new_content: Dict[str, Any],
        revision_reason: str,
    ) -> ReportRecord:
        require_super_admin(actor)
        report = self.reports[report_id]
        next_ver = report.current_version + 1
        self.versions[report_id].append(
            ReportVersionRecord(
                report_id=report_id,
                version_number=next_ver,
                report_content=new_content,
                revision_reason=revision_reason,
                created_by=actor.user_id,
            )
        )
        updated = report.model_copy(
            update={
                "current_version": next_ver,
                "report_content": new_content,
                "updated_at": datetime.now(timezone.utc).isoformat(),
            }
        )
        self.reports[report_id] = updated
        self._audit.record(
            actor,
            "report_revised",
            "report",
            business_id=report.business_id,
            entity_id=report_id,
            reason=revision_reason,
            metadata={"new_version": next_ver},
        )
        return updated

    def list_visible_reports(self, actor: ActorContext, business_id: str) -> List[ReportRecord]:
        require_business_read_access(actor, business_id)
        rows = [r for r in self.reports.values() if r.business_id == business_id]
        if not actor.is_super_admin:
            rows = [r for r in rows if r.report_status == "published"]
        return rows

    def get_versions(self, actor: ActorContext, report_id: str) -> List[ReportVersionRecord]:
        require_super_admin(actor)
        return list(self.versions.get(report_id, []))
