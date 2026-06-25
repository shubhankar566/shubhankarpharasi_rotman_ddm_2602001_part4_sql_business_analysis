-- ============================================================
-- 01_basic_select.sql
-- Student: Shubhankar Pharasi (rotman_ddm_2602001)
-- Basic SELECT queries
-- ============================================================

-- 1. Select all customers
SELECT * FROM customers;

-- 2. Customer full names using concatenation
SELECT
    customer_id,
    first_name || ' ' || last_name AS full_name
FROM customers;

-- 3. Product names with selling price, cost price and profit per unit
SELECT
    product_name,
    unit_price AS selling_price,
    cost_price,
    (unit_price - cost_price) AS profit_per_unit
FROM products;

-- 4. Unique cities (from customers)
SELECT DISTINCT city
FROM customers;

-- 5. Unique product categories
SELECT DISTINCT category
FROM products;

-- 6. Products sorted by highest selling price
SELECT product_name, category, unit_price
FROM products
ORDER BY unit_price DESC;

-- 7. Customers sorted by signup date (earliest first)
SELECT first_name, last_name, signup_date
FROM customers
ORDER BY signup_date ASC;

-- 8. Orders shown with readable column aliases
SELECT
    order_id   AS "Order No.",
    customer_id AS "Customer ID",
    order_date AS "Date Placed",
    order_status AS "Status",
    delivery_city AS "Delivery City"
FROM orders;
