# VyaparIQ Sample Data Guide (Restaurant, Café & Salon)

All sample datasets cover **30 complete days (`2026-11-27` to `2026-12-26`)** with zero future dates and exact mathematical reconciliation (`net = gross - discounts - refunds`).

## Option A — Instant Live Seed (All Existing Businesses at Once)
1. Make sure you have run these migrations in **Supabase SQL Editor** first:
   - `20241222000001_phase2_core_schema_and_rls.sql` (already live)
   - `20241222000002_phase5_kpi_analytics_rpcs.sql`
   - `20241222000003_phase6_diagnostics_engine.sql`
   - `20241227000001_customer_crm_and_rec_actions.sql`
2. Paste and run **`sample_data/seed_live_supabase_sample.sql`** in Supabase SQL Editor.
   - Safe and idempotent (`ON CONFLICT DO NOTHING`, never deletes your existing rows).
   - Automatically fills every active `restaurant`, `cafe`, and `salon` business with products/services, 30 days of bills + daily summaries, monthly expenses, privacy-safe QR customers (New, Returning, Frequent, At-Risk, Inactive), feedback ratings, and sample recommendations.

## Option B — Upload CSVs Through Admin → Data Upload
Each folder matches the exact required headers for `DataUploadScreen`:

| Folder | Catalog File | Sales Bills (30d) | Daily Totals (30d) | Expenses |
|---|---|---|---|---|
| `restaurant/` | `products.csv` (10 items) | `sales_transactions.csv` (254 bills) | `daily_summary.csv` | `expenses.csv` (10 rows) |
| `cafe/` | `products.csv` (10 items) | `sales_transactions.csv` (296 bills) | `daily_summary.csv` | `expenses.csv` (10 rows) |
| `salon/` | `services.csv` (8 services) | `sales_transactions.csv` (174 bills) | `daily_summary.csv` | `expenses.csv` (9 rows) |

### Summary Totals Generated
- **Restaurant:** 254 bills · Net `₹2,79,570.00`
- **Café:** 296 bills · Net `₹1,55,000.00`
- **Salon:** 174 bills · Net `₹4,39,962.00`

To regenerate fresh CSVs anytime:
```powershell
python sample_data/generate_sample_data.py
```
