"""Secure CSV/XLSX validation, normalization, and mapping."""
from __future__ import annotations

import io
from typing import Any, Dict, List, Optional
import pandas as pd

from ..common.dates import parse_transaction_date, parse_transaction_time
from ..common.money import parse_inr_to_paise

MAX_FILE_SIZE_BYTES = 10 * 1024 * 1024  # 10 MB
ALLOWED_EXTENSIONS = {"csv", "xlsx", "xls"}
ALLOWED_MIME_TYPES = {
    "text/csv",
    "application/csv",
    "text/plain",
    "application/vnd.ms-excel",
    "application/vnd.openxmlformats-officedocument.spreadsheetml.sheet",
}


def validate_upload_file(filename: str, content: bytes, mime_type: Optional[str] = None) -> str:
    """Validate extension, size limit, MIME type, and file signature."""
    if not filename or "." not in filename:
        raise ValueError("Missing file extension")
    ext = filename.rsplit(".", 1)[-1].lower()
    if ext not in ALLOWED_EXTENSIONS:
        raise ValueError(f"Unsupported or disallowed file extension: .{ext}")

    if not content:
        raise ValueError("Uploaded file is empty")
    if len(content) > MAX_FILE_SIZE_BYTES:
        raise ValueError("File exceeds 10 MB maximum size limit")

    if mime_type and mime_type.lower() not in ALLOWED_MIME_TYPES:
        raise ValueError(f"Disallowed MIME type: {mime_type}")

    # Magic-byte sanity check to block disguised executables
    if ext == "xlsx" and not content.startswith(b"PK\x03\x04"):
        raise ValueError("Invalid XLSX signature (corrupted or non-Excel file)")
    if ext == "csv":
        if content.startswith((b"MZ", b"\x7fELF", b"PK\x03\x04")):
            raise ValueError("Disguised binary payload detected in CSV upload")
        try:
            content.decode("utf-8-sig")
        except UnicodeDecodeError as exc:
            raise ValueError("CSV must be valid UTF-8 text") from exc

    return ext


def parse_tabular_bytes(content: bytes, ext: str, header_row: int = 0) -> pd.DataFrame:
    """Parse CSV or XLSX into a clean DataFrame without dropping empty-looking strings."""
    if ext == "csv":
        df = pd.read_csv(io.BytesIO(content), header=header_row, dtype=str, keep_default_na=True)
    else:
        df = pd.read_excel(io.BytesIO(content), header=header_row, engine="openpyxl", dtype=str)
    # Remove completely blank rows cleanly while tracking original Excel/CSV line offsets
    df = df.dropna(how="all")
    df.columns = [str(c).strip() for c in df.columns]
    return df


def apply_column_mapping(row: Dict[str, Any], mapping: Dict[str, str]) -> Dict[str, Any]:
    """Map source CSV/XLSX columns onto canonical VyaparIQ fields."""
    if not mapping:
        return {str(k).strip().lower().replace(" ", "_"): v for k, v in row.items()}

    normalized_map = {k.strip().lower(): v for k, v in mapping.items()}
    result: Dict[str, Any] = {}
    for src_col, val in row.items():
        src_norm = str(src_col).strip()
        target = mapping.get(src_norm) or normalized_map.get(src_norm.lower())
        if target:
            result[target] = val
        else:
            fallback_key = src_norm.lower().replace(" ", "_")
            if fallback_key not in result:
                result[fallback_key] = val
    return result


