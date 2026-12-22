# VyaparIQ Diagnostics & Recommendations Engine

> Source of truth: [20241222000003_phase6_diagnostics_engine.sql](file:///e:/anyone_can/supabase/migrations/20241222000003_phase6_diagnostics_engine.sql) and [diagnostics.py](file:///e:/anyone_can/backend/app/recommendations/diagnostics.py).

## 1. Pipeline Flow

```text
Detect -> Segment -> Gather Evidence -> Pull Owner Notes -> Neutral Hypotheses -> Linked Recommendations -> Next-Period Outcome Evaluation
```

1. **Detect:** `run_diagnostics_rpc(p_business_id, p_period_start, p_period_end, p_prev_start, p_prev_end, p_auto_publish)` compares KPIs from `get_kpi_snapshot_rpc` against thresholds.
2. **Segment:** Separates weekday vs weekend averages (and pulls salon / customer / expense breakdowns).
3. **Evidence & Context:** Stores exact integer-paise facts and matching `daily_notes` in `diagnostics.evidence`.
4. **Hypotheses (Neutral):** Phrased strictly as testable hypotheses with `confidence` (`low | medium | high`). **No guaranteed financial claims or legal/tax advice.**
5. **Owner Reply:** Owners answer `owner_context_question` in `InsightsScreen` via `submit_diagnostic_context_rpc(p_diagnostic_id, p_answer)` (role-guarded to `owner`/`manager`/`admin`).
6. **Outcome Loop:** `evaluate_recommendation_outcomes_rpc` evaluates linked `recommendations.success_metric` next period, writes neutral `outcome`, and transitions status to `evaluated`.

## 2. Active Rules & Thresholds

| Rule (`kpi_key`) | Trigger | Severity | Linked Recommendation |
|---|---|---|---|
| `net_revenue` | `revenue_growth_pct <= -10%` | `high` (`critical` if `<= -20%`) | Test targeted slow-period offer (`weekday_avg_revenue_paise`) |
| `discount_ratio` | `discounts / gross >= 8%` | `high` | Shift to minimum-order bundles (`discount_ratio`) |
| `no_show_rate` | Salon `no_show_rate_pct >= 15%` | `medium` | Test same-day booking reminders (`no_show_rate`) |
| `expense_ratio` | `expenses / net >= 45%` | `medium` | Diagnostic alert + owner question |
| `repeat_rate` | Identified customers `>= 10` & repeat `< 30%` | `medium` | Diagnostic alert + owner question |

## 3. Running Diagnostics

```sql
-- Draft mode (admin reviews before publishing)
SELECT public.run_diagnostics_rpc(
  '<business_uuid>'::UUID,
  '2026-11-01', '2026-11-30',
  '2026-10-01', '2026-10-31',
  false
);

-- Evaluate outcomes after next period closes
SELECT public.evaluate_recommendation_outcomes_rpc(
  '<business_uuid>'::UUID,
  '2026-12-01', '2026-12-31'
);
```
