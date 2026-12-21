/* ============================================================================
   Day 6 - Set 1: Retail Sales Reporting
   Target Engine: Microsoft SQL Server 2025 (T-SQL)
   Script: reports.sql
   Purpose: Self-contained schema, seed data, 8 reporting queries, formatted
            customer-friendly output (UPPER, CONCAT, DATEDIFF, FORMAT, ROUND),
            and NULL behaviour demonstration (COUNT(*), COUNT(col), AVG).
   Reference Date: @AsOfDate = '2026-10-14' (replace with CAST(SYSUTCDATETIME() AS DATE) for live runs)
   ============================================================================ */

IF DB_ID(N'RetailSalesReportDB') IS NULL
BEGIN
    CREATE DATABASE RetailSalesReportDB;
END;
GO

USE RetailSalesReportDB;
GO

DROP TABLE IF EXISTS dbo.payments;
DROP TABLE IF EXISTS dbo.order_items;
DROP TABLE IF EXISTS dbo.orders;
DROP TABLE IF EXISTS dbo.products;
DROP TABLE IF EXISTS dbo.customers;
GO

CREATE TABLE dbo.customers (
    customer_id     INT             PRIMARY KEY,
    full_name       NVARCHAR(100)   NOT NULL,
    city            NVARCHAR(60)    NOT NULL,
    joined_date     DATE            NOT NULL,
    loyalty_points  INT             NULL  /* Intentionally nullable for NULL demo */
);

CREATE TABLE dbo.products (
    product_id      INT             PRIMARY KEY,
    product_name    NVARCHAR(120)   NOT NULL,
    category        NVARCHAR(50)    NOT NULL,
    unit_price      DECIMAL(10, 2)  NOT NULL CHECK (unit_price >= 0)
);

CREATE TABLE dbo.orders (
    order_id        INT             PRIMARY KEY,
    customer_id     INT             NOT NULL REFERENCES dbo.customers (customer_id),
    order_date      DATE            NOT NULL,
    order_status    VARCHAR(20)     NOT NULL
);

CREATE TABLE dbo.order_items (
    order_item_id   INT             PRIMARY KEY,
    order_id        INT             NOT NULL REFERENCES dbo.orders (order_id),
    product_id      INT             NOT NULL REFERENCES dbo.products (product_id),
    quantity        INT             NOT NULL CHECK (quantity > 0),
    unit_price      DECIMAL(10, 2)  NOT NULL CHECK (unit_price >= 0)
);

CREATE TABLE dbo.payments (
    payment_id      INT             PRIMARY KEY,
    order_id        INT             NOT NULL UNIQUE REFERENCES dbo.orders (order_id),
    payment_date    DATE            NOT NULL,
    payment_method  VARCHAR(20)     NOT NULL,
    paid_amount     DECIMAL(12, 2)  NOT NULL CHECK (paid_amount >= 0)
);
GO

/* Seed Customers (8 rows; customer 8 has no orders; customers 6 & 8 have NULL loyalty_points) */
INSERT INTO dbo.customers (customer_id, full_name, city, joined_date, loyalty_points) VALUES
    (1, N'Arjun Menon',      N'Chennai',   '2025-03-10', 1200),
    (2, N'Priya Nair',       N'Bengaluru', '2025-06-15',  800),
    (3, N'Karthik Iyer',     N'Chennai',   '2025-09-20',  600),
    (4, N'Rohan Kulkarni',   N'Mumbai',    '2026-01-08',  400),
    (5, N'Divya Sharma',     N'Bengaluru', '2026-02-14',  500),
    (6, N'Amit Verma',       N'Mumbai',    '2026-04-01', NULL),
    (7, N'Meera Patel',      N'Hyderabad', '2026-05-22',  100),
    (8, N'Sneha Reddy',      N'Hyderabad', '2026-08-30', NULL);

/* Seed Products (7 rows across 4 categories) */
INSERT INTO dbo.products (product_id, product_name, category, unit_price) VALUES
    (101, N'Noise-Cancelling Headphones', N'Electronics', 4000.00),
    (102, N'USB-C Fast Charger 65W',      N'Accessories', 1500.00),
    (103, N'Mechanical Keyboard',         N'Electronics', 3500.00),
    (104, N'Electric Kettle 1.5L',        N'Appliances',  1800.00),
    (105, N'Cotton Polo T-Shirt',         N'Apparel',      800.00),
    (106, N'Smart Fitness Band',          N'Electronics', 2500.00),
    (107, N'Laptop Sleeve 15-inch',       N'Accessories', 1000.00);

