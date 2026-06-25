-- ============================================================
-- 04_joins.sql
-- Student: Shubhankar Pharasi (rotman_ddm_2602001)
-- JOIN queries (INNER, LEFT, and combinations)
-- ============================================================

-- 1. Orders with customer names
SELECT
    o.order_id,
    c.first_name || ' ' || c.last_name AS customer_name,
    o.order_date,
    o.order_status
FROM orders o
JOIN customers c ON o.customer_id = c.customer_id;

-- 2. Orders with payment details
SELECT
    o.order_id,
    o.order_status,
    p.payment_method,
    p.payment_status,
    p.payment_amount
FROM orders o
JOIN payments p ON o.order_id = p.order_id;

-- 3. Order items with product names and categories
SELECT
    oi.order_id,
    pr.product_name,
    pr.category,
    oi.quantity,
    oi.unit_price
FROM order_items oi
JOIN products pr ON oi.product_id = pr.product_id;

-- 4. Full order detail with customer, product, and payment information
SELECT
    o.order_id,
    c.first_name || ' ' || c.last_name AS customer_name,
    pr.product_name,
    oi.quantity,
    oi.unit_price,
    pay.payment_method,
    pay.payment_status
FROM orders o
JOIN customers c ON o.customer_id = c.customer_id
JOIN order_items oi ON o.order_id = oi.order_id
JOIN products pr ON oi.product_id = pr.product_id
LEFT JOIN payments pay ON o.order_id = pay.order_id;

-- 5. Revenue by customer
SELECT
    c.customer_id,
    c.first_name || ' ' || c.last_name AS customer_name,
    SUM(oi.quantity * oi.unit_price) AS total_revenue
FROM customers c
JOIN orders o ON c.customer_id = o.customer_id
JOIN order_items oi ON o.order_id = oi.order_id
GROUP BY c.customer_id
ORDER BY total_revenue DESC;

-- 6. Revenue by city
SELECT
    o.delivery_city,
    SUM(oi.quantity * oi.unit_price) AS revenue
FROM orders o
JOIN order_items oi ON o.order_id = oi.order_id
GROUP BY o.delivery_city
ORDER BY revenue DESC;

-- 7. Revenue by product category
SELECT
    pr.category,
    SUM(oi.quantity * oi.unit_price) AS revenue
FROM order_items oi
JOIN products pr ON oi.product_id = pr.product_id
GROUP BY pr.category
ORDER BY revenue DESC;

-- 8. Customers who have not placed any orders (LEFT JOIN with NULL check)
SELECT
    c.customer_id,
    c.first_name,
    c.last_name
FROM customers c
LEFT JOIN orders o ON c.customer_id = o.customer_id
WHERE o.order_id IS NULL;

-- 9. Orders that have payment failures
SELECT
    o.order_id,
    o.order_status,
    p.payment_status,
    p.payment_amount
FROM orders o
JOIN payments p ON o.order_id = p.order_id
WHERE p.payment_status = 'Failed';

-- 10. Customers with completed orders only
-- (customers who have at least one order, and none of their orders are anything other than Completed)
SELECT
    c.customer_id,
    c.first_name,
    c.last_name
FROM customers c
JOIN orders o ON c.customer_id = o.customer_id
GROUP BY c.customer_id
HAVING SUM(CASE WHEN o.order_status != 'Completed' THEN 1 ELSE 0 END) = 0;

-- 11. Products that were never ordered
SELECT
    pr.product_id,
    pr.product_name
FROM products pr
LEFT JOIN order_items oi ON pr.product_id = oi.product_id
WHERE oi.order_item_id IS NULL;

-- 12. Top 5 customers by total successful payment amount
SELECT
    c.customer_id,
    c.first_name || ' ' || c.last_name AS customer_name,
    SUM(p.payment_amount) AS total_successful_payments
FROM customers c
JOIN orders o ON c.customer_id = o.customer_id
JOIN payments p ON o.order_id = p.order_id
WHERE p.payment_status = 'Success'
GROUP BY c.customer_id
ORDER BY total_successful_payments DESC
LIMIT 5;
