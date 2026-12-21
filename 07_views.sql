-- Views read by Looker Studio. Run each CREATE VIEW as its own query in the Supabase SQL Editor.

CREATE OR REPLACE VIEW v_mrr AS
WITH months AS (
  SELECT generate_series(DATE '2024-01-01', DATE '2025-12-01', INTERVAL '1 month')::date AS month_start
),
mrr AS (
  SELECT
    m.month_start,
    ROUND(SUM(
      CASE WHEN s.billing_cycle = 'monthly' THEN p.monthly_price ELSE p.annual_price / 12 END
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
FROM mrr;

CREATE OR REPLACE VIEW v_clv AS
WITH monthly_value AS (
  SELECT s.subscription_id, s.start_date, s.end_date,
         CASE WHEN s.billing_cycle = 'monthly' THEN p.monthly_price ELSE p.annual_price / 12 END AS mrr_value
  FROM subscriptions s
  JOIN products p ON p.plan_id = s.plan_id
),
churn AS (
  SELECT
    COUNT(*) FILTER (WHERE end_date IS NOT NULL) AS cancellations,
    SUM((COALESCE(end_date, DATE '2025-12-31') - start_date) / 30.0) AS total_customer_months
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

CREATE OR REPLACE VIEW v_cohort_retention AS
WITH cohort AS (
  SELECT user_id, signup_date, date_trunc('month', signup_date)::date AS cohort_month
  FROM users
),
cohort_size AS (
  SELECT cohort_month, COUNT(*) AS cohort_users FROM cohort GROUP BY cohort_month
),
activity AS (
  SELECT DISTINCT c.cohort_month, c.user_id,
         (EXTRACT(YEAR FROM age(a.activity_date::date, c.signup_date)) * 12
        + EXTRACT(MONTH FROM age(a.activity_date::date, c.signup_date)))::int AS month_number
  FROM user_activity a
  JOIN cohort c ON c.user_id = a.user_id
)
SELECT
  a.cohort_month,
  cs.cohort_users,
  a.month_number,
  COUNT(*) AS active_users,
  ROUND(100.0 * COUNT(*) / cs.cohort_users, 1) AS retention_pct
FROM activity a
JOIN cohort_size cs ON cs.cohort_month = a.cohort_month
GROUP BY a.cohort_month, cs.cohort_users, a.month_number;

CREATE OR REPLACE VIEW v_funnel_dropoff AS
WITH user_flags AS (
  SELECT
    u.user_id,
    COALESCE(BOOL_OR(a.activity_type = 'login'), false)           AS did_login,
    COALESCE(BOOL_OR(a.activity_type = 'create_project'), false)  AS did_project,
    COALESCE(BOOL_OR(a.activity_type = 'invite_teammate'), false) AS did_invite,
    COALESCE(BOOL_OR(a.activity_type = 'run_report'), false)      AS did_report,
    COALESCE(BOOL_OR(a.activity_type = 'export_data'), false)     AS did_export
  FROM users u
  LEFT JOIN user_activity a ON a.user_id = u.user_id
  GROUP BY u.user_id
),
stage_counts AS (
  SELECT 1 AS stage_order, 'Signed up' AS stage_name, COUNT(*) AS users FROM user_flags
  UNION ALL SELECT 2, 'Logged in', COUNT(*) FILTER (WHERE did_login) FROM user_flags
  UNION ALL SELECT 3, 'Created project', COUNT(*) FILTER (WHERE did_login AND did_project) FROM user_flags
  UNION ALL SELECT 4, 'Invited teammate', COUNT(*) FILTER (WHERE did_login AND did_project AND did_invite) FROM user_flags
  UNION ALL SELECT 5, 'Ran report', COUNT(*) FILTER (WHERE did_login AND did_project AND did_invite AND did_report) FROM user_flags
  UNION ALL SELECT 6, 'Exported data', COUNT(*) FILTER (WHERE did_login AND did_project AND did_invite AND did_report AND did_export) FROM user_flags
),
with_lag AS (
  SELECT stage_order, stage_name, users,
         LAG(users)  OVER (ORDER BY stage_order) AS prev_stage_users,
         LEAD(users) OVER (ORDER BY stage_order) AS next_stage_users
  FROM stage_counts
)
SELECT
  stage_order, stage_name, users, prev_stage_users, next_stage_users,
  prev_stage_users - users AS users_lost,
  ROUND(100.0 * (prev_stage_users - users) / NULLIF(prev_stage_users, 0), 1) AS dropoff_pct,
  RANK() OVER (ORDER BY (prev_stage_users - users) DESC NULLS LAST) AS dropoff_rank
FROM with_lag;

-- Keep the views away from Supabase's public API
REVOKE ALL ON v_mrr, v_clv, v_cohort_retention, v_funnel_dropoff FROM anon, authenticated;

-- Read-only BI user (replace the placeholder password; never commit a real one)
-- CREATE ROLE looker_ro LOGIN PASSWORD 'your-password-here';
-- GRANT USAGE ON SCHEMA public TO looker_ro;
-- GRANT SELECT ON v_mrr, v_clv, v_cohort_retention, v_funnel_dropoff TO looker_ro;
