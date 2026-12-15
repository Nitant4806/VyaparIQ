# VyaparIQ Database Schema

## Currency & Precision Convention
- All monetary columns store integer minor units (**paise**, `INTEGER` / `BIGINT`), `100 paise = ₹1.00`.
- Binary floating-point types (`FLOAT`, `DOUBLE PRECISION`) are never used for financial arithmetic.
- Calculated net columns use PostgreSQL generated columns (`net_amount_paise = gross_amount_paise - discount_paise - refund_paise`, `line_total_paise = quantity * unit_price_paise - discount_paise`).

## Core Tables & Relationships
| Table | Purpose | Key Constraints |
|---|---|---|
| `public.users` | Mirrors `auth.users` with role & `account_status` | `role` immutable for non-admins via trigger `trg_guard_user_sensitive_columns` |
| `public.businesses` | Multi-tenant client businesses (`restaurant`, `salon`, `spa`, `gym`, `retail`, `other`) | Restricted fields (`owner_id`, `status`, `category`, `currency`, `timezone`) locked via trigger |
| `public.business_memberships` | Authorized user-to-business roles (`owner`, `manager`, `staff`, `analyst`) | `UNIQUE(user_id, business_id)` |
| `public.subscriptions` | Offline-managed billing plans | `price_paise INTEGER` |
| `public.data_imports` | File upload audit (`file_sha256`, `duplicate_rows`, `error_summary`) | Unique partial index `(business_id, file_sha256)` on completed/partial imports |
| `public.import_rows` | Row-level staging & error audit (`raw_payload`, `normalized_payload`, `status`) | Indexed on `(import_id, status)` and `(business_id, row_fingerprint)` |
| `public.sales_transactions` | Source-of-truth sales transactions with optional `item_name`, `category`, `staff_ref`, `customer_ref_hash` | `UNIQUE(business_id, transaction_reference)` |
| `public.products` | Catalog items & services with optional `unit_cost_paise` | Ordered before `sales_items` for FK integrity |
| `public.sales_items` | Line-level item/service quantities & prices | FK to `sales_transactions` & nullable FK to `products` |
| `public.expenses` | Optional operating expenses (`expense_date`, `amount_paise`) | Linked to `businesses` & `data_imports` |
| `public.daily_summaries` | Derived daily KPIs (`calculation_version`, `total_quantity`, `average_order_value_paise`) | `UNIQUE(business_id, summary_date)` |
| `public.reports` | Report metadata (`draft`, `reviewed`, `published`, `archived`) | Versioned via `report_versions` |
| `public.report_versions` | Immutable report snapshot history (`report_content JSONB`, `revision_reason`) | `UNIQUE(report_id, version_number)` |
| `public.insights` & `public.recommendations` | Data-backed insights & actionable plans | Evidence & measurement fields |
| `public.audit_logs` | Immutable action trail (credentials redacted) | Admin-only read/insert |
| `public.notifications` & `public.daily_notes` | In-app alerts + owner daily comments | Strictly scoped per user/business |
