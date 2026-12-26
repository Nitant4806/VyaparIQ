# VyaparIQ — Current State Audit (Evidence-Based)

**Audit Date:** 2026-12-27  
**Repository:** `e:\anyone_can`  
**Git HEAD:** `4e189fc` (`fix(ci): clear remaining analyze warnings for APK/IPA builds`)  
**Stack:** Flutter / Dart (`>=3.3.0 <4.0.0`), Riverpod (`^2.6.1`), GoRouter (`^14.1.1`), GetIt (`^7.7.0`), Supabase (`supabase_flutter ^2.5.6` / PostgreSQL / Auth / Storage / Edge Functions), Cloudflare Workers (`web/qr-checkin/index.html`)  
**Target Categories:** Restaurants, Cafés, Salons only  
**Target Platforms:** Android & iOS  

> **Audit Scope Note:** This audit is **read-only** with respect to application code, migrations, authentication, and platform configs. Every file path, symbol, and database object cited below was directly inspected in the repository. Items that depend on external consoles or unverified live state are explicitly marked **Unknown — requires further inspection**.

---

## 1. Status Classification Legend

- **Exists and working** — Implemented, wired, and verified by tests/CI or live check.
- **Exists but incomplete** — Foundation exists, but key blueprint flows/UI/backend pieces are missing.
- **Exists but needs improvement** — Functional, with UX, maintainability, localization, or architectural gaps.
- **Exists but potentially broken** — Contains verified runtime/type/deployment defects or unresolvable calls.
- **Missing** — Not present in the repository yet.
- **Unknown — requires further inspection** — Depends on live Supabase/Apple/Google/Play Console state not visible from repo alone.

---

## 2. Executive Summary of Current State

The repository has **already evolved significantly** through commit `4e189fc` (Phases 1–10 completed):
- **Verified green:** `flutter analyze --no-fatal-infos` (0 errors, 0 warnings), 37 passing Flutter unit/widget tests, 31 passing Python backend/migration tests.
- **Verified live on Supabase (`vthsreyxteqmkzdnfbnj`):** Phase 2 schema/RLS migration (`20241222000001`, including re-enabled RLS on `public.users`), least-privilege `service_role` grants (`20241222000004`), `CUSTOMER_PHONE_PEPPER` secret, Deno `qr-checkin` Edge Function, and Cloudflare Workers check-in page (`https://vyapariq-qr.hedambanitant.workers.dev/`).
- **Primary remaining gaps vs Master Specification:**
  1. **Production Mobile Release Readiness (P0):** Android & iOS still use placeholder `com.example.vyapariq`, debug release signing on Android, missing `INTERNET`/`POST_NOTIFICATIONS` permissions in main Android manifest, missing `NSCameraUsageDescription`/`UIBackgroundModes` in iOS `Info.plist`, lowercase `Vyapariq` display name, and missing Firebase config files (`google-services.json`, `GoogleService-Info.plist`).
  2. **Legacy Edge Functions Runtime Mismatch (P0/P1):** 5 files in `supabase/functions/` (`analytics-calculation`, `create-shopkeeper`, `daily-summary`, `data-import`, `pdf-generation`) are still Python `main.py` scripts (not deployable on Deno-based Supabase Edge Functions).
  3. **Live SQL Verification (P0):** Phase 5 (`20241222000002`) and Phase 6 (`20241222000003`) migrations exist in the repo but are not confirmed applied on live Supabase.
  4. **Dedicated Operations Modules (P1/P2):** Database tables exist for `services`, `ingredients`, `recipes`, `inventory_items`, `stock_movements`, `employees`, `shifts`, `appointments`, `campaigns`, `campaign_results` — **but dedicated owner/admin CRUD & calendar UIs do not exist yet** (only read-only snapshot cards exist in `AnalyticsScreen`).
  5. **Customer QR Hardening (P1):** `qr-checkin` works for Guest + HMAC-hashed phone + 60-min dedup + 1–5 feedback, **but lacks SMS OTP verification, IP/token rate limiting, QR revocation UI, branch-level QR tokens in lookup, and separate marketing consent**.
  6. **Owner CRM & Navigation (P1):** Dedicated `Customers` tab/screen, customer segmentation (at-risk / inactive / VIP), forecasting, data-health admin page, and consultation management are not built yet.

---

