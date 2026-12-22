# VyaparIQ QR Check-In & Customer Privacy Guide (DPDP Act 2023)

> Source of truth: [index.ts](file:///e:/anyone_can/supabase/functions/qr-checkin/index.ts) and [index.html](file:///e:/anyone_can/web/qr-checkin/index.html).

## 1. Architecture & Data Flow

1. Each business has an opaque random `businesses.qr_token` (backfilled in Phase 2).
2. Customers scan the QR code opening `web/qr-checkin/index.html?token=<qr_token>`.
3. The Deno Edge Function `qr-checkin` resolves `business_id` **exclusively** from `qr_token` (never trusts client-supplied `business_id`).
4. Customer chooses:
   - **Identify by Mobile** (requires explicit `consent: true` checkbox; phone normalized to `+91XXXXXXXXXX`, hashed with `HMAC-SHA256` using server secret `CUSTOMER_PHONE_PEPPER`; **raw phone is never stored**).
   - **Continue as Guest** (`customer_id = NULL`, `is_anonymous = true`; **excluded from retention/repeat rate**).
5. Explicit `confirm: true` tap records a `customer_visits` row.
6. **60-minute duplicate guard:** repeat scans by the same identified phone at the same business within 60 minutes return `{ deduplicated: true }` without inflating visit counts.
7. Optional 1–5 star rating + short comment (`<= 280` chars) saved in `feedback` linked to `visit_id`.

## 2. Tenant Isolation & Privacy Guarantees

- `public.customers` has **no `SELECT` grant and no tenant RLS policy** for `authenticated` — business owners can never view or correlate another business's customers.
- `public.business_customers`, `public.customer_visits`, and `public.feedback` are strictly isolated by `user_has_business_access(business_id)`.
- Owners can export their own business profile, daily summaries, and notes anytime via **Profile → Export My Data** (JSON clipboard export).

## 3. Deployment & Secrets

- Hosted check-in page: `https://vyapariq-qr.hedambanitant.workers.dev/`
- Deployed Edge Function URL: `https://vthsreyxteqmkzdnfbnj.supabase.co/functions/v1/qr-checkin`
- Required Edge Function secret: `CUSTOMER_PHONE_PEPPER` (32-byte random hex stored in **Edge Functions → Secrets** and backed up in a password manager).
- Optional Edge Function secret: `ALLOWED_ORIGIN` (set to `https://vyapariq-qr.hedambanitant.workers.dev`).
- Deploy command (no Docker required):
  ```powershell
  supabase functions deploy qr-checkin --no-verify-jwt --use-api
  ```
- Note on pepper rotation: rotating `CUSTOMER_PHONE_PEPPER` changes future hashes, so previously recorded returning customers would appear as new. Never rotate casually without a migration plan.
