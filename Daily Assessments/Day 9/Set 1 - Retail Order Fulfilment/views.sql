-- Day 9 Set 1: Retail order fulfilment schema, seed data, and views

IF DB_ID(N'Day9RetailFulfilmentDB') IS NULL
    CREATE DATABASE Day9RetailFulfilmentDB;
GO

USE Day9RetailFulfilmentDB;
GO

DROP VIEW IF EXISTS dbo.vw_active_orders_checked;
DROP VIEW IF EXISTS dbo.vw_low_stock;
DROP VIEW IF EXISTS dbo.vw_order_summary;
DROP TABLE IF EXISTS dbo.follow_ups;
DROP TABLE IF EXISTS dbo.order_items;
DROP TABLE IF EXISTS dbo.orders;
DROP TABLE IF EXISTS dbo.products;
DROP TABLE IF EXISTS dbo.customers;
GO

CREATE TABLE dbo.customers (
    customer_id INT IDENTITY(1,1) PRIMARY KEY,
    full_name   NVARCHAR(100) NOT NULL,
    email       NVARCHAR(120) NOT NULL UNIQUE,
    city        NVARCHAR(60)  NOT NULL
);

CREATE TABLE dbo.products (
    product_id    INT IDENTITY(1,1) PRIMARY KEY,
    product_name  NVARCHAR(120) NOT NULL,
    category      NVARCHAR(60)  NOT NULL,
    unit_price    DECIMAL(10,2) NOT NULL CHECK (unit_price > 0),
    cost_price    DECIMAL(10,2) NOT NULL CHECK (cost_price >= 0),
    supplier_name NVARCHAR(100) NOT NULL,
    stock_qty     INT NOT NULL CHECK (stock_qty >= 0),
    reorder_level INT NOT NULL CHECK (reorder_level >= 0)
);

CREATE TABLE dbo.orders (
    order_id    INT IDENTITY(1,1) PRIMARY KEY,
    customer_id INT NOT NULL REFERENCES dbo.customers(customer_id),
    order_date  DATE NOT NULL,
    status      VARCHAR(20) NOT NULL
        CHECK (status IN ('Pending', 'Processing', 'Shipped', 'Delivered', 'Cancelled')),
    notes       NVARCHAR(200) NULL
);

CREATE TABLE dbo.order_items (
    item_id    INT IDENTITY(1,1) PRIMARY KEY,
    order_id   INT NOT NULL REFERENCES dbo.orders(order_id),
    product_id INT NOT NULL REFERENCES dbo.products(product_id),
    qty        INT NOT NULL CHECK (qty > 0),
    unit_price DECIMAL(10,2) NOT NULL CHECK (unit_price > 0)
);

CREATE TABLE dbo.follow_ups (
    follow_up_id  INT IDENTITY(1,1) PRIMARY KEY,
    order_id      INT NOT NULL REFERENCES dbo.orders(order_id),
    reason        NVARCHAR(200) NOT NULL,
    source_method VARCHAR(20) NOT NULL,
    created_at    DATETIME2 NOT NULL DEFAULT SYSDATETIME()
);
GO

INSERT INTO dbo.customers (full_name, email, city) VALUES
    (N'Arun Kumar',    N'arun.kumar@example.com',    N'Chennai'),
    (N'Divya Nair',    N'divya.nair@example.com',    N'Kochi'),
    (N'Karthik Rao',   N'karthik.rao@example.com',   N'Bengaluru'),
    (N'Meera Iyer',    N'meera.iyer@example.com',    N'Coimbatore'),
    (N'Vikram Menon',  N'vikram.menon@example.com',  N'Hyderabad'),
    (N'Priya Subram',  N'priya.subram@example.com',  N'Madurai');

INSERT INTO dbo.products (product_name, category, unit_price, cost_price, supplier_name, stock_qty, reorder_level) VALUES
    (N'Wireless Mouse',       N'Accessories',  850.00,   420.00, N'Apex Peripherals',     45, 15),
    (N'Mechanical Keyboard',  N'Accessories', 3200.00,  1850.00, N'KeyCraft India',        8, 10),
    (N'USB-C Docking Hub',    N'Connectivity', 2400.00, 1400.00, N'Orbit Tech Supplies',   5, 12),
    (N'27-inch IPS Monitor',  N'Displays',   14500.00, 10800.00, N'VisionGrid Pvt Ltd',   18,  8),
    (N'Laptop Stand',         N'Accessories', 1200.00,   580.00, N'ErgoDesk Exports',      3, 10),
    (N'Noise-Cancel Headset', N'Audio',       4900.00,  2950.00, N'SoundWave Traders',    22, 10),
    (N'Webcam Full HD',       N'Video',       2100.00,  1180.00, N'Orbit Tech Supplies',   9, 10);