## 3. Feature-by-Feature Current State Audit

### 3.1 Core Infrastructure, Auth & Security

| Feature | Status | File / Object | Current State | Target State | Issue / Gap | Recommended Solution | Priority | Dependencies |
|---|---|---|---|---|---|---|---|---|
| **App Entry & Theme/L10n** | Exists and working | `lib/main.dart`, `lib/presentation/providers/app_providers.dart` | Edge-to-edge UI, Riverpod `ProviderScope`, `PersistedThemeModeNotifier`, `PersistedLocaleNotifier`, `connectivityProvider` (`connectivity_plus`), graceful Firebase skip (`main.dart:30-34`). | Same + full `en`/`hi`/`gu` coverage across all screens. | Many secondary strings remain hardcoded English. | Move remaining UI strings to `AppLocalizations` incrementally. | P2 | None |
| **Routing & Auth Guards** | Exists and working | `lib/presentation/routes/app_router.dart` | Single canonical `authVersionProvider` (duplicate removed), role-based redirects (`/admin/*`, `/shopkeeper/*`), `/shopkeeper/targets` mapped in `_getSelectedIndex`. | Add `/shopkeeper/customers`, `/admin/data-health`, `/shopkeeper/appointments`. | `analyst` and `manager` roles fall back to `shopkeeper` route guard (`app_router.dart:75`). | Add explicit role-aware route checks when analyst/staff logins launch. | P1 | Auth role model |
| **Authentication (Email + Phone OTP)** | Exists but needs improvement | `lib/data/repositories/auth_repository.dart` | Email/password sign-in works; `verifyOTP` typed cleanly (no `as dynamic`). | Production OTP + session expiry UX + clean return types. | `signInWithOtp` throws `AuthException(code: 'OTP_SENT')` for normal control flow (`L79`); SMS provider config is **Unknown**. | Return `Result<OtpSentResult>` instead of throwing; verify SMS OTP provider in Supabase Auth. | P1 | Supabase Auth config |
| **Supabase Client & Config** | Exists but needs improvement | `lib/core/network/supabase_client.dart`, `lib/core/constants/app_constants.dart`, `.vscode/launch.json` | Uses `--dart-define` (`SUPABASE_URL`, `SUPABASE_ANON_KEY`); no service-role key in Flutter. | Fail fast on missing/placeholder env values; use `publishableKey` param. | `defaultValue` uses placeholder URL/JWT (`app_constants.dart:9-16`); `anonKey` param is deprecated in `supabase_flutter`. | Assert valid env values in release builds; migrate to `publishableKey`. | P2 | Build pipeline |
| **RLS & `promote_to_admin`** | Exists and working | `supabase/migrations/20241222000001_phase2_core_schema_and_rls.sql`, `20241116000002_storage_and_functions.sql` | `promote_to_admin` locked down (`SET search_path = public`, `REVOKE ALL FROM PUBLIC, anon, authenticated`). All 18 legacy recursive/status-blind admin policies replaced with `public.is_admin()`. `public.users` RLS re-enabled & verified live via `rls_isolation_test.sql`. | Also audit `supabase/migrations/20241116000002_storage_and_functions.sql` demo insert & tighten remaining `GRANT ALL` grants for legacy tables. | `20241116000002` line 203 originally ran `GRANT ALL ... TO authenticated`; only `public.customers` was confirmed privilege-denied. | Audit live `information_schema.table_privileges` and revoke unused write grants from `authenticated`. | P1 | Staging SQL check |
| **Storage Buckets & Policies** | Exists but needs improvement | `supabase/migrations/20241116000002_storage_and_functions.sql` | Private buckets: `business-data` (10MB), `reports` (50MB), `business-logos` (5MB). Admin policies updated to `is_admin()`. | Add upload validation & signed URL expiry standards; verify live bucket settings. | Live Storage policies & bucket limits not re-verified in `rls_isolation_test.sql`. | Add Storage policy tests and confirm `public = false` on live project. | P1 | Live Supabase |
| **Dependency Injection** | Exists and working | `lib/di/injection.dart` | GetIt registers `SharedPreferences`, `SupabaseClient`, `FlutterSecureStorage`, 5 repos, 4 services. | Same. | `FlutterSecureStorage` registered but Supabase session persistence relies on `supabase_flutter` default storage. | Audit session token storage backend on Android/iOS (`flutter_secure_storage` vs default). | P2 | None |
| **Push & Local Notifications** | Exists but potentially broken | `lib/data/services/notification_service.dart` | Interfaces for FCM + `flutter_local_notifications` + Supabase `notifications` table. | Working FCM push on Android/iOS + notification preferences screen. | **Unsafe `as dynamic` casts** on lines `116, 119` (`order`/`limit` on PostgREST filter builder); **no `google-services.json` or `GoogleService-Info.plist`** in repo. | Fix PostgREST query builder chaining without `as dynamic`; add Firebase configs when ready; add `notification_preferences`. | P1 | Firebase project |

