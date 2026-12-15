# VyaparIQ — Intelligence for Every Business

> **Your business data. Clear insights. Better decisions.**

VyaparIQ is a zero-cost, multi-tenant Business Intelligence as a Service (BIaaS) platform built with **Flutter**, **Supabase (PostgreSQL + Auth + RLS + Storage)**, and **Python** for local Indian businesses (restaurants, salons/spas, gyms, and retail stores).

---

## Architecture & Zero-Cost Stack

- **Mobile / Web App**: Flutter 3 + Dart, Riverpod, GoRouter, GetIt, `fl_chart`, `pdf`, `printing`, `google_fonts`, `file_picker` (100% free & open-source).
- **Backend**: Supabase Free Plan — PostgreSQL with Row-Level Security (RLS), Auth, Private Storage buckets (`business-data`, `reports`, `business-logos`).
- **Analytics & ETL**: Python (`pandas`, `numpy`, `openpyxl`, `fpdf2`, `pydantic`) Edge Functions + local Dart CSV parser/importer & local PDF generator fallback.
- **Localization**: Deterministic English (`en`), Hindi (`hi`), and Gujarati (`gu`) translations in `lib/core/l10n/app_localizations.dart`.
- **AI Policy**: Zero paid AI API dependencies; all financial metrics are deterministic and stored in integer **paise**.

---

## Setup Instructions

1. **Run Database Migrations** in Supabase SQL Editor (in order):
   - `supabase/migrations/20241116000001_initial_schema.sql`
   - `supabase/migrations/20241116000002_storage_and_functions.sql`
   - `supabase/migrations/20241201000003_shopkeeper_daily_notes_and_uploads.sql`
2. **Create an Admin User**:
   - Create a user in Supabase **Authentication → Users** and run:
     ```sql
     SELECT public.promote_to_admin('your-user-uuid');
     ```
3. **Run Flutter App**:
   ```powershell
   flutter pub get
   flutter run -d chrome --dart-define=SUPABASE_URL=https://YOUR_PROJECT.supabase.co --dart-define=SUPABASE_ANON_KEY=YOUR_ANON_KEY
   ```
4. **Sample Test Data**:
   - `sample_data/keshav_kathiyawadi_sales_nov2026.csv`
   - `sample_data/keshav_kathiyawadi_products.csv`

---

## Known Free-Tier & MVP Limitations

- **Supabase Free Plan**: Subject to free-tier database size, bandwidth, and storage quotas.
- **Phone OTP**: Requires configuring an SMS provider (e.g., Twilio) in Supabase Auth; Email + Password works out-of-the-box at ₹0.
- **Push Notifications**: Firebase Cloud Messaging requires adding `google-services.json` / `GoogleService-Info.plist`; in-app notifications work without Firebase.
- **Customer Retention Metrics**: Displayed only when consented customer identifiers are present in imported data.
