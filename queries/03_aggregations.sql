-- ============================================================
-- 03_aggregations.sql
-- Student: Shubhankar Pharasi (rotman_ddm_2602001)
-- Aggregation queries (COUNT, SUM, AVG, GROUP BY, HAVING)
-- ============================================================

-- 1. Total number of customers
SELECT COUNT(*) AS total_customers
FROM customers;

-- 2. Total number of orders
SELECT COUNT(*) AS total_orders
FROM orders;

-- 3. Total successful payment amount
SELECT SUM(payment_amount) AS total_successful_payments
FROM payments
WHERE payment_status = 'Success';

-- 4. Revenue by product category
SELECT
    p.category,
    SUM(oi.quantity * oi.unit_price) AS category_revenue
FROM order_items oi
JOIN products p ON oi.product_id = p.product_id
GROUP BY p.category
ORDER BY category_revenue DESC;

-- 5. Revenue by region
SELECT
    c.region,
    SUM(oi.quantity * oi.unit_price) AS region_revenue
FROM order_items oi
JOIN orders o ON oi.order_id = o.order_id
JOIN customers c ON o.customer_id = c.customer_id
GROUP BY c.region
ORDER BY region_revenue DESC;

-- 6. Revenue by customer segment
SELECT
    c.segment,
    SUM(oi.quantity * oi.unit_price) AS segment_revenue
FROM order_items oi
JOIN orders o ON oi.order_id = o.order_id
JOIN customers c ON o.customer_id = c.customer_id
GROUP BY c.segment
ORDER BY segment_revenue DESC;

-- 7. Average order value (per order, based on its items)
SELECT AVG(order_total) AS average_order_value
FROM (
    SELECT order_id, SUM(quantity * unit_price) AS order_total
    FROM order_items
    GROUP BY order_id
);

-- 8. Average order value by city
SELECT
    o.delivery_city,
    AVG(order_total) AS avg_order_value
FROM (
    SELECT order_id, SUM(quantity * unit_price) AS order_total
    FROM order_items
    GROUP BY order_id
) ot
JOIN orders o ON ot.order_id = o.order_id
GROUP BY o.delivery_city
ORDER BY avg_order_value DESC;

-- 9. Number of orders by payment method
SELECT
    payment_method,
    COUNT(*) AS number_of_orders
FROM payments
GROUP BY payment_method
ORDER BY number_of_orders DESC;

-- 10. Gross profit by product category
SELECT
    p.category,
    SUM(oi.quantity * (oi.unit_price - p.cost_price)) AS gross_profit
FROM order_items oi
JOIN products p ON oi.product_id = p.product_id
GROUP BY p.category
ORDER BY gross_profit DESC;

-- 11. Top 5 products by quantity sold
SELECT
    p.product_name,
    SUM(oi.quantity) AS total_quantity_sold
FROM order_items oi
JOIN products p ON oi.product_id = p.product_id
GROUP BY p.product_name
ORDER BY total_quantity_sold DESC
LIMIT 5;

-- 12. Product categories having revenue above a chosen threshold (using HAVING)
-- threshold chosen here is 30000, can be adjusted
SELECT
    p.category,
    SUM(oi.quantity * oi.unit_price) AS category_revenue
FROM order_items oi
JOIN products p ON oi.product_id = p.product_id
GROUP BY p.category
HAVING SUM(oi.quantity * oi.unit_price) > 30000
ORDER BY category_revenue DESC;