/* Seed Orders (14 rows across Jul-Oct 2026; orders 1009 & 1014 have NO payment) */
INSERT INTO dbo.orders (order_id, customer_id, order_date, order_status) VALUES
    (1001, 1, '2026-07-05', 'Completed'),
    (1002, 2, '2026-07-12', 'Completed'),
    (1003, 1, '2026-07-20', 'Completed'),
    (1004, 3, '2026-08-03', 'Completed'),
    (1005, 2, '2026-08-10', 'Completed'),
    (1006, 4, '2026-08-10', 'Completed'),
    (1007, 1, '2026-08-18', 'Completed'),
    (1008, 5, '2026-09-02', 'Completed'),
    (1009, 2, '2026-09-09', 'PendingPayment'),
    (1010, 3, '2026-09-15', 'Completed'),
    (1011, 6, '2026-09-22', 'Completed'),
    (1012, 1, '2026-10-01', 'Completed'),
    (1013, 2, '2026-10-04', 'Completed'),
    (1014, 7, '2026-10-10', 'PendingPayment');

/* Seed Order Items (20 rows) */
INSERT INTO dbo.order_items (order_item_id, order_id, product_id, quantity, unit_price) VALUES
    ( 1, 1001, 101, 1, 4000.00),
    ( 2, 1001, 102, 2, 1500.00),
    ( 3, 1002, 103, 1, 3500.00),
    ( 4, 1003, 104, 1, 1800.00),
    ( 5, 1003, 105, 2,  800.00),
    ( 6, 1004, 101, 1, 4000.00),
    ( 7, 1004, 107, 1, 1000.00),
    ( 8, 1005, 106, 2, 2500.00),
    ( 9, 1006, 103, 2, 3500.00),
    (10, 1006, 102, 1, 1500.00),
    (11, 1007, 106, 1, 2500.00),
    (12, 1008, 104, 2, 1800.00),
    (13, 1009, 101, 1, 4000.00),
    (14, 1010, 105, 3,  800.00),
    (15, 1011, 103, 1, 3500.00),
    (16, 1011, 107, 2, 1000.00),
    (17, 1012, 101, 1, 4000.00),
    (18, 1012, 102, 1, 1500.00),
    (19, 1013, 104, 1, 1800.00),
    (20, 1014, 105, 2,  800.00);

/* Seed Payments (12 rows; orders 1009 & 1014 intentionally unpaid) */
INSERT INTO dbo.payments (payment_id, order_id, payment_date, payment_method, paid_amount) VALUES
    (501, 1001, '2026-07-05', 'UPI',         7000.00),
    (502, 1002, '2026-07-12', 'Card',        3500.00),
    (503, 1003, '2026-07-20', 'UPI',         3400.00),
    (504, 1004, '2026-08-03', 'NetBanking',  5000.00),
    (505, 1005, '2026-08-10', 'Card',        5000.00),
    (506, 1006, '2026-08-10', 'Card',        8500.00),
    (507, 1007, '2026-08-18', 'UPI',         2500.00),
    (508, 1008, '2026-09-02', 'UPI',         3600.00),
    (509, 1010, '2026-09-15', 'Card',        2400.00),
    (510, 1011, '2026-09-22', 'NetBanking',  5500.00),
    (511, 1012, '2026-10-01', 'UPI',         5500.00),
    (512, 1013, '2026-10-04', 'Card',        1800.00);
GO

/* ============================================================================
   1. Top-5 products by revenue (completed/paid orders)
   ============================================================================ */
SELECT TOP (5)
    p.product_id,
    p.product_name,
    p.category,
    SUM(oi.quantity) AS units_sold,
    SUM(oi.quantity * oi.unit_price) AS revenue
FROM dbo.order_items AS oi
INNER JOIN dbo.orders AS o   ON o.order_id = oi.order_id
INNER JOIN dbo.payments AS py ON py.order_id = o.order_id
INNER JOIN dbo.products AS p ON p.product_id = oi.product_id
GROUP BY p.product_id, p.product_name, p.category
ORDER BY revenue DESC, p.product_id ASC;

/* ============================================================================
   2. Month-wise sales (paid orders)
   ============================================================================ */
SELECT
    FORMAT(o.order_date, 'yyyy-MM') AS sales_month,
    COUNT(DISTINCT o.order_id) AS paid_orders,
    SUM(oi.quantity * oi.unit_price) AS total_sales
FROM dbo.orders AS o
INNER JOIN dbo.payments AS py ON py.order_id = o.order_id
INNER JOIN dbo.order_items AS oi ON oi.order_id = o.order_id
GROUP BY FORMAT(o.order_date, 'yyyy-MM')
ORDER BY sales_month ASC;

/* ============================================================================
   3. Customers with more than three orders (HAVING)
   ============================================================================ */
SELECT
    c.customer_id,
    c.full_name,
    c.city,
    COUNT(o.order_id) AS order_count
FROM dbo.customers AS c
INNER JOIN dbo.orders AS o ON o.customer_id = c.customer_id
GROUP BY c.customer_id, c.full_name, c.city
HAVING COUNT(o.order_id) > 3
ORDER BY order_count DESC, c.customer_id ASC;

/* ============================================================================
   4. Average basket value per city (paid orders)
   ============================================================================ */
