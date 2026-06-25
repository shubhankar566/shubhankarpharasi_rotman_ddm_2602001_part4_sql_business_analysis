-- ============================================================
-- 05_subqueries.sql
-- Student: Shubhankar Pharasi (rotman_ddm_2602001)
-- Subqueries (scalar, correlated, IN, NOT IN)
-- ============================================================

-- 1. Customers whose total spend is above the average customer spend
SELECT
    c.customer_id,
    c.first_name || ' ' || c.last_name AS customer_name,
    SUM(oi.quantity * oi.unit_price) AS total_spend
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
);

-- 2. Products priced above the average product price
SELECT product_name, unit_price
FROM products
WHERE unit_price > (SELECT AVG(unit_price) FROM products);

-- 3. Orders with value above the average order value
SELECT order_id, order_total
FROM (
    SELECT order_id, SUM(quantity * unit_price) AS order_total
    FROM order_items
    GROUP BY order_id
)
WHERE order_total > (
    SELECT AVG(order_total) FROM (
        SELECT SUM(quantity * unit_price) AS order_total
        FROM order_items
        GROUP BY order_id
    )
);

-- 4. Customers who placed at least one completed order
SELECT DISTINCT c.customer_id, c.first_name, c.last_name
FROM customers c
WHERE c.customer_id IN (
    SELECT o.customer_id FROM orders o WHERE o.order_status = 'Completed'
);

-- 5. Customers who never placed an order
SELECT customer_id, first_name, last_name
FROM customers
WHERE customer_id NOT IN (
    SELECT customer_id FROM orders
);

-- 6. Product categories with revenue above the average category revenue
SELECT category, category_revenue
FROM (
    SELECT p.category, SUM(oi.quantity * oi.unit_price) AS category_revenue
    FROM order_items oi
    JOIN products p ON oi.product_id = p.product_id
    GROUP BY p.category
)
WHERE category_revenue > (
    SELECT AVG(category_revenue) FROM (
        SELECT p2.category, SUM(oi2.quantity * oi2.unit_price) AS category_revenue
        FROM order_items oi2
        JOIN products p2 ON oi2.product_id = p2.product_id
        GROUP BY p2.category
    )
);

-- 7. Products that generated revenue above the average product revenue
SELECT product_name, product_revenue
FROM (
    SELECT p.product_name, SUM(oi.quantity * oi.unit_price) AS product_revenue
    FROM order_items oi
    JOIN products p ON oi.product_id = p.product_id
    GROUP BY p.product_name
)
WHERE product_revenue > (
    SELECT AVG(product_revenue) FROM (
        SELECT SUM(oi2.quantity * oi2.unit_price) AS product_revenue
        FROM order_items oi2
        GROUP BY oi2.product_id
    )
);

-- 8. Orders that contain more than one product (more than one distinct product_id)
SELECT order_id
FROM order_items
GROUP BY order_id
HAVING COUNT(DISTINCT product_id) > 1;

-- 9. Customers who purchased from more than one category
SELECT customer_id
FROM (
    SELECT o.customer_id, p.category
    FROM orders o
    JOIN order_items oi ON o.order_id = oi.order_id
    JOIN products p ON oi.product_id = p.product_id
    GROUP BY o.customer_id, p.category
)
GROUP BY customer_id
HAVING COUNT(category) > 1;

-- 10. Cities whose revenue is above the average city revenue
SELECT delivery_city, city_revenue
FROM (
    SELECT o.delivery_city, SUM(oi.quantity * oi.unit_price) AS city_revenue
    FROM orders o
    JOIN order_items oi ON o.order_id = oi.order_id
    GROUP BY o.delivery_city
)
WHERE city_revenue > (
    SELECT AVG(city_revenue) FROM (
        SELECT SUM(oi2.quantity * oi2.unit_price) AS city_revenue
        FROM orders o2
        JOIN order_items oi2 ON o2.order_id = oi2.order_id
        GROUP BY o2.delivery_city
    )
);
