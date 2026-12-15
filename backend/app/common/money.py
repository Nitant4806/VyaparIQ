"""Shared zero-float integer paise currency utilities for VyaparIQ."""
from __future__ import annotations

import re
from decimal import Decimal, InvalidOperation, ROUND_HALF_UP
from typing import Any


_CURRENCY_CLEAN_RE = re.compile(r"[₹,\s]")


def parse_inr_to_paise(value: Any, *, allow_negative: bool = False) -> int:
    """
    Parse INR input (e.g., '₹1,250.50', '200', 250.0, '1,000') into exact integer paise.
    Uses Decimal (never binary float) to prevent rounding drift.
    """
    if value is None or (isinstance(value, float) and str(value) == "nan"):
        raise ValueError("Missing monetary value")

    raw = str(value).strip()
    if not raw or raw.lower() in {"nan", "none", "null", "-"}:
        raise ValueError("Empty monetary value")

    # Handle accounting negatives like (150.00)
    is_paren_neg = raw.startswith("(") and raw.endswith(")")
    if is_paren_neg:
        raw = "-" + raw[1:-1]

    raw = _CURRENCY_CLEAN_RE.sub("", raw)
    # Strip trailing 'INR' or 'Rs.' tokens safely
    raw = re.sub(r"^(rs\.?|inr)", "", raw, flags=re.IGNORECASE).strip()

    try:
        dec = Decimal(raw)
    except InvalidOperation as exc:
        raise ValueError(f"Invalid INR amount: {value!r}") from exc

    if dec < 0 and not allow_negative:
        raise ValueError(f"Negative amount not allowed here: {value!r}")

    paise = int((dec * Decimal("100")).quantize(Decimal("1"), rounding=ROUND_HALF_UP))
    return paise


def format_paise_inr(paise: int) -> str:
    """Format integer paise into Indian Rupee string without floating-point errors."""
    sign = "-" if paise < 0 else ""
    abs_p = abs(paise)
    rupees, rem = divmod(abs_p, 100)
    return f"{sign}₹{rupees:,}.{rem:02d}"
