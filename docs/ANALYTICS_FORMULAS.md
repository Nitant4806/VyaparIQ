# VyaparIQ Analytics Formulas & Conventions

Implemented deterministically in SQL (`get_period_analytics_rpc`, `recalculate_daily_summary_rpc`) and Python (`backend/app/analytics/engine.py`). LLMs are never used for financial calculations.

- **Gross Sales (`total_sales_paise`)** = $\sum \text{gross\_amount\_paise}$ across valid imported transactions.
- **Discounts (`total_discounts_paise`)** = $\sum \text{discount\_paise}$.
- **Refunds (`total_refunds_paise`)** = $\sum \text{refund\_paise}$.
- **Net Revenue (`net_sales_paise`)** = $\text{Gross Sales} - \text{Discounts} - \text{Refunds}$.
- **Orders (`total_orders`)** = $\text{COUNT}(\text{DISTINCT transaction\_reference})$ (prevents double counting multi-item bills).
- **Average Order Value (`average_order_value_paise`)** = $\lfloor \text{Net Revenue} / \text{Orders} \rfloor$ when $\text{Orders} > 0$, else `0`.
- **Quantity Sold** = $\sum \text{quantity}$ across valid items.
- **Period Growth %** = $((\text{Net}_{\text{curr}} - \text{Net}_{\text{prev}}) / \text{Net}_{\text{prev}}) \times 100$ when $\text{Net}_{\text{prev}} > 0$.
- **Optional Metrics Guard**:
  - `busy_hours`: Only returned when `transaction_time` is present.
  - `staff_performance`: Only returned when `staff_ref` is present.
  - `repeat_customers`: Only returned when consented `customer_ref_hash` is present.
  - `profitability` (`COGS`, `Gross Profit`, `Gross Margin %`, `Operating Profit`): Only returned when `unit_cost_paise` / `expenses` exist; otherwise `{ "available": false, "reason": "Cost data unavailable" }`.