### 3.2 Business Owner / Shopkeeper App

| Feature | Status | File / Object | Current State | Target State | Issue / Gap | Recommended Solution | Priority | Dependencies |
|---|---|---|---|---|---|---|---|---|
| **Home Dashboard** | Exists and working | `lib/presentation/shopkeeper/screens/home_dashboard.dart` (2,005 lines) | Today/MTD hero toggle, KPIs, trends, payment mix, daily notes, `+ Upload` (offline queue), `Add Day Comment`, `Request Data Update`, offline/missing-yesterday/anomaly banners. | Add branch selector, explicit "Estimated" vs "Verified" financial badges, expense/profit preview when complete, next-action card. | Monolithic 2,005-line file; unused `_buildResponsiveKpiGrid` (`L786`, lint-ignored); missing branch selector; partial l10n. | Split into focused section widgets; add branch switcher and completeness pill. | P2 | `branches` provider |
| **Analytics Screen** | Exists and working | `lib/presentation/shopkeeper/screens/analytics_screen.dart` | Date range, period granularity, real period comparisons (Orders & AOV wired), revenue trend, products, conditional profitability, Industry Module Snapshot card (Menu Matrix / Low Stock / Salon Utilization). | Add channel profitability breakdown, Top/Bottom 5 visual chart, item-level margin bars, expense ratio trend. | Depends on Phase 5 RPCs being applied live for Industry Snapshot. | Confirm Phase 5 migration live; add channel & expense charts. | P1 | Phase 5 SQL live |
| **Daily Analytics** | Exists but needs improvement | `lib/presentation/shopkeeper/screens/daily_analytics_screen.dart` | Date picker, any-two-date compare dialog, reconciliation card, top items, hourly rush chart, bill list. | Highlight reconciliation discrepancies (`Gross - Disc - Ref != Net` or summary vs sum of bills) and tax breakdown. | No explicit mismatch warning badge; hardcoded English labels. | Add reconciliation delta check + `AppLocalizations` keys. | P2 | None |
| **Target Tracker** | Exists and working | `lib/presentation/shopkeeper/screens/target_tracker_screen.dart` | Cloud-synced `public.targets` (cache fallback), Daily/Monthly toggle, progress gauge, achieved/missed history & detail sheet. | Add margin, retention, and appointment targets; target attainment trend + suggested action. | Currently supports 5 metrics (`net_sales`, `gross_revenue`, `orders`, `aov`, `customers`). | Extend `targets.metric_type` CHECK + UI chips after Salon/Recipe modules ship. | P2 | Phase 4/5 ops modules |
| **Customers & CRM Tab** | Missing | *(none — only `ProfileScreen` 30d QR card)* | `AnalyticsRepository.getCustomerAnalytics` calls `get_customer_analytics_rpc`. | Dedicated Customers tab: segments (New, Returning, Frequent, High-Spend, Inactive, At-Risk), customer detail timeline, feedback history, consent status. | No dedicated screen, route, or segmentation RPC. | Build `/shopkeeper/customers` backed by Phase 5 + new segmentation RPC. | P1 | Phase 5 SQL + QR OTP |
| **Insights & Recommendations** | Exists but incomplete | `lib/presentation/shopkeeper/screens/insights_screen.dart`, `recommendations_screen.dart` | Shows insights, published `diagnostics` with hypotheses + interactive **Add Context** reply (`submit_diagnostic_context_rpc`), and recommendations list with status filter. | Full lifecycle (`pending/accepted/rejected/in_progress/completed/measured/archived`), owner rejection reason, due dates, analyst replies. | Owners cannot accept/reject or log action notes directly; `RecommendationsScreen` is read-only. | Add guarded `update_recommendation_action_rpc` + owner status controls. | P1 | Phase 6 SQL live |
| **Reports & PDF Viewing** | Exists and working | `lib/presentation/shopkeeper/screens/reports_screen.dart`, `report_detail_screen.dart`, `lib/data/services/report_pdf_builder.dart` | Lists published reports, views/prints PDFs; `ReportPdfBuilder` renders branded A4 PDFs with **6 bundled Noto Sans TTF fonts** (`₹`, English, Hindi, Gujarati — zero glyph warnings). | Wire `ReportPdfBuilder` into `ReportEditorScreen` / `ReportsScreen` download flows as primary renderer, add charts & full 14-section monthly template. | `PdfService.generateReportPdf` still points to Python `pdf-generation` Edge Function stub (`lib/data/services/pdf_service.dart:40`). | Route PDF generation through `ReportPdfBuilder` + Storage upload. | P1 | None |
| **Profile & Business Journey** | Exists and working | `lib/presentation/shopkeeper/screens/profile_screen.dart`, `business_journey_screen.dart` | Owner edit, Business Profile edit (name/address/hours), QR Check-In card (live Cloudflare URL), monthly summary, subscription card, persisted language/theme, DPDP JSON export, journey milestones. | Add data-deletion request flow, notification preferences, QR poster download/print, revoke/rotate QR token button. | Live QR URL hardcoded in `profile_screen.dart:326`. | Move QR base URL to config constant; add QR print/revoke UI. | P2 | None |
| **Offline Sync Queue** | Exists and working | `lib/data/services/offline_sync_service.dart` | Queues manual daily summaries in `SharedPreferences` (deduped per business+date, tenant-isolated), flushes via `shopkeeper_upsert_daily_summary_rpc`. | Extend queue to `daily_notes` and appointment updates; add conflict warning UI. | Currently covers manual daily-summary CSV uploads only. | Generalize queue action envelope when needed. | P2 | None |

