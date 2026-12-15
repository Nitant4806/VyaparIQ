# VyaparIQ Backup, Retention & Recovery Strategy (Supabase Free Plan)

## Free-Tier Constraints
- Supabase Free Plan provides 500 MB PostgreSQL storage, 1 GB file storage, and does not include automated Point-in-Time Recovery (PITR).

## Recommended ₹0 Operational Controls
1. **Weekly Logical Database Export**: Run `pg_dump` or Supabase CSV/JSON table exports for `businesses`, `sales_transactions`, `products`, `reports`, `report_versions`, and `audit_logs`, archived encrypted offline.
2. **Original Import Retention (`business-data` bucket)**: Retain raw uploaded CSV/XLSX files and `import_rows` staging logs for replay/audit; prune stale failed staging payloads periodically to stay comfortably below the 1 GB storage quota.
3. **Deterministic Rebuildability**: Because `daily_summaries` is strictly derived from `sales_transactions`, running `SELECT public.recalculate_all_summaries_rpc('<business-uuid>');` rebuilds daily metrics after any correction or restore.
