# VyaparIQ CSV & Excel Import Workflow

Implemented in `backend/app/imports/` (`validator.py`, `dedup.py`, `pipeline.py`) and backed by `public.data_imports` + `public.import_rows`:

1. **File Security Validation**: Enforces `.csv`, `.xlsx`, `.xls` extensions, 10 MB limit, allowed MIME types, and binary signature verification (`PK\x03\x04` for XLSX; blocks `MZ` / ELF executables in CSV).
2. **Duplicate File Prevention**: Computes SHA-256 of raw file bytes (`file_sha256`). Unique partial index rejects re-importing an already-completed file for the same business.
3. **Header Inspection & Mapping**: Maps arbitrary POS headers (e.g. `Bill No`, `Bill Date`, `Total`, `Payment Mode`) to normalized VyaparIQ fields.
4. **Normalization**:
   - Dates (`backend/app/common/dates.py`): Supports `YYYY-MM-DD`, `DD/MM/YYYY`, `DD-MM-YYYY`, `DD MMM YYYY`, ISO timestamps.
   - INR Currency (`backend/app/common/money.py`): Parses `"₹1,250.50"`, `"Rs. 250"`, accounting negatives using `Decimal` → integer paise.
5. **Row Staging & Deduplication**:
   - When `transaction_reference` is provided, duplicates within the file or against existing records are logged in `import_rows` as `duplicate` without double-counting.
   - When `transaction_reference` is absent, a SHA-256 `row_fingerprint` detects identical records and flags them as `ambiguous_duplicate` for manual Super Admin review.
   - Invalid rows are preserved in `import_rows` with exact `validation_errors` and support retry via `allow_retry_of_import_id`.
6. **Atomic Summary Recalculation**: Valid imports invoke `recalculate_daily_summary_rpc` for affected dates.
