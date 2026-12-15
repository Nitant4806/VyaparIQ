"""Deterministic file SHA-256 and transaction deduplication strategy."""
from __future__ import annotations

import hashlib
from typing import Dict, Set, Tuple


def compute_file_sha256(content: bytes) -> str:
    """Compute SHA-256 digest of uploaded file bytes to detect duplicate file uploads."""
    return hashlib.sha256(content).hexdigest()


def compute_row_fingerprint(record: Dict) -> str:
    """
    Documented fallback fingerprint when source file lacks external transaction_reference.
    Uses business_id + date + time + item_name + gross_amount_paise + quantity + payment_method.
    """
    parts = [
        str(record.get("business_id", "")),
        str(record.get("transaction_date", "")),
        str(record.get("transaction_time") or ""),
        str(record.get("item_name") or "").strip().lower(),
        str(record.get("gross_amount_paise", 0)),
        str(record.get("quantity", 1)),
        str(record.get("payment_method") or "").strip().lower(),
    ]
    raw = "|".join(parts).encode("utf-8")
    return hashlib.sha256(raw).hexdigest()


def classify_duplicate_status(
    record: Dict,
    existing_refs: Set[str],
    existing_fingerprints: Set[str],
    seen_refs_in_file: Set[str],
    seen_fps_in_file: Set[str],
) -> Tuple[str, str]:
    """
    Classify whether a normalized row is unique, a hard duplicate (matching external ID),
    or an ambiguous_duplicate (missing external ID, matching fallback fingerprint).
    Returns (status, fingerprint).
    """
    fp = compute_row_fingerprint(record)
    ref = record.get("transaction_reference")

    if ref:
        if ref in existing_refs or ref in seen_refs_in_file:
            return "duplicate", fp
        seen_refs_in_file.add(ref)
        return "valid", fp

    if fp in existing_fingerprints or fp in seen_fps_in_file:
        return "ambiguous_duplicate", fp
    seen_fps_in_file.add(fp)
    return "ambiguous_unique", fp