def normalize_sales_row(mapped: Dict[str, Any], business_id: str) -> tuple[Optional[Dict[str, Any]], List[str], List[str]]:
    """
    Validate and normalize one mapped sales transaction row into exact integer paise.
    Returns (normalized_record_or_None, errors, warnings).
    """
    errors: List[str] = []
    warnings: List[str] = []

    raw_date = mapped.get("transaction_date") or mapped.get("date")
    tx_date = None
    try:
        tx_date = parse_transaction_date(raw_date)
    except ValueError as e:
        errors.append(str(e))

    # Amount normalization: accepts either rupees ('gross_amount', 'total') or explicit '_paise'
    gross_paise: Optional[int] = None
    if _present(mapped.get("gross_amount_paise")):
        try:
            gross_paise = int(str(mapped["gross_amount_paise"]).strip())
            if gross_paise < 0:
                errors.append("gross_amount_paise cannot be negative")
        except ValueError:
            errors.append(f"Invalid integer gross_amount_paise: {mapped.get('gross_amount_paise')!r}")
    elif _present(mapped.get("gross_amount")) or _present(mapped.get("total")) or _present(mapped.get("line_total")):
        raw_amt = mapped.get("gross_amount") or mapped.get("total") or mapped.get("line_total")
        try:
            gross_paise = parse_inr_to_paise(raw_amt, allow_negative=False)
        except ValueError as e:
            errors.append(str(e))
    else:
        errors.append("Missing required amount column (gross_amount / gross_amount_paise)")

    discount_paise = 0
    if _present(mapped.get("discount_paise")):
        try:
            discount_paise = int(str(mapped["discount_paise"]).strip())
            if discount_paise < 0:
                errors.append("discount_paise cannot be negative")
        except ValueError:
            errors.append("Invalid discount_paise")
    elif _present(mapped.get("discount")) or _present(mapped.get("discount_amount")):
        try:
            discount_paise = parse_inr_to_paise(mapped.get("discount") or mapped.get("discount_amount"))
        except ValueError as e:
            errors.append(str(e))

    refund_paise = 0
    if _present(mapped.get("refund_paise")):
        try:
            refund_paise = int(str(mapped["refund_paise"]).strip())
            if refund_paise < 0:
                errors.append("refund_paise cannot be negative")
        except ValueError:
            errors.append("Invalid refund_paise")
    elif _present(mapped.get("refund")) or _present(mapped.get("refund_amount")):
        try:
            refund_paise = parse_inr_to_paise(mapped.get("refund") or mapped.get("refund_amount"))
        except ValueError as e:
            errors.append(str(e))

    qty = 1
    if _present(mapped.get("quantity")):
        try:
            qty = int(float(str(mapped["quantity"]).strip()))
            if qty <= 0:
                errors.append("quantity must be positive")
        except ValueError:
            errors.append(f"Invalid quantity: {mapped.get('quantity')!r}")

    tx_ref_raw = mapped.get("transaction_reference") or mapped.get("external_transaction_id")
    tx_ref = str(tx_ref_raw).strip() if _present(tx_ref_raw) else None
    if not tx_ref:
        warnings.append("Missing transaction_reference; fallback fingerprint deduplication will be applied")

    item_name = str(mapped.get("item_name") or mapped.get("product_name") or "").strip() or None
    category = str(mapped.get("category") or "").strip() or None
    payment_method = str(mapped.get("payment_method") or "").strip().lower() or None
    staff_ref = str(mapped.get("staff_ref") or mapped.get("staff_id") or "").strip() or None
    customer_ref_hash = str(mapped.get("customer_ref_hash") or "").strip() or None
    tx_time = parse_transaction_time(mapped.get("transaction_time") or mapped.get("transaction_timestamp"))

    if errors or tx_date is None or gross_paise is None:
        return None, errors, warnings

    if discount_paise + refund_paise > gross_paise:
        warnings.append("Discounts + refunds exceed gross amount; net revenue will be negative")

    record = {
        "business_id": business_id,
        "transaction_reference": tx_ref,
        "transaction_date": tx_date.isoformat(),
        "transaction_time": tx_time.isoformat() if tx_time else None,
        "item_name": item_name,
        "category": category,
        "quantity": qty,
        "gross_amount_paise": gross_paise,
        "discount_paise": discount_paise,
        "refund_paise": refund_paise,
        "net_amount_paise": gross_paise - discount_paise - refund_paise,
        "payment_method": payment_method,
        "staff_ref": staff_ref,
        "customer_ref_hash": customer_ref_hash,
    }
    return record, errors, warnings


def _present(val: Any) -> bool:
    if val is None:
        return False
    if isinstance(val, float) and pd.isna(val):
        return False
    s = str(val).strip()
    return bool(s) and s.lower() not in {"nan", "none", "null", "nat"}
