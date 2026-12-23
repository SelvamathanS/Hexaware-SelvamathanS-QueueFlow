-- Day 10 Set 1: Retail price audit and below-cost guard triggers (Day10RetailPriceAuditDB)

IF DB_ID(N'Day10RetailPriceAuditDB') IS NULL
    CREATE DATABASE Day10RetailPriceAuditDB;
GO

USE Day10RetailPriceAuditDB;
GO

DROP VIEW IF EXISTS dbo.vw_product_price_edit;
DROP TABLE IF EXISTS dbo.price_audit;
DROP TABLE IF EXISTS dbo.rejected_price_changes;
DROP TABLE IF EXISTS dbo.product_price;
GO

CREATE TABLE dbo.product_price (
    product_id    INT PRIMARY KEY,
    sku           VARCHAR(30) NOT NULL UNIQUE,
    product_name  NVARCHAR(100) NOT NULL,
    cost_price    DECIMAL(10,2) NOT NULL CHECK (cost_price >= 0),
    selling_price DECIMAL(10,2) NOT NULL CHECK (selling_price >= 0),
    updated_at    DATETIME2(3) NOT NULL DEFAULT SYSDATETIME()
);

CREATE TABLE dbo.price_audit (
    audit_id   INT IDENTITY(1,1) PRIMARY KEY,
    product_id INT NOT NULL,
    old_price  DECIMAL(10,2) NOT NULL,
    new_price  DECIMAL(10,2) NOT NULL,
    changed_by NVARCHAR(128) NOT NULL,
    changed_at DATETIME2(3) NOT NULL
);

CREATE TABLE dbo.rejected_price_changes (
    rejection_id    INT IDENTITY(1,1) PRIMARY KEY,
    product_id      INT NOT NULL,
    old_price       DECIMAL(10,2) NOT NULL,
    attempted_price DECIMAL(10,2) NOT NULL,
    cost_price      DECIMAL(10,2) NOT NULL,
    reason          NVARCHAR(200) NOT NULL,
    attempted_by    NVARCHAR(128) NOT NULL,
    attempted_at    DATETIME2(3) NOT NULL
);
GO

INSERT INTO dbo.product_price (product_id, sku, product_name, cost_price, selling_price)
VALUES
    (1, 'SKU-101', N'Wireless Mouse',       450.00,  799.00),
    (2, 'SKU-102', N'Mechanical Keyboard', 1800.00, 2999.00),
    (3, 'SKU-103', N'USB-C Hub',            650.00, 1199.00),
    (4, 'SKU-104', N'Laptop Stand',         500.00,  950.00),
    (5, 'SKU-105', N'Webcam HD',           1200.00, 2199.00);
GO

-- Logs only rows where selling_price actually changed (set-based, multi-row safe).
CREATE OR ALTER TRIGGER dbo.trg_product_price_audit
ON dbo.product_price
AFTER UPDATE
AS
BEGIN
    SET NOCOUNT ON;

    INSERT INTO dbo.price_audit (product_id, old_price, new_price, changed_by, changed_at)
    SELECT
        i.product_id,
        d.selling_price,
        i.selling_price,
        ORIGINAL_LOGIN(),
        SYSDATETIME()
    FROM inserted AS i
    INNER JOIN deleted AS d ON d.product_id = i.product_id
    WHERE i.selling_price <> d.selling_price;
END;
GO

CREATE OR ALTER VIEW dbo.vw_product_price_edit
AS
SELECT
    product_id,
    sku,
    product_name,
    cost_price,
    selling_price,
    updated_at
FROM dbo.product_price;
GO

-- Skips below-cost rows without THROW so rejected_price_changes inserts stay committed as audit evidence.
CREATE OR ALTER TRIGGER dbo.trg_vw_product_price_guard
ON dbo.vw_product_price_edit
INSTEAD OF UPDATE
AS
BEGIN
    SET NOCOUNT ON;

    IF NOT EXISTS (SELECT 1 FROM inserted)
        RETURN;

    INSERT INTO dbo.rejected_price_changes
        (product_id, old_price, attempted_price, cost_price, reason, attempted_by, attempted_at)
    SELECT
        i.product_id,
        d.selling_price,
        i.selling_price,
        i.cost_price,
        N'Blocked: selling_price cannot be below cost_price',
        ORIGINAL_LOGIN(),
        SYSDATETIME()
    FROM inserted AS i
    INNER JOIN deleted AS d ON d.product_id = i.product_id
    WHERE i.selling_price < i.cost_price;

    DECLARE @rejected_count INT = @@ROWCOUNT;
    IF @rejected_count > 0
        PRINT CONCAT('Warning: ', @rejected_count, ' price update(s) blocked (below cost_price) and logged to rejected_price_changes.');

    -- Valid rows apply to the base table and fire trg_product_price_audit automatically.
    UPDATE p
    SET
        p.sku = i.sku,
        p.product_name = i.product_name,
        p.cost_price = i.cost_price,
        p.selling_price = i.selling_price,
        p.updated_at = SYSDATETIME()
    FROM dbo.product_price AS p
    INNER JOIN inserted AS i ON i.product_id = p.product_id
    WHERE i.selling_price >= i.cost_price;
END;
GO
