-- Olist E-Commerce: Does late delivery make customers unhappy?
-- Tables:
--   delivery    (delivered orders + review score + customer state)
--   order_items (which seller sold each item, used in Q7)
--   sellers     (the state of each seller, used in Q7)


-- Q1: How many orders are in the table? Are there missing values in review_score, is_late, or customer_state?
SELECT
    COUNT(*)                         AS total_orders,
    COUNT(DISTINCT order_id)         AS unique_orders,
    COUNT(*) - COUNT(review_score)   AS null_review,
    COUNT(*) - COUNT(is_late)        AS null_is_late,
    COUNT(*) - COUNT(customer_state) AS null_state
FROM delivery;
-- Result: 95824 orders, 95824 unique (each row is one order). No missing values in review_score, is_late or customer_state.


-- Q2: How many orders are late and how many are on time? What % of all orders is late?
SELECT
    COUNT(*) AS total_orders,
    SUM(is_late) AS late_orders,
    COUNT(*) - SUM(is_late) AS on_time_orders,
    ROUND(AVG(is_late) * 100, 1) AS late_pct
FROM delivery;
-- Result: 95824 orders. 6381 late and 89443 on time. 6.7% of orders are late (same as Python).


-- Q3: What is the average review score for late orders vs on-time orders?
SELECT
    is_late,
    COUNT(*) AS orders,
    ROUND(AVG(review_score), 2) AS avg_review_score
FROM delivery
GROUP BY is_late;
-- Result: on-time orders (0) get 4.29 stars on average, late orders (1) get only 2.27. About 2 stars less.


-- Q4: What % of late orders and on-time orders got a bad review (1 or 2 stars)?
SELECT
    is_late,
    COUNT(*) AS orders,
    ROUND(
        AVG(CASE WHEN review_score <= 2 THEN 1 ELSE 0 END) * 100,
        1
    ) AS bad_review_pct
FROM delivery
GROUP BY is_late;
-- Result: 9.3% of on-time orders got a bad review (1 or 2 stars), but 62.4% of late orders did.


-- Q5: What is the late % in each customer state (only states with 300+ orders), from worst to best?
SELECT
    customer_state,
    COUNT(*) AS orders,
    ROUND(AVG(is_late) * 100, 1) AS late_pct
FROM delivery
GROUP BY customer_state
HAVING COUNT(*) >= 300
ORDER BY late_pct DESC;
-- Result: 21 states have 300+ orders.
-- The worst states are AL (20.8%), MA (17.1%), SE (15.0%), PI (13.8%) and CE (13.7%). That is 2 to 3 times the average (6.7%).
-- The best are PR (4.0%), SP (4.4%) and MG (4.5%).
-- RJ is important: 11.9% late with 12211 orders, so it has many late orders in total.
-- Note: small differences from Python Step 5, because this table has only orders with a review (95824, not 96470).

-- Q6: For late orders only, does the number of late days change the review score?
SELECT
    CASE
        WHEN order_delay <= 3  THEN '1-3 days'
        WHEN order_delay <= 7  THEN '4-7 days'
        WHEN order_delay <= 14 THEN '8-14 days'
        ELSE '15+ days'
    END AS late_days,
    COUNT(*) AS orders,
    ROUND(AVG(review_score), 2) AS avg_review_score,
    ROUND(
        AVG(CASE WHEN review_score <= 2 THEN 1 ELSE 0 END) * 100,
        1
    ) AS bad_review_pct
FROM delivery
WHERE is_late = 1
GROUP BY late_days
ORDER BY MIN(order_delay);
-- Result: 6381 late orders.
-- 1-3 days late: 3.29 stars, 32.1% bad reviews.
-- 4-7 days late: 2.10 stars, 67.6% bad reviews.
-- 8-14 days late: 1.67 stars, 80.2% bad reviews.
-- 15+ days late: 1.72 stars, 78.4% bad reviews.
-- Even 1-3 days late drops the score from 4.29 (on time) to 3.29.
-- After about one week late, most customers are very unhappy, and it does not get much worse after that.


-- Q7: Are orders late more often when the seller is in a different state from the customer?
-- (this tests my guess from the Python notebook, Step 6)
-- First I add an index on the 2 id columns (run once). Without it, the JOIN is very slow.
CREATE INDEX idx_order ON order_items (order_id(32));
CREATE INDEX idx_seller ON sellers (seller_id(32));

SELECT
    CASE
        WHEN s.seller_state = d.customer_state THEN 'Same state'
        ELSE 'Different state'
    END AS seller_location,
    COUNT(*) AS orders,
    ROUND(AVG(d.is_late) * 100, 1) AS late_pct
FROM delivery d
JOIN order_items i ON d.order_id = i.order_id
JOIN sellers s ON i.seller_id = s.seller_id
WHERE i.order_item_id = 1
GROUP BY seller_location;
-- One order can have many items, so I keep only the first item. This way each order is counted once (95824 orders).
-- Result: different state: 61334 orders, 7.9% late. Same state: 34490 orders, 4.5% late.
-- This fits my guess, but it is a link, not a proven cause (for example, the distance is also longer).
