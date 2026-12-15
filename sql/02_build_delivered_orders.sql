-- 02_build_delivered_orders.sql
-- Builds one clean table with one row per delivered order. Every KPI is calculated from this table.
--
-- Rules (decided after the data-quality checks):
--   * status = 'delivered' and a delivery date exists
--   * purchased Jan 2017 - Aug 2018 (2016 and Sep-Oct 2018 have too few orders)
--   * LATE = delivered on a later calendar day than the promised (estimated) date
--   * review score = average score if an order has more than one review

DROP TABLE IF EXISTS delivered_orders;

CREATE TABLE delivered_orders AS
WITH review_per_order AS (
    SELECT order_id, AVG(review_score) AS review_score
    FROM reviews
    GROUP BY order_id
)
SELECT
    o.order_id,
    c.customer_state,
    date(o.order_purchase_timestamp)                       AS purchase_date,
    strftime('%Y-%m', o.order_purchase_timestamp)          AS purchase_month,
    date(o.order_delivered_customer_date)                  AS delivered_date,
    date(o.order_estimated_delivery_date)                  AS promised_date,
    CAST(julianday(date(o.order_delivered_customer_date)) - julianday(date(o.order_purchase_timestamp)) AS INTEGER) AS delivery_days,
    CAST(julianday(date(o.order_estimated_delivery_date)) - julianday(date(o.order_purchase_timestamp)) AS INTEGER) AS promised_days,
    CAST(julianday(date(o.order_delivered_customer_date)) - julianday(date(o.order_estimated_delivery_date)) AS INTEGER) AS days_late,
    CASE WHEN date(o.order_delivered_customer_date) > date(o.order_estimated_delivery_date) THEN 1 ELSE 0 END AS is_late,
    r.review_score
FROM orders o
JOIN customers c        ON c.customer_id = o.customer_id
LEFT JOIN review_per_order r ON r.order_id = o.order_id
WHERE o.order_status = 'delivered'
  AND o.order_delivered_customer_date IS NOT NULL
  AND o.order_purchase_timestamp >= '2017-01-01'
  AND o.order_purchase_timestamp <  '2018-09-01';

SELECT COUNT(*) AS delivered_orders_in_scope FROM delivered_orders;
