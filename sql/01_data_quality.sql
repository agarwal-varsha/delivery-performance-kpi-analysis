-- 01_data_quality.sql
-- Checks I run before trusting any KPI. Each query returns one number or a small table.

-- 1. How many orders are in each status?
SELECT order_status, COUNT(*) AS orders
FROM orders
GROUP BY order_status
ORDER BY orders DESC;

-- 2. Delivered orders that have no delivery date (cannot be measured)
SELECT COUNT(*) AS delivered_without_date
FROM orders
WHERE order_status = 'delivered'
  AND order_delivered_customer_date IS NULL;

-- 3. Orders NOT marked delivered that still have a delivery date (status and dates disagree)
SELECT COUNT(*) AS not_delivered_but_has_date
FROM orders
WHERE order_status <> 'delivered'
  AND order_delivered_customer_date IS NOT NULL;

-- 4. Impossible order of events: handed to carrier BEFORE payment was approved
SELECT COUNT(*) AS carrier_before_approval
FROM orders
WHERE order_delivered_carrier_date < order_approved_at;

-- 5. Impossible order of events: delivered to customer BEFORE handed to carrier
SELECT COUNT(*) AS delivered_before_carrier
FROM orders
WHERE order_delivered_customer_date < order_delivered_carrier_date;

-- 6. Duplicate review IDs, and orders with more than one review
SELECT
    (SELECT COUNT(*) - COUNT(DISTINCT review_id) FROM reviews) AS duplicate_review_ids,
    (SELECT COUNT(*) FROM (SELECT order_id FROM reviews GROUP BY order_id HAVING COUNT(*) > 1)) AS orders_with_2plus_reviews;

-- 7. Orders per month: the first and last months are too small to use
SELECT strftime('%Y-%m', order_purchase_timestamp) AS month, COUNT(*) AS orders
FROM orders
GROUP BY month
ORDER BY month;
