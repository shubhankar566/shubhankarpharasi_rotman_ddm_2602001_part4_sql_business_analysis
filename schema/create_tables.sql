-- ============================================================
-- Project: E-Commerce Business Analysis
-- Student: Shubhankar Pharasi
-- Student ID: rotman_ddm_2602001
-- Database used: SQLite
--
-- This file creates the normalized schema for the e-commerce
-- database. There are 5 main tables - customers, products,
-- orders, order_items and payments. order_items is the bridge
-- table between orders and products since one order can have
-- many products and one product can show up in many orders.
-- ============================================================

-- Turning this on so SQLite actually enforces the foreign keys
-- (by default SQLite just ignores them otherwise)
PRAGMA foreign_keys = ON;

DROP TABLE IF EXISTS payments;
DROP TABLE IF EXISTS order_items;
DROP TABLE IF EXISTS orders;
DROP TABLE IF EXISTS products;
DROP TABLE IF EXISTS customers;

-- ------------------------------------------------------------
-- customers table
-- ------------------------------------------------------------
CREATE TABLE customers (
    customer_id     INTEGER PRIMARY KEY AUTOINCREMENT,
    first_name      TEXT NOT NULL,
    last_name       TEXT NOT NULL,
    email           TEXT NOT NULL UNIQUE,
    city            TEXT NOT NULL,
    region          TEXT NOT NULL,
    segment         TEXT NOT NULL CHECK (segment IN ('Consumer', 'Corporate', 'Home Office')),
    signup_date     DATE NOT NULL
);

-- ------------------------------------------------------------
-- products table
-- ------------------------------------------------------------
CREATE TABLE products (
    product_id      INTEGER PRIMARY KEY AUTOINCREMENT,
    product_name    TEXT NOT NULL,
    category        TEXT NOT NULL,
    unit_price      DECIMAL(10,2) NOT NULL CHECK (unit_price >= 0),
    cost_price      DECIMAL(10,2) NOT NULL CHECK (cost_price >= 0)
);

-- ------------------------------------------------------------
-- orders table
-- ------------------------------------------------------------
CREATE TABLE orders (
    order_id        INTEGER PRIMARY KEY AUTOINCREMENT,
    customer_id     INTEGER NOT NULL,
    order_date      DATE NOT NULL,
    order_status    TEXT NOT NULL CHECK (order_status IN ('Completed', 'Cancelled', 'Returned', 'Pending')),
    delivery_city   TEXT NOT NULL,
    FOREIGN KEY (customer_id) REFERENCES customers(customer_id)
);

-- ------------------------------------------------------------
-- order_items table (links orders <-> products)
-- ------------------------------------------------------------
CREATE TABLE order_items (
    order_item_id   INTEGER PRIMARY KEY AUTOINCREMENT,
    order_id        INTEGER NOT NULL,
    product_id      INTEGER NOT NULL,
    quantity        INTEGER NOT NULL CHECK (quantity > 0),
    unit_price      DECIMAL(10,2) NOT NULL CHECK (unit_price >= 0),
    FOREIGN KEY (order_id) REFERENCES orders(order_id),
    FOREIGN KEY (product_id) REFERENCES products(product_id)
);

-- ------------------------------------------------------------
-- payments table
-- ------------------------------------------------------------
CREATE TABLE payments (
    payment_id      INTEGER PRIMARY KEY AUTOINCREMENT,
    order_id        INTEGER NOT NULL,
    payment_method  TEXT NOT NULL CHECK (payment_method IN ('Credit Card', 'Debit Card', 'UPI', 'Net Banking', 'Cash on Delivery')),
    payment_status  TEXT NOT NULL CHECK (payment_status IN ('Success', 'Failed', 'Pending')),
    payment_amount  DECIMAL(10,2) NOT NULL CHECK (payment_amount >= 0),
    payment_date    DATE NOT NULL,
    FOREIGN KEY (order_id) REFERENCES orders(order_id)
);
