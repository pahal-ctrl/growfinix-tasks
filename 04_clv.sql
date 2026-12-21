-- Customer Lifetime Value = ARPA / monthly churn rate
-- Churn rate = cancellations / total customer-months of exposure.
WITH monthly_value AS (
  SELECT
    s.subscription_id,
    s.start_date,
    s.end_date,
    CASE WHEN s.billing_cycle = 'monthly'
         THEN p.monthly_price
         ELSE p.annual_price / 12
    END AS mrr_value
  FROM subscriptions s
  JOIN products p ON p.plan_id = s.plan_id
),
churn AS (
  SELECT
    COUNT(*) FILTER (WHERE end_date IS NOT NULL) AS cancellations,
    SUM(
      (COALESCE(end_date, DATE '2025-12-31') - start_date) / 30.0
    ) AS total_customer_months
  FROM monthly_value
),
arpa AS (
  SELECT ROUND(AVG(mrr_value), 2) AS arpa FROM monthly_value
)
SELECT
  a.arpa,
  ROUND(c.cancellations / NULLIF(c.total_customer_months, 0), 4) AS monthly_churn_rate,
  ROUND(a.arpa / NULLIF(c.cancellations / NULLIF(c.total_customer_months, 0), 0), 2) AS clv
FROM arpa a
CROSS JOIN churn c;
