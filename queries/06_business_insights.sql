-- ============================================================
-- 06_business_insights.sql
-- Student: Shubhankar Pharasi (rotman_ddm_2602001)
-- Business insight queries
--
-- Recency rule used in Q6: an order is considered "recent" if its
-- order_date is within the last 30 days from the most recent order
-- date present in the data (2023-08-16 in this dataset). So anything
-- before 2023-07-17 counts as "not recent". This is documented again
-- in the README.
-- ============================================================

-- 1. Which customer segment generates the highest revenue?
SELECT
    c.segment,
    SUM(oi.quantity * oi.unit_price) AS total_revenue
FROM order_items oi
JOIN orders o ON oi.order_id = o.order_id
JOIN customers c ON o.customer_id = c.customer_id
GROUP BY c.segment
ORDER BY total_revenue DESC
LIMIT 1;

-- 2. Which region has the highest successful payment amount?
SELECT
    c.region,
    SUM(p.payment_amount) AS successful_amount
FROM payments p
JOIN orders o ON p.order_id = o.order_id
JOIN customers c ON o.customer_id = c.customer_id
WHERE p.payment_status = 'Success'
GROUP BY c.region
ORDER BY successful_amount DESC
LIMIT 1;

-- 3. Which product category has the highest gross profit?
SELECT
    p.category,
    SUM(oi.quantity * (oi.unit_price - p.cost_price)) AS gross_profit
FROM order_items oi
JOIN products p ON oi.product_id = p.product_id
GROUP BY p.category
ORDER BY gross_profit DESC
LIMIT 1;

-- 4. Which city has the highest number of cancelled orders?
SELECT
    delivery_city,
    COUNT(*) AS cancelled_count
FROM orders
WHERE order_status = 'Cancelled'
GROUP BY delivery_city
ORDER BY cancelled_count DESC
LIMIT 1;

-- 5. Which payment method has the highest failure rate?
SELECT
    payment_method,
    SUM(CASE WHEN payment_status = 'Failed' THEN 1 ELSE 0 END) * 1.0 / COUNT(*) AS failure_rate
FROM payments
GROUP BY payment_method
ORDER BY failure_rate DESC
LIMIT 1;

-- 6. Which customers are high value but have not ordered recently?
-- "High value" = total spend above the average customer spend.
-- "Not ordered recently" = their most recent order is older than 30 days
-- before the latest order date in the dataset (see comment at top of file).
SELECT
    c.customer_id,
    c.first_name || ' ' || c.last_name AS customer_name,
    SUM(oi.quantity * oi.unit_price) AS total_spend,
    MAX(o.order_date) AS last_order_date
FROM customers c
JOIN orders o ON c.customer_id = o.customer_id
JOIN order_items oi ON o.order_id = oi.order_id
GROUP BY c.customer_id
HAVING total_spend > (
        SELECT AVG(cust_spend) FROM (
            SELECT SUM(oi2.quantity * oi2.unit_price) AS cust_spend
            FROM orders o2
            JOIN order_items oi2 ON o2.order_id = oi2.order_id
            GROUP BY o2.customer_id
        )
    )
    AND MAX(o.order_date) < date((SELECT MAX(order_date) FROM orders), '-30 days');

-- 7. Which products sell frequently (high quantity) but generate low profit?
-- "Frequent" = quantity sold above average, "low profit" = total profit below average
SELECT
    p.product_name,
    SUM(oi.quantity) AS total_quantity_sold,
    SUM(oi.quantity * (oi.unit_price - p.cost_price)) AS total_profit
FROM order_items oi
JOIN products p ON oi.product_id = p.product_id
GROUP BY p.product_name
HAVING total_quantity_sold > (SELECT AVG(qty) FROM (SELECT SUM(quantity) AS qty FROM order_items GROUP BY product_id))
   AND total_profit < (SELECT AVG(profit) FROM (
        SELECT SUM(oi2.quantity * (oi2.unit_price - p2.cost_price)) AS profit
        FROM order_items oi2 JOIN products p2 ON oi2.product_id = p2.product_id
        GROUP BY p2.product_id
   ));

-- 8. Which products generate high profit but low quantity sold?
SELECT
    p.product_name,
    SUM(oi.quantity) AS total_quantity_sold,
    SUM(oi.quantity * (oi.unit_price - p.cost_price)) AS total_profit
FROM order_items oi
JOIN products p ON oi.product_id = p.product_id
GROUP BY p.product_name
HAVING total_profit > (SELECT AVG(profit) FROM (
        SELECT SUM(oi2.quantity * (oi2.unit_price - p2.cost_price)) AS profit
        FROM order_items oi2 JOIN products p2 ON oi2.product_id = p2.product_id
        GROUP BY p2.product_id
   ))
   AND total_quantity_sold < (SELECT AVG(qty) FROM (SELECT SUM(quantity) AS qty FROM order_items GROUP BY product_id));

-- 9. Which customer segment has the highest average order value?
SELECT
    c.segment,
    AVG(order_total) AS avg_order_value
FROM (
    SELECT o.customer_id, o.order_id, SUM(oi.quantity * oi.unit_price) AS order_total
    FROM orders o
    JOIN order_items oi ON o.order_id = oi.order_id
    GROUP BY o.order_id
) sub
JOIN customers c ON sub.customer_id = c.customer_id
GROUP BY c.segment
ORDER BY avg_order_value DESC
LIMIT 1;

-- 10. Top 5 actionable insights for the business
-- This is a summary query pulling together category revenue, profit and
-- failure rate so the numbers behind the README insights can be checked in one place.
SELECT
    p.category,
    SUM(oi.quantity * oi.unit_price) AS revenue,
    SUM(oi.quantity * (oi.unit_price - p.cost_price)) AS profit,
    COUNT(DISTINCT oi.order_id) AS orders_containing_category
FROM order_items oi
JOIN products p ON oi.product_id = p.product_id
GROUP BY p.category
ORDER BY revenue DESC;
