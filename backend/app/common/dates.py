"""Multi-format Indian and ISO date/time parser."""
from __future__ import annotations

from datetime import date, datetime, time
from typing import Any, Optional

_DATE_FORMATS = (
    "%Y-%m-%d",
    "%d-%m-%Y",
    "%d/%m/%Y",
    "%d/%m/%y",
    "%d-%m-%y",
    "%Y/%m/%d",
    "%d %b %Y",
    "%d %B %Y",
    "%m/%d/%Y",
)


def parse_transaction_date(value: Any) -> date:
    """Parse common Indian & ISO date formats into a normalized date object."""
    if isinstance(value, datetime):
        return value.date()
    if isinstance(value, date):
        return value

    raw = str(value or "").strip()
    if not raw or raw.lower() in {"nan", "nat", "none", "null"}:
        raise ValueError("Missing transaction date")

    # Handle ISO datetime strings such as '2026-10-15T14:30:00Z'
    date_part = raw.split("T")[0].split(" ")[0] if "T" in raw else raw
    for fmt in _DATE_FORMATS:
        try:
            return datetime.strptime(date_part, fmt).date()
        except ValueError:
            continue

    # Last fallback for strings like '2026-10-15 14:22:00'
    for fmt in ("%Y-%m-%d %H:%M:%S", "%d/%m/%Y %H:%M:%S", "%d-%m-%Y %H:%M:%S"):
        try:
            return datetime.strptime(raw, fmt).date()
        except ValueError:
            continue

    raise ValueError(f"Unrecognized date format: {value!r}")


def parse_transaction_time(value: Any) -> Optional[time]:
    """Parse optional transaction timestamp/time string into time, returning None if absent."""
    if value is None:
        return None
    if isinstance(value, datetime):
        return value.time().replace(microsecond=0)
    if isinstance(value, time):
        return value.replace(microsecond=0)

    raw = str(value).strip()
    if not raw or raw.lower() in {"nan", "nat", "none", "null"}:
        return None

    for fmt in ("%H:%M:%S", "%H:%M", "%I:%M %p", "%I:%M:%S %p"):
        try:
            return datetime.strptime(raw, fmt).time()
        except ValueError:
            continue
    return None