### 3.3 Admin / Analyst App

| Feature | Status | File / Object | Current State | Target State | Issue / Gap | Recommended Solution | Priority | Dependencies |
|---|---|---|---|---|---|---|---|---|
| **Admin Dashboard** | Exists and working | `lib/presentation/admin/screens/admin_dashboard.dart`, `lib/presentation/providers/admin_providers.dart` | Active/total clients, MRR, Churn %, 7d Compliance %, exact failed imports, category mix, quick actions, 2-step search. | Add pending recommendations count, businesses with missing data list, upcoming consultations, support queue. | `admin_providers.dart` fetches full `subscriptions` & 7d `daily_summaries` client-side. | Move SaaS portfolio aggregates to a single `get_admin_overview_rpc` once >25 clients. | P2 | Scale >25 clients |
| **Business Management** | Exists but needs improvement | `lib/presentation/admin/screens/business_management.dart`, `create_business_screen.dart`, `admin_business_dashboard_screen.dart` | Create/edit/filter (`all/active/inactive/suspended`), preview owner dashboard, consent-based WhatsApp/Email reminder copy, strictly `Restaurant`/`Café`/`Salon` on create. | Add `trial`/`paid`/`closed` filter, branch CRUD UI, onboarding checklist, consultation notes link. | `create_business_screen.dart` collects `gstin` — verify it passes `p_gstin` to updated `admin_create_business_for_owner` RPC. | Wire `p_gstin` & add branch management screen. | P1 | Phase 2 SQL |
| **Data Import Pipeline** | Exists but incomplete | `lib/presentation/admin/screens/data_upload_screen.dart` (2,296 lines), `lib/data/services/import_service.dart`, `import_history_screen.dart` | 4-step wizard, flexible auto-mapping, quick daily entry, inline row fix, `services`/`custom` crash guarded, accurate `partial`/`failed` status, `cafe` rules. | Full 11-step staged pipeline using `import_rows`, `file_sha256`, `row_fingerprint`, mapping templates, `services`/`recipes`/`appointments`/`wastage` writers, import rollback. | **Monolithic 2,296-line screen**; writes directly from client (bypasses `import_rows` staging); `ImportService` calls non-deployable Python `data-import` Edge Function; `products`/`expenses` lack dedup on re-upload. | Refactor wizard into controllers/widgets; add SQL RPCs for staged commit, dedup, and rollback. | P1 | Phase 2 `import_rows` |
| **Data Editor** | Exists and working | `lib/presentation/admin/screens/data_editor_screen.dart` (798 lines) | Paginated (`_pageSize = 50`), date filter, search, add/edit/delete transactions with **mandatory audit reason** written to `audit_logs`. | Also log `old_values`/`new_values` diff consistently, support editing `expenses`/`products`/`services`/`appointments`, recalc affected KPIs atomically. | Direct `audit_logs.insert` omits `source` metadata and `ip_address`; no expense/service editor. | Route edits through a single audited RPC (`admin_correct_transaction_rpc`). | P1 | None |
| **Report Management** | Exists but incomplete | `lib/presentation/admin/screens/admin_reports_screen.dart`, `report_editor_screen.dart` (1,502 lines) | Draft generation with `Restaurant`/`Café`/`Salon` templates, versioning, publish RPC, notification trigger. | Auto-generate draft monthly reports from `get_kpi_snapshot_rpc` + `diagnostics`, render PDF via `ReportPdfBuilder`, support recurring month-end schedule. | `report_repository.dart:143-160` still swallows `PostgrestException` on `publish_report_rpc` fallback (unaudited update). | Remove unaudited fallback; wire `ReportPdfBuilder` into `ReportEditorScreen`. | P1 | Phase 5/6 SQL live |
| **Business Data Health Page** | Missing | *(none)* | Only 7d compliance % exists on Admin Overview. | Per-business Data Health view: missing days, duplicates, unmapped items, missing costs, reconciliation diffs, completeness score. | Not built yet. | Build `/admin/businesses/:id/data-health` backed by a SQL RPC. | P1 | Phase 5 SQL |
| **Consultation & Support Mgmt** | Missing | *(none)* | None (only `daily_notes` update requests). | Track consultation date, analyst, notes, agreed actions, follow-up date, support tickets. | No DB tables or UI. | Add `consultations` + `support_requests` tables and admin tab (Phase 6/7). | P2 | Pilot traction |
| **Audit Logs** | Exists and working | `lib/presentation/admin/screens/audit_logs_screen.dart` | Action + date window (`All/Today/7d/30d`) filters, search, CSV clipboard export (also audited). | Display `ip_address` / `user_agent` / `source` badges in log tiles; server-side pagination/export. | Currently loads latest 200 rows; Phase 2 metadata columns not rendered in UI tile. | Render `source`/`ip_address` in `_AuditLogTile` and add pagination. | P2 | None |

