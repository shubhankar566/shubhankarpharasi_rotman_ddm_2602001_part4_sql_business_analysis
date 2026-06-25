# E-Commerce SQL Business Analysis

**Student Name:** Shubhankar Pharasi
**Student ID:** rotman_ddm_2602001
**Part:** 4 — SQL Business Analysis

---

## 1. Database Overview

This project is a small e-commerce database for this assignment. The idea was to model a typical online store: customers place orders, each order can contain multiple products (order_items), and each order has a payment record attached to it.

**Database system used:** SQLite

I went with SQLite mainly because it doesn't need a server running — the whole database lives in a single `.db` file (or can be built in-memory), so anyone checking this repo can just run the two SQL files with the `sqlite3` command line tool and get the database working in a few seconds.

## 2. Table Descriptions

| Table | Purpose |
|---|---|
| `customers` | Stores customer info — name, email, location, segment, signup date |
| `products` | Catalogue of products with selling price and cost price |
| `orders` | One row per order, linked to a customer, with status and delivery city |
| `order_items` | Line items inside an order — links orders to products, with quantity and price at time of order |
| `payments` | Payment record for each order — method, status, amount, date |

## 3. Relationship Explanation

- One **customer** can place many **orders**
- One **order** can contain many **order_items**, and each order_item points to one **product** (so orders and products are linked through order_items, M:N at the business level)
- One **order** has one **payment** record (1:1 in this dataset, modeled as 1:N to allow for retries in future)

This keeps the design normalized — product price/cost only lives in `products`, customer info only lives in `customers`, and order_items captures the price at the time of sale separately so historical orders aren't affected if a product's price changes later.

## 4. ERD

See `schema/erd.png`

![ERD](schema/erd.png)

## 5. How to Run

Using the `sqlite3` command line tool:

```bash
# create the database and tables
sqlite3 ecommerce.db < schema/create_tables.sql

# load the sample data
sqlite3 ecommerce.db < data/insert_data.sql

# run any query file, for example:
sqlite3 ecommerce.db < queries/03_aggregations.sql
```

If you don't have `sqlite3` installed, it can also be opened with DB Browser for SQLite, or any SQLite-compatible GUI — just run `create_tables.sql` first, then `insert_data.sql`, then open any of the query files.

## 6. Description of Query Files

| File | What it covers |
|---|---|
| `01_basic_select.sql` | Plain SELECTs, concatenation, DISTINCT, ORDER BY, aliases |
| `02_filtering_and_case.sql` | WHERE filters, BETWEEN, LIKE, IN, and CASE statements |
| `03_aggregations.sql` | COUNT, SUM, AVG, GROUP BY, HAVING |
| `04_joins.sql` | INNER and LEFT JOINs across all 5 tables |
| `05_subqueries.sql` | Scalar and correlated subqueries, IN/NOT IN |
| `06_business_insights.sql` | Business-question style queries, each with a comment explaining the question |

## 7. Screenshots

All screenshots are in `outputs/screenshots/`:
- `01_tables_created.png` — confirms all 5 tables exist
- `02_sample_customers.png` — sample of inserted customer rows
- `03_revenue_by_category.png` — aggregation query output
- `04_orders_with_customers.png` — join query output
- `05_revenue_by_segment.png` — business insight output
- `06_customers_no_orders.png` — subquery output

## 8. Business Insights (from running the queries on this dataset)

1. **Consumer segment drives the most revenue.** Across all orders, the Consumer segment generated roughly ₹1.2L in revenue, ahead of Corporate (~₹77K) and Home Office (~₹52K). Even though Corporate customers had the highest average order value, there are simply more Consumer-segment customers placing orders.
2. **North region brings in the most successful payments**, followed by South and West. The East region (only Kolkata in this dataset) lags well behind the other three — this is partly because fewer customers in this dataset are from that region, but it's still worth flagging as a region with growth potential.
3. **Electronics and Furniture are close competitors for gross profit**, both well ahead of Sportswear and Stationery. Stationery items are cheap and high-volume, so they contribute very little profit per unit even when they sell often.
4. **Cancelled orders are spread fairly evenly across cities** rather than concentrated in one place, which suggests cancellations in this dataset are not a city-specific delivery/logistics issue, but more likely tied to individual order/product factors.
5. **Cash on Delivery has the highest payment failure rate** among all payment methods, while Net Banking had zero failures in this dataset. This is a common real-world pattern too — COD orders are more prone to being marked as failed/returned compared to prepaid methods.

## 9. Assumptions Made

- Since no real dataset was provided, all customer names, emails, products, and order history were made up by me for the purpose of meeting the schema and volume requirements.
- I assumed `payment_amount` always equals the sum of that order's `order_items` (quantity × unit_price), even when the order was later cancelled or returned — the payment table reflects what was actually charged at checkout time.
- For the "high value but not ordered recently" business question, I defined recency as: an order is "recent" if it falls within 30 days of the most recent order date present in the whole dataset. Anything older than that counts as not recent. This is documented again as a comment directly above that query in `06_business_insights.sql`.
- `unit_price` in `order_items` is stored separately from `products.unit_price` on purpose — it represents the price at the time the order was placed, in case product prices change later.
- One product (`USB-C Hub`) was deliberately given a selling price lower than its cost price, to have at least one row satisfy the "selling price less than cost price" filtering requirement.
