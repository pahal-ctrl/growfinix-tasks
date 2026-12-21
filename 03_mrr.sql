-- Monthly Recurring Revenue with month-over-month change (LAG window function)
-- Annual plans count at annual_price / 12.
WITH months AS (
  SELECT generate_series(DATE '2024-01-01', DATE '2025-12-01', INTERVAL '1 month')::date AS month_start
),
mrr AS (
  SELECT
    m.month_start,
    ROUND(SUM(
      CASE WHEN s.billing_cycle = 'monthly'
           THEN p.monthly_price
           ELSE p.annual_price / 12
      END
    ), 2) AS mrr,
    COUNT(*) AS active_subs
  FROM months m
  JOIN subscriptions s
    ON s.start_date <= (m.month_start + INTERVAL '1 month - 1 day')::date
   AND (s.end_date IS NULL OR s.end_date > (m.month_start + INTERVAL '1 month - 1 day')::date)
  JOIN products p ON p.plan_id = s.plan_id
  GROUP BY m.month_start
)
SELECT
  month_start,
  active_subs,
  mrr,
  mrr - LAG(mrr) OVER (ORDER BY month_start) AS mrr_change,
  ROUND(100.0 * (mrr - LAG(mrr) OVER (ORDER BY month_start))
        / NULLIF(LAG(mrr) OVER (ORDER BY month_start), 0), 2) AS mom_growth_pct
FROM mrr
ORDER BY month_start;