### 3.4 Backend, Edge Functions & Industry Modules

| Feature | Status | File / Object | Current State | Target State | Issue / Gap | Recommended Solution | Priority | Dependencies |
|---|---|---|---|---|---|---|---|---|
| **QR Check-In Edge Function + Web** | Exists and working (needs hardening) | `supabase/functions/qr-checkin/index.ts`, `web/qr-checkin/index.html` | **Live & verified** against `aura` (`salon`). Opaque `qr_token`, DPDP consent checkbox, HMAC-SHA256 phone hash (`CUSTOMER_PHONE_PEPPER`), 60-min dedup, guest mode, 1–5 feedback, `service_role` least-privilege grants. | Add SMS OTP verification (`otp_token`), IP/token rate limiting, branch QR lookup (`branches.qr_token`), separate feedback vs marketing consent, QR revoke/rotate. | No rate limiting yet; phone identification lacks live SMS OTP verification; `ALLOWED_ORIGIN` live value is **Unknown**. | Add Upstash/Postgres rate-limit table + optional Supabase Phone OTP when SMS provider chosen. | P1 | SMS OTP provider |
| **Legacy Python Edge Functions (5)** | Exists but potentially broken | `supabase/functions/{analytics-calculation,create-shopkeeper,daily-summary,data-import,pdf-generation}/main.py` | Python scripts referencing `SUPABASE_SERVICE_ROLE_KEY`. | Remove/archive in favor of PostgreSQL RPCs + Deno Edge Functions + Dart `ReportPdfBuilder`. | **Cannot deploy on Supabase Cloud** (Deno/TypeScript runtime only). Flutter `ImportService` & `PdfService` still call `data-import` / `pdf-generation`. | Migrate `create-shopkeeper` to Deno; replace `data-import`/`daily-summary`/`analytics-calculation` with SQL RPCs; archive Python stubs. | P0/P1 | Decision on runtime |
| **Phase 5 & 6 SQL Migrations** | Unknown — requires further inspection | `supabase/migrations/20241222000002_phase5_kpi_analytics_rpcs.sql`, `20241222000003_phase6_diagnostics_engine.sql` | Committed & statically tested in `pytest` (31/31 passed). | Applied & verified live on `vthsreyxteqmkzdnfbnj`. | **Not confirmed executed on live Supabase yet**; `service_role` grants for `diagnostics`/`recommendations` should be checked too. | Apply Phase 5 then Phase 6 in SQL Editor and run smoke SQL queries. | P0 | Supabase SQL Editor |
| **Python Analytics Mirror Library** | Exists and working | `backend/app/` (`analytics/`, `imports/`, `recommendations/`, `reports/`, `security/`) | Clean deterministic reference modules + 31 passing pytest tests (`industry_modules.py`, `diagnostics.py`, etc.). | Keep as unit-test oracle & spec verification suite (no separate hosting needed). | Contains no live server connection (intentionally zero extra infra). | Keep tests in sync with SQL RPCs; do not deploy extra FastAPI/Redis infra. | P3 | None |
| **Restaurant & Café Operations UI** | Missing (DB ready) | DB tables exist in Phase 2 (`ingredients`, `recipes`, `inventory_items`, `stock_movements`); read-only card in `AnalyticsScreen`. | Menu Matrix formula + SQL RPC exist. | CRUD UI for recipes, unit conversions, supplier purchases, opening/closing stock, wastage, cup-size/add-on costing, expiry alerts, table sessions. | Zero write UIs or suppliers/wastage tables beyond `stock_movements`. | Build lightweight Recipe + Stock + Wastage flows in Phase 4 (Restaurant/Café). | P1/P2 | Phase 5 SQL live |
| **Salon Operations UI** | Missing (DB ready) | DB tables exist in Phase 2 (`services`, `employees`, `shifts`, `appointments`); read-only card in `AnalyticsScreen`. | Utilization & stylist formula + SQL RPC exist. | Appointment calendar (day/week), overlap check, stylist scheduling, no-show/cancellation reason, commission calculator, rebooking reminders, packages/memberships. | Zero calendar/booking UIs; no overlap-prevention constraint yet. | Add `EXCLUDE`/trigger overlap guard + Salon Calendar module in Phase 5. | P1/P2 | Phase 5 SQL live |
| **Forecasting Engine** | Missing | *(none)* | Historical trends & comparisons only. | Moving averages, comparable baselines, day-of-week patterns with data-sufficiency warnings. | Not implemented. | Add deterministic SQL/Dart baseline forecasting in Phase 6 after pilot data accumulates. | P3 | 60–90 days clean data |