WITH OrderTotals AS (
    SELECT
        o.order_id,
        c.city,
        SUM(oi.quantity * oi.unit_price) AS order_value
    FROM dbo.orders AS o
    INNER JOIN dbo.payments AS py ON py.order_id = o.order_id
    INNER JOIN dbo.customers AS c ON c.customer_id = o.customer_id
    INNER JOIN dbo.order_items AS oi ON oi.order_id = o.order_id
    GROUP BY o.order_id, c.city
)
SELECT
    city,
    COUNT(*) AS paid_orders,
    ROUND(AVG(order_value), 2) AS avg_basket_value
FROM OrderTotals
GROUP BY city
ORDER BY avg_basket_value DESC;

/* ============================================================================
   5. Orders without payment (LEFT JOIN)
   ============================================================================ */
SELECT
    o.order_id,
    c.full_name AS customer_name,
    o.order_date,
    o.order_status,
    SUM(oi.quantity * oi.unit_price) AS order_amount
FROM dbo.orders AS o
INNER JOIN dbo.customers AS c ON c.customer_id = o.customer_id
INNER JOIN dbo.order_items AS oi ON oi.order_id = o.order_id
LEFT JOIN dbo.payments AS py ON py.order_id = o.order_id
WHERE py.payment_id IS NULL
GROUP BY o.order_id, c.full_name, o.order_date, o.order_status
ORDER BY o.order_date ASC;

/* ============================================================================
   6. Customers with no orders
   ============================================================================ */
SELECT
    c.customer_id,
    c.full_name,
    c.city,
    c.joined_date
FROM dbo.customers AS c
LEFT JOIN dbo.orders AS o ON o.customer_id = c.customer_id
WHERE o.order_id IS NULL
ORDER BY c.customer_id ASC;

/* ============================================================================
   7. Product-category revenue share (paid orders)
   ============================================================================ */
SELECT
    p.category,
    SUM(oi.quantity * oi.unit_price) AS category_revenue,
    ROUND(
        100.0 * SUM(oi.quantity * oi.unit_price)
        / SUM(SUM(oi.quantity * oi.unit_price)) OVER (),
        2
    ) AS revenue_share_pct
FROM dbo.order_items AS oi
INNER JOIN dbo.orders AS o   ON o.order_id = oi.order_id
INNER JOIN dbo.payments AS py ON py.order_id = o.order_id
INNER JOIN dbo.products AS p ON p.product_id = oi.product_id
GROUP BY p.category
ORDER BY category_revenue DESC;

/* ============================================================================
   8. Day with the highest sales (paid orders)
   ============================================================================ */
SELECT TOP (1) WITH TIES
    o.order_date,
    COUNT(DISTINCT o.order_id) AS orders_count,
    SUM(oi.quantity * oi.unit_price) AS daily_sales
FROM dbo.orders AS o
INNER JOIN dbo.payments AS py ON py.order_id = o.order_id
INNER JOIN dbo.order_items AS oi ON oi.order_id = o.order_id
GROUP BY o.order_date
ORDER BY daily_sales DESC;

/* ============================================================================
   9. Customer-friendly summary using UPPER, CONCAT, DATEDIFF, FORMAT, ROUND
   ============================================================================ */
DECLARE @AsOfDate DATE = '2026-10-14';

SELECT
    UPPER(c.full_name) AS customer_name_upper,
    CONCAT(UPPER(LEFT(c.city, 3)), N' - ', c.full_name) AS display_label,
    DATEDIFF(DAY, c.joined_date, @AsOfDate) AS days_since_joined,
    FORMAT(MAX(o.order_date), 'dd MMM yyyy') AS last_order_formatted,
    ROUND(SUM(oi.quantity * oi.unit_price), 2) AS total_spend
FROM dbo.customers AS c
INNER JOIN dbo.orders AS o ON o.customer_id = c.customer_id
INNER JOIN dbo.payments AS py ON py.order_id = o.order_id
INNER JOIN dbo.order_items AS oi ON oi.order_id = o.order_id
GROUP BY c.customer_id, c.full_name, c.city, c.joined_date
ORDER BY total_spend DESC;

/* ============================================================================
   10. NULL Behaviour Demo: COUNT(*), COUNT(col), and AVG
       Customers 6 (Amit Verma) and 8 (Sneha Reddy) have NULL loyalty_points.
   ============================================================================ */
SELECT
    COUNT(*) AS total_customers,
    COUNT(loyalty_points) AS non_null_loyalty_count,
    SUM(loyalty_points) AS sum_loyalty_points,
    ROUND(AVG(CAST(loyalty_points AS DECIMAL(10, 2))), 2) AS avg_ignoring_nulls,
    ROUND(AVG(CAST(COALESCE(loyalty_points, 0) AS DECIMAL(10, 2))), 2) AS avg_treating_null_as_zero
FROM dbo.customers;
GO
