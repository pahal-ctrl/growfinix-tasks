-- Query optimization: EXPLAIN ANALYZE before and after adding an index.

-- BEFORE (no index). Result in this project: Seq Scan on payments, 20.254 ms
EXPLAIN ANALYZE
SELECT date_trunc('month', payment_date) AS month, SUM(amount)
FROM payments
WHERE customer_id = 100
GROUP BY 1;

-- Create the index, then refresh statistics
CREATE INDEX idx_payments_customer_date ON payments (customer_id, payment_date);
ANALYZE payments;

-- AFTER. Result in this project: Bitmap Index Scan, 0.295 ms (roughly 60-70x faster)
EXPLAIN ANALYZE
SELECT date_trunc('month', payment_date) AS month, SUM(amount)
FROM payments
WHERE customer_id = 100
GROUP BY 1;
