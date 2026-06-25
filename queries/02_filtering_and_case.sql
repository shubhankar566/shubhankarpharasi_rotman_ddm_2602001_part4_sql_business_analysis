-- ============================================================
-- 02_filtering_and_case.sql
-- Student: Shubhankar Pharasi (rotman_ddm_2602001)
-- Filtering, WHERE conditions and CASE statements
-- ============================================================

-- 1. Customers from a selected region (using North as example)
SELECT first_name, last_name, city, region
FROM customers
WHERE region = 'North';

-- 2. Products above a selected price (above 3000 as example)
SELECT product_name, category, unit_price
FROM products
WHERE unit_price > 3000;

-- 3. Orders placed between two dates
SELECT order_id, customer_id, order_date, order_status
FROM orders
WHERE order_date BETWEEN '2023-07-01' AND '2023-07-31';

-- 4. Customers with Gmail addresses
SELECT first_name, last_name, email
FROM customers
WHERE email LIKE '%@gmail.com';

-- 5. Orders with cancelled or returned status
SELECT order_id, customer_id, order_status
FROM orders
WHERE order_status IN ('Cancelled', 'Returned');

-- 6. Payments with failed status
SELECT payment_id, order_id, payment_method, payment_amount
FROM payments
WHERE payment_status = 'Failed';

-- 7. Products where selling price is less than cost price (loss-making products)
SELECT product_name, unit_price, cost_price
FROM products
WHERE unit_price < cost_price;

-- 8. Order value category using CASE
-- Categorising each order item's line value into Low / Medium / High
SELECT
    order_item_id,
    order_id,
    (quantity * unit_price) AS line_value,
    CASE
        WHEN (quantity * unit_price) < 1000 THEN 'Low'
        WHEN (quantity * unit_price) BETWEEN 1000 AND 5000 THEN 'Medium'
        ELSE 'High'
    END AS value_category
FROM order_items;

-- 9. Customer segment label using CASE
-- Re-labelling the raw segment value into a friendlier display label
SELECT
    customer_id,
    first_name,
    last_name,
    segment,
    CASE segment
        WHEN 'Consumer' THEN 'Individual Buyer'
        WHEN 'Corporate' THEN 'Business Buyer'
        WHEN 'Home Office' THEN 'Small Office Buyer'
        ELSE 'Unknown'
    END AS segment_label
FROM customers;

-- 10. Orders from a selected month (June 2023 as example)
SELECT order_id, customer_id, order_date, order_status
FROM orders
WHERE strftime('%Y-%m', order_date) = '2023-06';