-- Relative dates ensure pending > 3 days rows always exist when tests run.
DECLARE @Today DATE = CAST(GETDATE() AS DATE);

INSERT INTO dbo.orders (customer_id, order_date, status, notes) VALUES
    (1, DATEADD(DAY, -10, @Today), 'Pending',    N'Awaiting packing confirmation'),
    (2, DATEADD(DAY,  -7, @Today), 'Pending',    N'Stock check pending'),
    (3, DATEADD(DAY,  -5, @Today), 'Pending',    N'Address verification requested'),
    (4, DATEADD(DAY,  -4, @Today), 'Pending',    N'Bulk order awaiting dispatch'),
    (5, DATEADD(DAY,  -1, @Today), 'Pending',    N'Fresh order placed yesterday'),
    (1, DATEADD(DAY,  -6, @Today), 'Processing', N'Picked in warehouse'),
    (6, DATEADD(DAY,  -3, @Today), 'Shipped',    N'Dispatched via courier'),
    (2, DATEADD(DAY, -14, @Today), 'Delivered',  N'Signed by recipient'),
    (3, DATEADD(DAY, -18, @Today), 'Delivered',  N'Completed on time'),
    (5, DATEADD(DAY,  -9, @Today), 'Cancelled',  N'Cancelled by customer');

INSERT INTO dbo.order_items (order_id, product_id, qty, unit_price) VALUES
    (1, 1, 2,   850.00),
    (1, 2, 1,  3200.00),
    (2, 3, 2,  2400.00),
    (3, 4, 1, 14500.00),
    (4, 5, 3,  1200.00),
    (4, 6, 1,  4900.00),
    (5, 1, 1,   850.00),
    (6, 7, 2,  2100.00),
    (7, 6, 1,  4900.00),
    (8, 4, 1, 14500.00),
    (9, 2, 1,  3200.00),
    (10, 5, 1, 1200.00);
GO

-- Hides internal supplier cost and vendor name from reporting consumers.
CREATE OR ALTER VIEW dbo.vw_order_summary AS
SELECT
    o.order_id,
    o.order_date,
    o.status,
    c.customer_id,
    c.full_name AS customer_name,
    c.city,
    p.product_name,
    p.category,
    oi.qty,
    oi.unit_price,
    CAST(oi.qty * oi.unit_price AS DECIMAL(12,2)) AS line_total
FROM dbo.orders o
JOIN dbo.customers c    ON c.customer_id = o.customer_id
JOIN dbo.order_items oi ON oi.order_id   = o.order_id
JOIN dbo.products p     ON p.product_id  = oi.product_id;
GO

CREATE OR ALTER VIEW dbo.vw_low_stock AS
SELECT
    product_id,
    product_name,
    category,
    stock_qty,
    reorder_level,
    reorder_level - stock_qty AS units_short,
    unit_price
FROM dbo.products
WHERE stock_qty <= reorder_level;
GO

CREATE OR ALTER VIEW dbo.vw_active_orders_checked AS
SELECT
    order_id,
    customer_id,
    order_date,
    status,
    notes
FROM dbo.orders
WHERE status IN ('Pending', 'Processing')
WITH CHECK OPTION;
GO

PRINT '--- vw_order_summary (sample) ---';
SELECT TOP 8 * FROM dbo.vw_order_summary ORDER BY order_id, product_name;

PRINT '--- vw_low_stock ---';
SELECT * FROM dbo.vw_low_stock ORDER BY units_short DESC;

PRINT '--- vw_active_orders_checked ---';
SELECT * FROM dbo.vw_active_orders_checked ORDER BY order_id;

-- Demonstrate WITH CHECK OPTION blocking invalid UPDATE and INSERT.
PRINT '--- Testing WITH CHECK OPTION ---';
BEGIN TRY
    UPDATE dbo.vw_active_orders_checked
    SET status = 'Cancelled'
    WHERE order_id = 5;
END TRY
BEGIN CATCH
    PRINT 'Expected UPDATE failure: ' + ERROR_MESSAGE();
END CATCH;

BEGIN TRY
    INSERT INTO dbo.vw_active_orders_checked (customer_id, order_date, status, notes)
    VALUES (1, CAST(GETDATE() AS DATE), 'Delivered', N'Should fail check option');
END TRY
BEGIN CATCH
    PRINT 'Expected INSERT failure: ' + ERROR_MESSAGE();
END CATCH;

-- Passing UPDATE stays inside Pending/Processing (use order 5 so >3 day Pending rows remain intact).
UPDATE dbo.vw_active_orders_checked
SET status = 'Processing', notes = N'Moved to processing via checked view'
WHERE order_id = 5;

SELECT order_id, status, notes FROM dbo.vw_active_orders_checked WHERE order_id = 5;
GO
