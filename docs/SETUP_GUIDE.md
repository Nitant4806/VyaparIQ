# VyaparIQ Setup & Deployment Guide (₹0 Tier)

## 1. Environment Variables
Never commit `SUPABASE_SERVICE_ROLE_KEY` into Flutter assets or `lib/`.
- **Flutter client**: Pass public anon key via `--dart-define`:
  ```powershell
  flutter run -d chrome --dart-define=SUPABASE_URL=https://<project>.supabase.co --dart-define=SUPABASE_ANON_KEY=<publishable-key>
  ```
- **Server-side Python (`backend/` / Edge workers)**: Set `SUPABASE_URL` and `SUPABASE_SERVICE_ROLE_KEY` strictly in server environment variables.

## 2. Database Migration Order
Run in order in Supabase SQL Editor or via `supabase db push`:
1. `supabase/migrations/20241116000001_initial_schema.sql`
2. `supabase/migrations/20241116000002_storage_and_functions.sql`
3. `supabase/migrations/20241116000003_auth_user_sync.sql`
4. `supabase/migrations/20241201000003_shopkeeper_daily_notes_and_uploads.sql`
5. `supabase/migrations/20241202000001_security_hardening_and_staging.sql`

Promote your initial Founder Admin strictly inside SQL Editor:
```sql
SELECT public.promote_to_admin('<founder-auth-user-uuid>');
```

## 3. Running Automated Tests
- **Backend Python tests**: `python -m pytest backend/tests -v`
- **Flutter unit & widget tests**:
  ```powershell
  flutter test --no-pub --suppress-analytics test/unit/
  flutter test --no-pub --suppress-analytics test/widget_test.dart test/widget/
  ```
