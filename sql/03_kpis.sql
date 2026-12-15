-- 03_kpis.sql
-- The KPI queries behind the dashboard and the manager memo.

-- KPI 1. Headline numbers
SELECT
    COUNT(*)                                             AS orders,
    ROUND(100.0 * SUM(is_late) / COUNT(*), 1)            AS late_pct,
    ROUND(100.0 - 100.0 * SUM(is_late) / COUNT(*), 1)    AS on_time_pct,
    ROUND(AVG(delivery_days), 1)                         AS avg_delivery_days,
    ROUND(AVG(promised_days), 1)                         AS avg_promised_days,
    ROUND(AVG(CASE WHEN is_late = 1 THEN days_late END), 1) AS avg_days_late_when_late,
    ROUND(AVG(review_score), 2)                          AS avg_review
FROM delivered_orders;

-- KPI 2. Monthly trend: is late delivery getting better or worse?
SELECT purchase_month,
       COUNT(*)                                  AS orders,
       ROUND(100.0 * SUM(is_late) / COUNT(*), 1) AS late_pct
FROM delivered_orders
GROUP BY purchase_month
ORDER BY purchase_month;

-- KPI 3. Does lateness hurt the review score?
SELECT
    CASE
        WHEN days_late <= 0 THEN '1. On time or early'
        WHEN days_late <= 3 THEN '2. 1-3 days late'
        WHEN days_late <= 7 THEN '3. 4-7 days late'
        ELSE                     '4. 8+ days late'
    END                                   AS lateness,
    COUNT(*)                              AS orders,
    ROUND(AVG(review_score), 2)           AS avg_review,
    ROUND(100.0 * SUM(CASE WHEN review_score <= 2 THEN 1 ELSE 0 END) / COUNT(review_score), 1) AS pct_1_or_2_star
FROM delivered_orders
GROUP BY lateness
ORDER BY lateness;

-- KPI 4. Late rate by customer state (states with at least 500 orders)
SELECT customer_state,
       COUNT(*)                                  AS orders,
       ROUND(100.0 * SUM(is_late) / COUNT(*), 1) AS late_pct,
       ROUND(AVG(delivery_days), 1)              AS avg_delivery_days
FROM delivered_orders
GROUP BY customer_state
HAVING COUNT(*) >= 500
ORDER BY late_pct DESC;

-- KPI 5. Seller ranking: which sellers are late most often? (sellers with at least 100 orders)
-- An order can contain items from several sellers, so we count distinct orders per seller.
WITH seller_orders AS (
    SELECT DISTINCT oi.seller_id, d.order_id, d.is_late, d.review_score
    FROM order_items oi
    JOIN delivered_orders d ON d.order_id = oi.order_id
),
seller_kpis AS (
    SELECT seller_id,
           COUNT(*)                                  AS orders,
           SUM(is_late)                              AS late_orders,
           ROUND(100.0 * SUM(is_late) / COUNT(*), 1) AS late_pct,
           ROUND(AVG(review_score), 2)               AS avg_review
    FROM seller_orders
    GROUP BY seller_id
    HAVING COUNT(*) >= 100
)
SELECT RANK() OVER (ORDER BY late_pct DESC) AS late_rank,
       k.seller_id, s.seller_state, k.orders, k.late_orders, k.late_pct, k.avg_review
FROM seller_kpis k
JOIN sellers s ON s.seller_id = k.seller_id
ORDER BY late_rank
LIMIT 15;

-- KPI 6. Are late deliveries concentrated in a few sellers?
-- Compare the top 10% of sellers (by number of late orders) with their share of ALL orders.
-- If their share of late orders is much bigger than their share of all orders, lateness is concentrated.
WITH seller_counts AS (
    SELECT oi.seller_id,
           COUNT(DISTINCT d.order_id)                                        AS orders,
           COUNT(DISTINCT CASE WHEN d.is_late = 1 THEN d.order_id END)       AS late_orders
    FROM order_items oi
    JOIN delivered_orders d ON d.order_id = oi.order_id
    GROUP BY oi.seller_id
),
ranked AS (
    SELECT seller_id, orders, late_orders,
           NTILE(10) OVER (ORDER BY late_orders DESC) AS decile
    FROM seller_counts
)
SELECT COUNT(*)                                                                           AS sellers_in_top_10pct,
       ROUND(100.0 * SUM(late_orders) / (SELECT SUM(late_orders) FROM seller_counts), 1) AS share_of_late_orders_pct,
       ROUND(100.0 * SUM(orders)      / (SELECT SUM(orders)      FROM seller_counts), 1) AS share_of_all_orders_pct
FROM ranked
WHERE decile = 1;

-- KPI 7. Where do the late orders come from? Share of all late orders by customer state (top 5)
SELECT customer_state,
       SUM(is_late)                                                              AS late_orders,
       ROUND(100.0 * SUM(is_late) / (SELECT SUM(is_late) FROM delivered_orders), 1) AS share_of_late_pct,
       ROUND(100.0 * COUNT(*)     / (SELECT COUNT(*)     FROM delivered_orders), 1) AS share_of_orders_pct
FROM delivered_orders
GROUP BY customer_state
ORDER BY late_orders DESC
LIMIT 5;
