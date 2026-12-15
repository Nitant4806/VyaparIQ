# VyaparIQ Row-Level Security (RLS) & Multi-Tenant Isolation

## Hardened Security Controls (`20241202000001_security_hardening_and_staging.sql`)
1. **`promote_to_admin` Locked Down**: `REVOKE ALL ON FUNCTION public.promote_to_admin(UUID) FROM PUBLIC, anon, authenticated;` ensures only postgres / service-role SQL Console can promote an admin.
2. **Active Account & Active Business Enforcement**:
   - `public.is_admin()` checks `role = 'admin' AND account_status = 'active'`.
   - `public.user_has_business_access(business_id)` requires active membership, `users.account_status = 'active'`, AND `businesses.status = 'active'`.
3. **Trigger Guards**:
   - `trg_guard_user_sensitive_columns` prevents non-admins from updating `role` or `account_status`.
   - `trg_guard_business_sensitive_columns` blocks owners from altering `owner_id`, `status`, `category`, `currency`, or `timezone`.
4. **Strict Read-Only Financial Boundaries**:
   - Owners **cannot** insert, update, or delete `sales_transactions`, `sales_items`, `data_imports`, `import_rows`, `daily_summaries`, `reports`, `report_versions`, `insights`, `recommendations`, or `subscriptions`.
   - Owners only read `reports` where `status = 'published'` and `recommendations` where `status IN ('approved', 'in_progress', 'completed', 'evaluated')`.
5. **View Hardening**: `v_business_with_subscription`, `v_daily_sales`, and `v_published_reports` enforce `security_invoker = true`.
6. **Private Storage Buckets**: `business-data`, `reports`, and `business-logos` are private (`public = false`) and isolated by folder prefix `business_id/...`.
