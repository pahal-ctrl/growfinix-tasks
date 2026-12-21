-- Monthly retention cohorts: users grouped by signup month,
-- active = at least one user_activity row in that calendar month since signup.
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
GROUP BY a.cohort_month, cs.cohort_users, a.month_number
ORDER BY a.cohort_month, a.month_number;