### 3.5 Android, iOS, CI/CD & Testing

| Feature | Status | File / Object | Current State | Target State | Issue / Gap | Recommended Solution | Priority | Dependencies |
|---|---|---|---|---|---|---|---|---|
| **Android Build Config** | Exists but incomplete | `android/app/build.gradle.kts`, `android/app/src/main/AndroidManifest.xml` | `compileSdk = flutter.compileSdkVersion`, Java 17, core library desugaring enabled. | Unique `applicationId`, release keystore signing, explicit `INTERNET` + `POST_NOTIFICATIONS` permissions, deep-link intent filter, AAB build for Play Store. | Placeholder `com.example.vyapariq` (`L8,20`); **debug signing on release build** (`L37`); missing `INTERNET` & `POST_NOTIFICATIONS` permissions in main manifest. | Set production app ID, configure GitHub Secrets keystore signing, update `AndroidManifest.xml`. | P0 (Store release) | Play Console / keystore |
| **iOS Build Config** | Exists but incomplete | `ios/Runner/Info.plist`, `ios/Runner.xcodeproj/project.pbxproj` | `IPHONEOS_DEPLOYMENT_TARGET = 15.0`, SceneDelegate present, Podfile Firebase fix in CI. | Unique bundle ID, `VyaparIQ` display name, camera/photo/notification plist keys, signed TestFlight archive. | Placeholder `com.example.vyapariq`; `CFBundleDisplayName` is `Vyapariq`; missing `NSCameraUsageDescription` & `UIBackgroundModes`; **unsigned `.ipa` only**. | Update `Info.plist` & bundle ID; add Match/fastlane signing when Apple Developer account ready. | P0 (App Store) | Apple Dev account |
| **Firebase Config Files** | Missing | `android/app/google-services.json`, `ios/Runner/GoogleService-Info.plist` | Both verified absent (`False`, `False`). App skips Firebase init silently. | Present (or injected via CI secrets) for real FCM push notifications. | Push notifications cannot work until configured. | Create Firebase project + inject configs via CI/local securely. | P2 | Firebase Console |
| **GitHub Actions CI** | Exists and working | `.github/workflows/build_apk.yml`, `.github/workflows/build_ios.yml` | Runs `flutter pub get`, `flutter analyze --no-fatal-infos`, `flutter test test/unit test/widget test/widget_test.dart`, builds APK & unsigned IPA with `--dart-define`. | Add Python `pytest` job + Play/TestFlight signing lane. | Does not run `backend/tests` in CI; iOS workflow builds unsigned `.ipa`. | Add `pytest` step; keep iOS honest as unsigned until signing configured. | P2 | None |
| **Integration Tests** | Exists but potentially broken | `test/integration/integration_test.dart` | Tests full Admin flow against live Supabase. | Runnable against staging Supabase in CI. | Fails on bare `flutter test` because `integration_test` is missing from `pubspec.yaml` `dev_dependencies`. | Add `integration_test: { sdk: flutter }` or move to root `integration_test/` folder. | P2 | None |

