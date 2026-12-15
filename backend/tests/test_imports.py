"""Automated tests for CSV/XLSX import validation, INR/date normalization, dedup & retry."""
from __future__ import annotations

import io
import openpyxl
import pytest

from backend.app.imports.pipeline import ImportPipelineService
from backend.app.imports.validator import validate_upload_file
from backend.app.security.auth import ActorContext, AuthorizationError

ADMIN = ActorContext(user_id="admin-1", role="admin", account_status="active")
OWNER = ActorContext(
    user_id="owner-1", role="shopkeeper", account_status="active", authorized_business_ids=frozenset({"biz-1"})
)


def _make_xlsx_bytes(rows: list[list[object]]) -> bytes:
    wb = openpyxl.Workbook()
    ws = wb.active
    for r in rows:
        ws.append(r)
    buf = io.BytesIO()
    wb.save(buf)
    return buf.getvalue()


def test_owner_cannot_import_data():
    pipeline = ImportPipelineService()
    csv_bytes = b"transaction_reference,transaction_date,gross_amount\nINV-1,2026-10-01,250\n"
    with pytest.raises(AuthorizationError):
        pipeline.stage_and_process(OWNER, business_id="biz-1", filename="sales.csv", content=csv_bytes)


def test_blocks_executable_extension_and_disguised_binary():
    with pytest.raises(ValueError, match="extension"):
        validate_upload_file("payload.exe", b"MZ\x90\x00")
    with pytest.raises(ValueError, match="Disguised binary"):
        validate_upload_file("fake.csv", b"MZ\x90\x00hello")


def test_valid_csv_with_indian_dates_inr_and_column_mapping():
    pipeline = ImportPipelineService()
    csv_data = (
        "Bill No,Bill Date,Item Name,Qty,Total,Discount,Refund,Payment Mode\n"
        "B-101,15/10/2026,Gujarati Thali,2,\"₹500.50\",₹50,0,UPI\n"
        "B-102,16-10-2026,Buttermilk,1,Rs. 40,0,0,Cash\n"
        ",,,,,,,\n"
    ).encode("utf-8")

    summary = pipeline.stage_and_process(
        ADMIN,
        business_id="biz-1",
        filename="keshav.csv",
        content=csv_data,
        column_mapping={
            "Bill No": "transaction_reference",
            "Bill Date": "transaction_date",
            "Item Name": "item_name",
            "Qty": "quantity",
            "Total": "gross_amount",
            "Discount": "discount",
            "Refund": "refund",
            "Payment Mode": "payment_method",
        },
    )
    assert summary.import_status == "completed"
    assert summary.successful_rows == 2
    txs = pipeline.stored_transactions["biz-1"]
    assert txs[0]["gross_amount_paise"] == 50050
    assert txs[0]["discount_paise"] == 5000
    assert txs[0]["net_amount_paise"] == 45050
    assert txs[0]["transaction_date"] == "2026-10-15"
    assert txs[1]["gross_amount_paise"] == 4000


def test_valid_xlsx_import_and_duplicate_file_rejection():
    pipeline = ImportPipelineService()
    xlsx_bytes = _make_xlsx_bytes([
        ["transaction_reference", "transaction_date", "gross_amount", "item_name"],
        ["SAL-1", "2026-10-20", "1200", "Hair Spa"],
        ["SAL-2", "21/10/2026", "800", "Haircut"],
    ])
    summary = pipeline.stage_and_process(ADMIN, business_id="biz-2", filename="salon.xlsx", content=xlsx_bytes)
    assert summary.import_status == "completed"
    assert summary.successful_rows == 2

    # Re-importing the exact same file must be rejected (no double counting)
    with pytest.raises(ValueError, match="Duplicate file upload"):
        pipeline.stage_and_process(ADMIN, business_id="biz-2", filename="salon_copy.xlsx", content=xlsx_bytes)


def test_partial_failures_dedup_missing_id_and_retry():
    pipeline = ImportPipelineService()
    csv_bad = (
        "transaction_reference,transaction_date,gross_amount,item_name\n"
        "INV-1,2026-10-01,250,Thali\n"
        "INV-1,2026-10-01,250,Thali\n"
        "INV-BAD,not-a-date,250,Thali\n"
        ",2026-10-02,100,Tea\n"
        ",2026-10-02,100,Tea\n"
    ).encode("utf-8")

    summary = pipeline.stage_and_process(ADMIN, business_id="biz-3", filename="mixed.csv", content=csv_bad)
    assert summary.import_status == "completed_with_errors"
    assert summary.successful_rows == 2  # INV-1 + first missing-ID Tea
    assert summary.duplicate_rows == 1   # duplicate INV-1
    assert summary.ambiguous_duplicate_rows == 1  # second identical Tea without external ID
    assert summary.failed_rows == 1      # bad date row logged, never silently dropped

    # Verify failed-only retry succeeds after fixing bad row
    csv_retry = b"transaction_reference,transaction_date,gross_amount,item_name\nINV-BAD,2026-10-03,250,Thali\n"
    retry_summary = pipeline.stage_and_process(
        ADMIN,
        business_id="biz-3",
        filename="mixed_retry.csv",
        content=csv_retry,
        allow_retry_of_import_id=summary.id,
    )
    assert retry_summary.import_status == "completed"
    assert len(pipeline.stored_transactions["biz-3"]) == 3
