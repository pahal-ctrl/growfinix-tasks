-- Synthetic data for CloudFlow. Run each block ONCE, in order.
-- Includes a planted churn spike around May-June 2025.

-- 1. Plans
INSERT INTO products (plan_name, monthly_price, annual_price)
VALUES
  ('Starter',    49.00,   490.00),
  ('Growth',    149.00,  1490.00),
  ('Enterprise', 499.00, 4990.00);

-- 2. 500 customers, signups Jan 2024 - Dec 2025 (later signups more likely)
INSERT INTO customers (company_name, industry, country, signup_date, company_size)
SELECT
  (ARRAY['Nova','Apex','Blue','Cloud','Iron','Pixel','Summit','Orbit','Vertex','Quantum','Zen','Bright'])[1 + floor(random()*12)::int]
  || ' ' ||
  (ARRAY['Labs','Systems','Dynamics','Logistics','Analytics','Works','Group','Solutions','Technologies','Partners'])[1 + floor(random()*10)::int]
  || ' ' || g,
  (ARRAY['Fintech','Healthcare','E-commerce','Education','Logistics','Media','Manufacturing','Real Estate'])[1 + floor(random()*8)::int],
  (ARRAY['India','United States','United Kingdom','Germany','Canada','Australia','Singapore'])[1 + floor(random()*7)::int],
  DATE '2024-01-01' + floor(sqrt(random()) * 730)::int,
  (ARRAY['1-10','11-50','51-200','201-1000'])[1 + floor(random()*4)::int]
FROM generate_series(1, 500) AS g;

-- 3. Users (1-5 per customer, first is admin)
INSERT INTO users (customer_id, full_name, email, signup_date, user_role)
SELECT
  c.customer_id,
  (ARRAY['Aarav','Priya','Rohan','Sneha','John','Emily','Liam','Sophia','Hans','Anna','Chen','Maya'])[1 + floor(random()*12)::int]
  || ' ' ||
  (ARRAY['Sharma','Patel','Smith','Johnson','Mueller','Brown','Wong','Singh','Taylor','Khan'])[1 + floor(random()*10)::int],
  'user' || c.customer_id || '_' || n || '@example.com',
  LEAST(c.signup_date + floor(random()*30)::int, DATE '2025-12-31'),
  CASE
    WHEN n = 1 THEN 'admin'
    WHEN random() < 0.3 THEN 'manager'
    ELSE 'member'
  END
FROM customers c
CROSS JOIN LATERAL generate_series(1, 1 + floor(random()*5)::int) AS n;

-- 4. Subscriptions (50% Starter / 35% Growth / 15% Enterprise; 70% monthly / 30% annual)
INSERT INTO subscriptions (customer_id, plan_id, start_date, end_date, billing_cycle, status)
SELECT
  customer_id,
  plan_id,
  start_date,
  end_date,
  billing_cycle,
  CASE WHEN end_date IS NULL THEN 'active' ELSE 'canceled' END
FROM (
  SELECT
    c.customer_id,
    CASE
      WHEN r1 < 0.50 THEN 1
      WHEN r1 < 0.85 THEN 2
      ELSE 3
    END AS plan_id,
    c.signup_date AS start_date,
    CASE
      WHEN c.signup_date + months_alive * 30 > DATE '2025-12-31' THEN NULL
      ELSE c.signup_date + months_alive * 30
    END AS end_date,
    CASE WHEN r2 < 0.70 THEN 'monthly' ELSE 'annual' END AS billing_cycle
  FROM (
    SELECT
      customer_id,
      signup_date,
      random() AS r1,
      random() AS r2,
      CASE
        WHEN random() < 0.08 AND signup_date < DATE '2025-05-01'
          THEN (DATE '2025-06-15' - signup_date) / 30
        ELSE ceil(ln(1 - random()) / ln(0.96))::int
      END AS months_alive
    FROM customers
  ) c
) s;

-- 5. Payments (monthly or annual billing until cancellation / 2025-12-31)
INSERT INTO payments (customer_id, subscription_id, amount, payment_date, payment_status)
SELECT
  customer_id,
  subscription_id,
  amount,
  payment_date,
  CASE
    WHEN r < 0.95 THEN 'successful'
    WHEN r < 0.98 THEN 'failed'
    ELSE 'refunded'
  END
FROM (
  SELECT
    s.customer_id,
    s.subscription_id,
    CASE WHEN s.billing_cycle = 'monthly' THEN p.monthly_price ELSE p.annual_price END AS amount,
    (s.start_date +
      CASE WHEN s.billing_cycle = 'monthly' THEN n * INTERVAL '1 month'
           ELSE n * INTERVAL '1 year' END)::date AS payment_date,
    COALESCE(s.end_date, DATE '2025-12-31') AS last_day,
    random() AS r
  FROM subscriptions s
  JOIN products p ON p.plan_id = s.plan_id
  CROSS JOIN generate_series(0, 24) AS n
) x
WHERE payment_date <= LEAST(last_day, DATE '2025-12-31');

-- 6. User activity (fades over time, stops when the subscription ends)
INSERT INTO user_activity (user_id, activity_date, activity_type, feature_used)
SELECT
  user_id,
  activity_ts,
  (ARRAY['login','login','login','create_project','invite_teammate','run_report','export_data'])[1 + floor(random()*7)::int],
  (ARRAY['Dashboard','Reports','Integrations','Automation','Team Settings'])[1 + floor(random()*5)::int]
FROM (
  SELECT
    u.user_id,
    COALESCE(s.end_date, DATE '2025-12-31') AS last_day,
    u.signup_date
      + n * INTERVAL '1 month'
      + floor(random()*28) * INTERVAL '1 day'
      + random() * INTERVAL '23 hours' AS activity_ts
  FROM users u
  JOIN subscriptions s ON s.customer_id = u.customer_id
  CROSS JOIN generate_series(0, 23) AS n
  CROSS JOIN generate_series(1, 3) AS k
  WHERE random() < 0.85 * power(0.97, n)
) x
WHERE activity_ts::date <= LEAST(last_day, DATE '2025-12-31');
