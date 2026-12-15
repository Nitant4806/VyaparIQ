"""End-to-end staged CSV/XLSX import pipeline with retry & audit safety."""
from __future__ import annotations

from datetime import datetime, timezone
from typing import Any, Dict, List, Optional
import uuid
from pydantic import BaseModel, Field

from ..security.auth import ActorContext, require_super_admin
from ..security.audit import InMemoryAuditSink
from .dedup import classify_duplicate_status, compute_file_sha256
from .validator import apply_column_mapping, normalize_sales_row, parse_tabular_bytes, validate_upload_file


class ImportRowStage(BaseModel):
    id: str = Field(default_factory=lambda: str(uuid.uuid4()))
    import_id: str
    business_id: str
    row_number: int
    raw_payload: Dict[str, Any]
    normalized_payload: Optional[Dict[str, Any]] = None
    row_fingerprint: Optional[str] = None
    status: str  # pending | valid | invalid | duplicate | ambiguous_duplicate | imported
    validation_errors: List[str] = Field(default_factory=list)
    warnings: List[str] = Field(default_factory=list)


class DataImportSummary(BaseModel):
    id: str = Field(default_factory=lambda: str(uuid.uuid4()))
    business_id: str
    uploaded_by: str
    original_filename: str
    file_type: str
    file_sha256: str
    import_status: str  # pending | processing | completed | completed_with_errors | failed
    total_rows: int = 0
    successful_rows: int = 0
    failed_rows: int = 0
    duplicate_rows: int = 0
    ambiguous_duplicate_rows: int = 0
    preview: List[Dict[str, Any]] = Field(default_factory=list)
    staged_rows: List[ImportRowStage] = Field(default_factory=list)
    affected_dates: List[str] = Field(default_factory=list)
    completed_at: Optional[str] = None


class ImportPipelineService:
    """In-memory / repository-backed import coordinator preserving staging rows & idempotency."""

    def __init__(self, audit_sink: Optional[InMemoryAuditSink] = None) -> None:
        self._audit = audit_sink or InMemoryAuditSink()
        self.imports: Dict[str, DataImportSummary] = {}
        self.completed_hashes: Dict[tuple[str, str], str] = {}
        self.stored_transactions: Dict[str, List[Dict[str, Any]]] = {}

    def stage_and_process(
        self,
        actor: ActorContext,
        *,
        business_id: str,
        filename: str,
        content: bytes,
        column_mapping: Optional[Dict[str, str]] = None,
        mime_type: Optional[str] = None,
        confirm: bool = True,
        allow_retry_of_import_id: Optional[str] = None,
    ) -> DataImportSummary:
        require_super_admin(actor)
        ext = validate_upload_file(filename, content, mime_type=mime_type)
        file_hash = compute_file_sha256(content)

        if allow_retry_of_import_id is None and (business_id, file_hash) in self.completed_hashes:
            existing_id = self.completed_hashes[(business_id, file_hash)]
            raise ValueError(f"Duplicate file upload rejected (matches completed import {existing_id})")

        df = parse_tabular_bytes(content, ext)
        import_id = allow_retry_of_import_id or str(uuid.uuid4())
        summary = DataImportSummary(
            id=import_id,
            business_id=business_id,
            uploaded_by=actor.user_id,
            original_filename=filename,
            file_type=ext,
            file_sha256=file_hash,
            import_status="processing",
            total_rows=len(df),
        )

        existing_txs = self.stored_transactions.setdefault(business_id, [])
        existing_refs = {tx["transaction_reference"] for tx in existing_txs if tx.get("transaction_reference")}
        existing_fps = {tx["row_fingerprint"] for tx in existing_txs if tx.get("row_fingerprint")}
        seen_refs_in_file: set[str] = set()
        seen_fps_in_file: set[str] = set()

        valid_to_commit: List[Dict[str, Any]] = []
        affected_dates: set[str] = set()

        for row_offset, (_, raw_series) in enumerate(df.iterrows(), start=1):
            raw_dict = {str(k): (None if raw_series[k] != raw_series[k] else raw_series[k]) for k in df.columns}
            mapped = apply_column_mapping(raw_dict, column_mapping or {})
            normalized, errors, warnings = normalize_sales_row(mapped, business_id)

            if errors or normalized is None:
                summary.failed_rows += 1
                summary.staged_rows.append(
                    ImportRowStage(
                        import_id=import_id,
                        business_id=business_id,
                        row_number=row_offset,
                        raw_payload=raw_dict,
                        status="invalid",
                        validation_errors=errors,
                        warnings=warnings,
                    )
                )
                continue

            dup_status, fp = classify_duplicate_status(
                normalized, existing_refs, existing_fps, seen_refs_in_file, seen_fps_in_file
            )
            normalized["row_fingerprint"] = fp
            normalized["source_import_id"] = import_id

            if dup_status == "duplicate":
                summary.duplicate_rows += 1
                summary.staged_rows.append(
                    ImportRowStage(
                        import_id=import_id,
                        business_id=business_id,
                        row_number=row_offset,
                        raw_payload=raw_dict,
                        normalized_payload=normalized,
                        row_fingerprint=fp,
                        status="duplicate",
                        warnings=["Skipped duplicate transaction_reference"],
                    )
                )
                continue

            if dup_status == "ambiguous_duplicate":
                summary.ambiguous_duplicate_rows += 1
                summary.staged_rows.append(
                    ImportRowStage(
                        import_id=import_id,
                        business_id=business_id,
                        row_number=row_offset,
                        raw_payload=raw_dict,
                        normalized_payload=normalized,
                        row_fingerprint=fp,
                        status="ambiguous_duplicate",
                        warnings=["Flagged matching row fingerprint without external ID for manual review"],
                    )
                )
                continue

            if not normalized.get("transaction_reference"):
                normalized["transaction_reference"] = f"FP-{fp[:16]}"

            summary.staged_rows.append(
                ImportRowStage(
                    import_id=import_id,
                    business_id=business_id,
                    row_number=row_offset,
                    raw_payload=raw_dict,
                    normalized_payload=normalized,
                    row_fingerprint=fp,
                    status="imported" if confirm else "valid",
                    warnings=warnings,
                )
            )
            valid_to_commit.append(normalized)
            affected_dates.add(normalized["transaction_date"])
            if len(summary.preview) < 20:
                summary.preview.append(normalized)

        if not confirm:
            summary.import_status = "pending"
            summary.successful_rows = len(valid_to_commit)
            self.imports[import_id] = summary
            return summary

        if valid_to_commit:
            existing_txs.extend(valid_to_commit)
            summary.successful_rows = len(valid_to_commit)
            summary.affected_dates = sorted(affected_dates)

        if summary.successful_rows == 0 and (summary.failed_rows > 0 or summary.total_rows == 0):
            summary.import_status = "failed"
        elif summary.failed_rows > 0 or summary.duplicate_rows > 0 or summary.ambiguous_duplicate_rows > 0:
            summary.import_status = "completed_with_errors"
            self.completed_hashes[(business_id, file_hash)] = import_id
        else:
            summary.import_status = "completed"
            self.completed_hashes[(business_id, file_hash)] = import_id

        summary.completed_at = datetime.now(timezone.utc).isoformat()
        self.imports[import_id] = summary
        self._audit.record(
            actor,
            f"import_{summary.import_status}",
            "data_import",
            business_id=business_id,
            entity_id=import_id,
            metadata={
                "filename": filename,
                "total_rows": summary.total_rows,
                "successful_rows": summary.successful_rows,
                "failed_rows": summary.failed_rows,
                "duplicate_rows": summary.duplicate_rows,
            },
        )
        return summary
