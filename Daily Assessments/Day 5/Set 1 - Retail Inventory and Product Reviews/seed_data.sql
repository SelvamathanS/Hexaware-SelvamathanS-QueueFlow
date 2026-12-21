/* ============================================================================
   Day 5 - Set 1: Retail Inventory and Product Reviews
   Target Engine: Microsoft SQL Server 2025 (T-SQL)
   Script: seed_data.sql
   Purpose: Seeds >= 10 rows per table, demonstrates 4 deliberately failing
            INSERTs inside TRY...CATCH, updates a supplier phone number, and
            deletes discontinued SKUs with SELECT before and after.
   ============================================================================ */

USE RetailInventoryDB;
GO

/* ----------------------------------------------------------------------------
   1. Seed Categories (10 rows)
   ---------------------------------------------------------------------------- */
INSERT INTO dbo.Categories (category_name, description) VALUES
    (N'Electronics',      N'Consumer gadgets, audio, and smart devices'),
    (N'Home Appliances',  N'Kitchen and household electrical appliances'),
    (N'Stationery',       N'Office paper, pens, and desk supplies'),
    (N'Furniture',        N'Ergonomic chairs, desks, and storage'),
    (N'Apparel',          N'Everyday clothing and activewear'),
    (N'Footwear',         N'Running, casual, and formal shoes'),
    (N'Groceries',        N'Packaged staples, snacks, and beverages'),
    (N'Personal Care',    N'Skincare, grooming, and hygiene products'),
    (N'Sports & Fitness', N'Exercise gear, mats, and accessories'),
    (N'Books',            N'Technical manuals, fiction, and study guides');
GO

/* ----------------------------------------------------------------------------
   2. Seed Suppliers (10 rows)
   ---------------------------------------------------------------------------- */
INSERT INTO dbo.Suppliers (supplier_name, supplier_phone, contact_email, city) VALUES
    (N'VoltEdge Distributors',  '+91-44-28101001', N'orders@voltedge.example',      N'Chennai'),
    (N'Deccan HomeTech',        '+91-80-41102002', N'supply@deccanhometech.example', N'Bengaluru'),
    (N'PaperCraft India',       '+91-22-26503003', N'sales@papercraft.example',      N'Mumbai'),
    (N'ErgoCraft Furnishings',  '+91-40-23104004', N'b2b@ergocraft.example',         N'Hyderabad'),
    (N'Kaveri Textiles',        '+91-422-2405005', N'trade@kaveritextiles.example',  N'Coimbatore'),
    (N'StrideWell Footwear',    '+91-11-45106006', N'dispatch@stridewell.example',   N'New Delhi'),
    (N'HarvestBasket Foods',    '+91-20-25607007', N'supply@harvestbasket.example',  N'Pune'),
    (N'PureLeaf Essentials',    '+91-33-22808008', N'hello@pureleaf.example',        N'Kolkata'),
    (N'PeakForm Athletics',     '+91-79-26409009', N'ops@peakform.example',          N'Ahmedabad'),
    (N'ScholarPress Books',     '+91-44-24310010', N'orders@scholarpress.example',   N'Chennai');
GO

/* ----------------------------------------------------------------------------
   3. Seed Warehouses (10 rows)
   ---------------------------------------------------------------------------- */
INSERT INTO dbo.Warehouses (warehouse_code, warehouse_name, city, capacity_units) VALUES
    ('WH-CHN-01', N'Chennai Guindy Hub',       N'Chennai',    15000),
    ('WH-BLR-01', N'Bengaluru Whitefield Hub', N'Bengaluru',  20000),
    ('WH-MUM-01', N'Mumbai Bhiwandi Hub',      N'Mumbai',     25000),
    ('WH-HYD-01', N'Hyderabad Shamshabad Hub', N'Hyderabad',  18000),
    ('WH-DEL-01', N'Delhi NCR Kundli Hub',     N'New Delhi',  22000),
    ('WH-PUN-01', N'Pune Chakan Hub',          N'Pune',       14000),
    ('WH-KOL-01', N'Kolkata Howrah Hub',       N'Kolkata',    16000),
    ('WH-AHM-01', N'Ahmedabad Sanand Hub',     N'Ahmedabad',  13000),
    ('WH-CBE-01', N'Coimbatore Sulur Depot',   N'Coimbatore',  9000),
    ('WH-KOC-01', N'Kochi Kalamassery Depot',  N'Kochi',       8500);
GO

/* ----------------------------------------------------------------------------
   4. Seed Products (12 rows, including 2 discontinued SKUs)
   ---------------------------------------------------------------------------- */
INSERT INTO dbo.Products (sku, product_name, category_id, supplier_id, unit_price, is_discontinued) VALUES
    ('SKU-EL-101', N'Wireless Noise-Cancelling Headphones', 1, 1, 4999.00, 0),
    ('SKU-EL-102', N'USB-C 65W Fast Charger',               1, 1, 1899.00, 0),
    ('SKU-HA-201', N'Electric Kettle 1.5L Steel',           2, 2, 1499.00, 0),
    ('SKU-ST-301', N'A4 Copier Paper 500 Sheets',           3, 3,  349.00, 0),
    ('SKU-FU-401', N'Mesh Ergonomic Office Chair',          4, 4, 8999.00, 0),
    ('SKU-AP-501', N'Cotton Polo T-Shirt (Navy)',           5, 5,  799.00, 0),
    ('SKU-FW-601', N'Breathable Running Shoes',             6, 6, 3299.00, 0),
    ('SKU-GR-701', N'Cold-Pressed Groundnut Oil 1L',        7, 7,  380.00, 0),
    ('SKU-PC-801', N'Aloe & Tea Tree Face Wash 150ml',      8, 8,  299.00, 0),
    ('SKU-SF-901', N'Anti-Slip TPE Yoga Mat 6mm',           9, 9,  999.00, 0),
    ('SKU-BK-1001', N'SQL Server 2025 Internals Handbook', 10, 10, 1299.00, 1), /* discontinued */
    ('SKU-EL-199', N'Legacy Micro-USB Travel Cable',        1, 1,  199.00, 1);  /* discontinued */
