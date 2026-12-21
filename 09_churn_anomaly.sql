-- Monthly cancellations. Months with zero cancellations do not appear.
-- This result was pasted into Gemini to interpret the May-June 2025 spike.
SELECT
  date_trunc('month', end_date)::date AS cancel_month,
  COUNT(*)                            AS cancellations
FROM subscriptions
WHERE end_date IS NOT NULL
GROUP BY 1
ORDER BY 1;