---

## 4. Gap Matrix vs Master Project Prompt

| Master Prompt Area | Status Summary | Biggest Missing Pieces |
|---|---|---|
| **Only 3 Industries (Restaurant, Café, Salon)** | ~90% Done | DB CHECK still allows legacy `spa`/`gym`/`retail`/`other` (safe for historical data); legacy sample CSV `gandhinagar_spa_*.csv` still present. |
| **Owner Home & Analytics** | ~80% Done | Branch selector, explicit `Estimated` vs `Verified` financial labels, channel profitability chart, Top/Bottom 5 visual chart, full `en/hi/gu`. |
| **Common Financial & Expense Analytics** | ~65% Done | Expense CRUD + custom categories, fixed vs variable flag, cash-flow distinction, reconciliation mismatch badge. |
| **Customer Intelligence & CRM** | ~35% Done | Dedicated `Customers` tab, segmentation (frequent/high-spend/inactive/at-risk), customer timeline, cohorts. |
| **QR Check-In System** | ~75% Done | SMS OTP verification, rate limiting/abuse detection, branch QR lookup, separate marketing consent, QR revoke/print UI. |
| **Restaurant & Café Operations** | ~25% Done | Recipe costing CRUD, suppliers/purchases, opening/closing stock, wastage log, cup-size/add-on UI, expiry alerts, stockout detection. |
| **Salon Operations** | ~25% Done | Appointment calendar UI, overlap guard, stylist scheduling, commission UI, rebooking reminders, packages/memberships. |
| **Diagnostic Intelligence Engine** | ~65% Done | Phase 6 SQL not confirmed live; missing owner accept/reject/reason workflow, inventory/stockout/prep-time/cancellation rules. |
| **Campaigns & Forecasting** | ~15% Done | Schema + Python helper exist; no Campaign UI, no baseline forecasting engine. |
| **Admin Operations & Data Health** | ~65% Done | Data Health page, staged 11-step import RPCs, audited Data Editor RPC, Consultation & Support modules. |
| **Security & Multi-Tenant RLS** | ~85% Done | Audit remaining legacy `GRANT ALL` privileges, add Storage policy tests, replace `notification_service` `as dynamic` casts, remove unaudited `publishReport` fallback. |
| **Android & iOS Release Readiness** | ~45% Done | Real app/bundle IDs, Android release keystore, manifest permissions, iOS plist keys, Firebase configs, signed iOS archive. |
| **Required Docs (16 files in Part 28)** | ~35% Done | 11 docs exist (different filenames); new `VYAPARIQ_*.md` suite starts with this file. |

---

## 5. Proposed Architecture & Phased Plan (Approval Required Before Code Changes)

