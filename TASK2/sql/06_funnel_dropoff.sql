-- Strict six-stage funnel from user_activity.
-- LAG/LEAD compare adjacent stages; RANK = 1 is the biggest leak.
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
  UNION ALL
  SELECT 2, 'Logged in', COUNT(*) FILTER (WHERE did_login) FROM user_flags
  UNION ALL
  SELECT 3, 'Created project', COUNT(*) FILTER (WHERE did_login AND did_project) FROM user_flags
  UNION ALL
  SELECT 4, 'Invited teammate', COUNT(*) FILTER (WHERE did_login AND did_project AND did_invite) FROM user_flags
  UNION ALL
  SELECT 5, 'Ran report', COUNT(*) FILTER (WHERE did_login AND did_project AND did_invite AND did_report) FROM user_flags
  UNION ALL
  SELECT 6, 'Exported data', COUNT(*) FILTER (WHERE did_login AND did_project AND did_invite AND did_report AND did_export) FROM user_flags
),
with_lag AS (
  SELECT
    stage_order,
    stage_name,
    users,
    LAG(users)  OVER (ORDER BY stage_order) AS prev_stage_users,
    LEAD(users) OVER (ORDER BY stage_order) AS next_stage_users
  FROM stage_counts
)
SELECT
  stage_order,
  stage_name,
  users,
  prev_stage_users,
  next_stage_users,
  prev_stage_users - users AS users_lost,
  ROUND(100.0 * (prev_stage_users - users) / NULLIF(prev_stage_users, 0), 1) AS dropoff_pct,
  RANK() OVER (ORDER BY (prev_stage_users - users) DESC NULLS LAST) AS dropoff_rank
FROM with_lag
ORDER BY stage_order;