GO

/* ----------------------------------------------------------------------------
   5. Seed Inventory (14 rows)
   ---------------------------------------------------------------------------- */
INSERT INTO dbo.Inventory (warehouse_id, sku, quantity, reorder_level) VALUES
    (1, 'SKU-EL-101',  120, 25),
    (2, 'SKU-EL-101',   85, 20),
    (1, 'SKU-EL-102',  240, 40),
    (3, 'SKU-HA-201',   60, 15),
    (4, 'SKU-ST-301',  500, 100),
    (2, 'SKU-FU-401',   30, 10),
    (5, 'SKU-AP-501',  180, 35),
    (6, 'SKU-FW-601',   75, 20),
    (7, 'SKU-GR-701',  310, 60),
    (8, 'SKU-PC-801',  215, 40),
    (9, 'SKU-SF-901',   95, 20),
    (10, 'SKU-EL-102',  50, 15),
    (1, 'SKU-BK-1001',   0, 0),  /* discontinued stock depleted */
    (3, 'SKU-EL-199',    0, 0);  /* discontinued stock depleted */
GO

/* ----------------------------------------------------------------------------
   6. Four Deliberately Failing INSERT Statements (wrapped in TRY...CATCH)
   ---------------------------------------------------------------------------- */

/* Failure 1: Duplicate primary key on Products (SKU-EL-101 already exists) */
BEGIN TRY
    INSERT INTO dbo.Products (sku, product_name, category_id, supplier_id, unit_price)
    VALUES ('SKU-EL-101', N'Duplicate Headphones Entry', 1, 1, 4999.00);
END TRY
BEGIN CATCH
    PRINT 'Expected Failure 1 (Duplicate PK) - Error '
        + CAST(ERROR_NUMBER() AS VARCHAR(10)) + ': ' + ERROR_MESSAGE();
END CATCH;
GO

/* Failure 2: Missing parent foreign key (supplier_id = 999 does not exist) */
BEGIN TRY
    INSERT INTO dbo.Products (sku, product_name, category_id, supplier_id, unit_price)
    VALUES ('SKU-BAD-01', N'Orphan Supplier Product', 1, 999, 599.00);
END TRY
BEGIN CATCH
    PRINT 'Expected Failure 2 (Missing Parent FK) - Error '
        + CAST(ERROR_NUMBER() AS VARCHAR(10)) + ': ' + ERROR_MESSAGE();
END CATCH;
GO

/* Failure 3: Negative quantity violates CK_Inventory_Quantity_NonNegative */
BEGIN TRY
    INSERT INTO dbo.Inventory (warehouse_id, sku, quantity, reorder_level)
    VALUES (4, 'SKU-EL-101', -15, 10);
END TRY
BEGIN CATCH
    PRINT 'Expected Failure 3 (Negative Quantity CHECK) - Error '
        + CAST(ERROR_NUMBER() AS VARCHAR(10)) + ': ' + ERROR_MESSAGE();
END CATCH;
GO

/* Failure 4: NULL in mandatory NOT NULL column (product_name) */
BEGIN TRY
    INSERT INTO dbo.Products (sku, product_name, category_id, supplier_id, unit_price)
    VALUES ('SKU-NULL-01', NULL, 1, 1, 250.00);
END TRY
BEGIN CATCH
    PRINT 'Expected Failure 4 (NULL in NOT NULL column) - Error '
        + CAST(ERROR_NUMBER() AS VARCHAR(10)) + ': ' + ERROR_MESSAGE();
END CATCH;
GO

/* ----------------------------------------------------------------------------
   7. UPDATE Demo: Correct supplier phone number (SELECT before and after)
   ---------------------------------------------------------------------------- */
SELECT supplier_id, supplier_name, supplier_phone
FROM dbo.Suppliers
WHERE supplier_name = N'VoltEdge Distributors';

UPDATE dbo.Suppliers
SET supplier_phone = '+91-44-28109999'
WHERE supplier_name = N'VoltEdge Distributors';

SELECT supplier_id, supplier_name, supplier_phone
FROM dbo.Suppliers
WHERE supplier_name = N'VoltEdge Distributors';
GO

/* ----------------------------------------------------------------------------
   8. DELETE Demo: Remove discontinued SKUs (SELECT before and after)
      ON DELETE CASCADE on Inventory removes the corresponding 0-qty stock rows.
   ---------------------------------------------------------------------------- */
SELECT p.sku, p.product_name, p.is_discontinued, i.warehouse_id, i.quantity
FROM dbo.Products AS p
LEFT JOIN dbo.Inventory AS i ON i.sku = p.sku
WHERE p.is_discontinued = 1;

DELETE FROM dbo.Products
WHERE is_discontinued = 1;

SELECT sku, product_name, is_discontinued
FROM dbo.Products
WHERE is_discontinued = 1;

SELECT COUNT(*) AS remaining_products FROM dbo.Products;
SELECT COUNT(*) AS remaining_inventory_rows FROM dbo.Inventory;
GO