### 5.1 Architecture Principle
Keep **Flutter + Riverpod + GoRouter + Supabase (Auth, PostgreSQL, Storage, RLS, Deno Edge Functions) + Cloudflare Workers (public QR page)** — **no FastAPI, Redis, or extra databases**. Replace the 5 legacy Python Edge Function stubs progressively with PostgreSQL RPCs (analytics/imports/diagnostics), Deno Edge Functions (`create-shopkeeper`, `qr-checkin`), and client/admin Dart `ReportPdfBuilder`.

### 5.2 Proposed Incremental Phases (Small, Reviewable PRs)

1. **Immediate Verification & Hygiene (P0 — Non-destructive):**
   - Confirm Phase 5 (`20241222000002`) & Phase 6 (`20241222000003`) SQL migrations are applied live on `vthsreyxteqmkzdnfbnj`.
   - Fix `notification_service.dart` `as dynamic` casts & `report_repository.dart` unaudited publish fallback.
   - Audit live `table_privileges` & `storage.objects` policies.
   - Add `pytest` job to GitHub Actions & fix `integration_test` dev dependency.
2. **Phase A — Android & iOS Production Readiness (P0 before store launch):**
   - Replace `com.example.vyapariq` with final production ID (needs your confirmation).
   - Add `INTERNET` / `POST_NOTIFICATIONS` permissions (Android), fix `VyaparIQ` display name + plist descriptions (iOS), wire release signing via GitHub Secrets.
3. **Phase B — QR Hardening & Dedicated Customers Tab (P1):**
   - Add rate limiting + `branches.qr_token` lookup + separate marketing consent in `qr-checkin`.
   - Optional SMS OTP integration (needs provider confirmation).
   - Build `/shopkeeper/customers` screen with transparent segments + customer detail view.
4. **Phase C — Admin Data Health, Staged Imports & Audited Corrections (P1):**
   - Wire `DataUploadScreen` to `import_rows` staging + SHA-256 dedup RPCs (decompose 2,296-line monolith).
   - Add `/admin/businesses/:id/data-health` and `admin_correct_transaction_rpc`.
   - Wire `ReportPdfBuilder` natively into `ReportEditorScreen` / `ReportsScreen`.
5. **Phase D — Restaurant & Café Operations Module (P1/P2):**
   - Recipe costing editor, suppliers/purchases, opening/closing stock, wastage logging, cup-size/add-on analytics, stockout & expiry alerts.
6. **Phase E — Salon Operations Module (P1/P2):**
   - Appointment calendar (day/week) with overlap prevention trigger, service duration/stylist assignment, commission calculator, rebooking reminders, packages/memberships.
7. **Phase F — Full Diagnostics Lifecycle, Campaigns & Forecasting (P2/P3):**
   - Owner accept/reject/reason workflow, campaign CRUD/attribution UI, simple moving-average & day-of-week forecasts (gated by data sufficiency).
8. **Phase G — Documentation Suite Alignment (Part 28):**
   - Produce remaining `docs/VYAPARIQ_*.md` documents synchronized with each implemented phase.

---

## 6. Decisions Requested Before Making Further Changes

Please confirm these items before we proceed to **Phase A / B / C**:

1. **Production App / Bundle ID:** Confirm final Android `applicationId` & iOS `PRODUCT_BUNDLE_IDENTIFIER` (e.g., `com.vyapariq.app`).
2. **Legacy `gym`/`spa`/`retail` Rows:** Are there any real customer rows using legacy categories on `vthsreyxteqmkzdnfbnj`? Should we keep them read-only archived forever or migrate `spa` → `salon`?
3. **Phase 5 & 6 Live DB Status:** Have `20241222000002_phase5_kpi_analytics_rpcs.sql` and `20241222000003_phase6_diagnostics_engine.sql` been executed in the Supabase SQL Editor yet?
4. **QR Customer SMS OTP:** Which SMS/WhatsApp OTP provider (e.g., MSG91, Twilio, or keep optional phone + hash without OTP for pilot) should we configure for `qr-checkin`?
5. **First Priority Module After P0:** Do you want to build **Customers CRM + QR Hardening** (shared across all 3 industries), **Restaurant & Café Ops** (recipes/inventory/wastage), or **Salon Ops** (appointment calendar) first?
6. **Firebase Push Notifications:** Do you have a Firebase project ready for `google-services.json` / `GoogleService-Info.plist`, or should push notifications stay deferred until after pilot?
