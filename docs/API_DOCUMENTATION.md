# VyaparIQ Service & RPC Boundary Documentation

| Operation | Execution Layer | Auth Requirement |
|---|---|---|
| Sign In / OTP / Password Reset | Supabase GoTrue Auth | Public / Active User |
| Read Business, Daily Summaries, Analytics Charts | Direct Supabase RLS + `get_period_analytics_rpc` | `is_admin()` OR `user_has_business_access(business_id)` |
| Read Published Reports & Approved Recommendations | Direct Supabase RLS | `status = 'published'` & active business member |
| Add Owner Daily Comment / Update Request | Direct Supabase RLS (`daily_notes`) | Active business member (`user_id = auth.uid()`) |
| Create Business & Shopkeeper Account | Privileged Python API (`create-shopkeeper`) / Auth Admin API | Active Super Admin (`verify_admin_caller`) |
| Upload & Process CSV/XLSX Import (`import_rows`) | Python Pipeline (`backend/app/imports/pipeline.py` & `data-import`) | Active Super Admin only |
| Edit / Delete Historical Transactions | Direct Admin RLS + Mandatory `audit_logs` | Active Super Admin only |
| Recalculate Daily Summaries | PostgreSQL RPC `recalculate_daily_summary_rpc` / `recalculate_all_summaries_rpc` | `public.is_admin()` |
| Review & Publish Report | PostgreSQL RPC `publish_report_rpc` + `ReportWorkflowService` | `public.is_admin()` |
