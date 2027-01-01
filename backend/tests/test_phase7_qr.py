"""Security & logic tests for Phase 7 QR Customer Check-In module."""
import hashlib
import hmac
import re
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
EDGE_FN = ROOT / "supabase" / "functions" / "qr-checkin" / "index.ts"
WEB_PAGE = ROOT / "web" / "qr-checkin" / "index.html"


def normalize_indian_phone(raw: str) -> str | None:
    digits = re.sub(r"\D", "", raw)
    if len(digits) == 10 and digits[0] in "6789":
        return f"+91{digits}"
    if len(digits) == 12 and digits.startswith("91") and digits[2] in "6789":
        return f"+{digits}"
    return None


def hash_phone(pepper: str, normalized: str) -> str:
    return hmac.new(pepper.encode(), normalized.encode(), hashlib.sha256).hexdigest()


def test_qr_artifacts_exist_and_enforce_security_guards() -> None:
    assert EDGE_FN.exists()
    assert WEB_PAGE.exists()

    ts = EDGE_FN.read_text(encoding="utf-8")
    assert "CUSTOMER_PHONE_PEPPER" in ts
    assert "body.confirm !== true" in ts
    assert "body.consent !== true" in ts
    assert "60 * 60 * 1000" in ts  # 60-minute dedup window
    assert "deduplicated: true" in ts
    assert "hmacSha256Hex" in ts
    assert "dev:${business.id}:${devToken}" in ts
    assert "Device Guest" in ts
    assert "feedback_saved" in ts
    # Never accept raw business_id from client
    assert "body.business_id" not in ts

    html = WEB_PAGE.read_text(encoding="utf-8")
    assert "No phone required!" in html
    assert "device_token" in html
    assert "consent" in html.lower()
    assert "Confirm Visit" in html


def test_phone_normalization_and_hmac_hashing() -> None:
    p1 = normalize_indian_phone("9876543210")
    p2 = normalize_indian_phone("+91 98765-43210")
    assert p1 == "+919876543210"
    assert p2 == "+919876543210"
    assert normalize_indian_phone("12345") is None

    h1 = hash_phone("pepper-secret", p1)
    h2 = hash_phone("pepper-secret", p2)
    assert h1 == h2
    assert "9876543210" not in h1
