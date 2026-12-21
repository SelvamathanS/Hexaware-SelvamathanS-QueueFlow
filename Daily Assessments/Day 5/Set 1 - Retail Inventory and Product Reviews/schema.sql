/* ============================================================================
   Day 5 - Set 1: Retail Inventory and Product Reviews
   Target Engine: Microsoft SQL Server 2025 (T-SQL)
   Script: schema.sql
   Purpose: Creates the RetailInventoryDB database and 3NF relational tables
            with PK, FK, UNIQUE, CHECK, DEFAULT, and referential actions.
   ============================================================================ */

IF DB_ID(N'RetailInventoryDB') IS NULL
BEGIN
    CREATE DATABASE RetailInventoryDB;
END;
GO

USE RetailInventoryDB;
GO

/* Drop child tables first if re-running from scratch */
DROP TABLE IF EXISTS dbo.Inventory;
DROP TABLE IF EXISTS dbo.Products;
DROP TABLE IF EXISTS dbo.Warehouses;
DROP TABLE IF EXISTS dbo.Suppliers;
DROP TABLE IF EXISTS dbo.Categories;
GO

/* 1. Categories: eliminates repeating category metadata across SKUs */
CREATE TABLE dbo.Categories (
    category_id     INT             IDENTITY(1,1) NOT NULL,
    category_name   NVARCHAR(80)    NOT NULL,
    description     NVARCHAR(255)   NULL,
    created_at      DATETIME2(0)    NOT NULL
        CONSTRAINT DF_Categories_CreatedAt DEFAULT (SYSUTCDATETIME()),
    CONSTRAINT PK_Categories PRIMARY KEY CLUSTERED (category_id),
    CONSTRAINT UQ_Categories_Name UNIQUE (category_name)
);
GO

/* 2. Suppliers: stores supplier phone once to eliminate update anomalies */
CREATE TABLE dbo.Suppliers (
    supplier_id     INT             IDENTITY(1,1) NOT NULL,
    supplier_name   NVARCHAR(120)   NOT NULL,
    supplier_phone  VARCHAR(20)     NOT NULL,
    contact_email   NVARCHAR(150)   NULL,
    city            NVARCHAR(80)    NOT NULL,
    is_active       BIT             NOT NULL
        CONSTRAINT DF_Suppliers_IsActive DEFAULT (1),
    CONSTRAINT PK_Suppliers PRIMARY KEY CLUSTERED (supplier_id),
    CONSTRAINT UQ_Suppliers_Name UNIQUE (supplier_name),
    CONSTRAINT UQ_Suppliers_Email UNIQUE (contact_email),
    CONSTRAINT CK_Suppliers_Phone_NotEmpty CHECK (LEN(LTRIM(RTRIM(supplier_phone))) >= 7)
);
GO

/* 3. Warehouses: stores warehouse attributes independently of stock lines */
CREATE TABLE dbo.Warehouses (
    warehouse_id    INT             IDENTITY(1,1) NOT NULL,
    warehouse_code  VARCHAR(20)     NOT NULL,
    warehouse_name  NVARCHAR(100)   NOT NULL,
    city            NVARCHAR(80)    NOT NULL,
    capacity_units  INT             NOT NULL
        CONSTRAINT DF_Warehouses_Capacity DEFAULT (10000),
    CONSTRAINT PK_Warehouses PRIMARY KEY CLUSTERED (warehouse_id),
    CONSTRAINT UQ_Warehouses_Code UNIQUE (warehouse_code),
    CONSTRAINT CK_Warehouses_Capacity_Positive CHECK (capacity_units > 0)
);
GO

/* 4. Products: one row per SKU, linked to Categories and Suppliers */
CREATE TABLE dbo.Products (
    sku             VARCHAR(20)     NOT NULL,
    product_name    NVARCHAR(150)   NOT NULL,
    category_id     INT             NOT NULL,
    supplier_id     INT             NOT NULL,
    unit_price      DECIMAL(10, 2)  NOT NULL,
    is_discontinued BIT             NOT NULL
        CONSTRAINT DF_Products_IsDiscontinued DEFAULT (0),
    created_at      DATETIME2(0)    NOT NULL
        CONSTRAINT DF_Products_CreatedAt DEFAULT (SYSUTCDATETIME()),
    CONSTRAINT PK_Products PRIMARY KEY CLUSTERED (sku),
    CONSTRAINT CK_Products_UnitPrice_NonNegative CHECK (unit_price >= 0),
    CONSTRAINT FK_Products_Categories FOREIGN KEY (category_id)
        REFERENCES dbo.Categories (category_id)
        ON DELETE NO ACTION
        ON UPDATE CASCADE,
    CONSTRAINT FK_Products_Suppliers FOREIGN KEY (supplier_id)
        REFERENCES dbo.Suppliers (supplier_id)
        ON DELETE NO ACTION
        ON UPDATE CASCADE
);
GO

/* 5. Inventory: junction table keyed by composite PK (warehouse_id, sku) */
CREATE TABLE dbo.Inventory (
    warehouse_id    INT             NOT NULL,
    sku             VARCHAR(20)     NOT NULL,
    quantity        INT             NOT NULL
        CONSTRAINT DF_Inventory_Quantity DEFAULT (0),
    reorder_level   INT             NOT NULL
        CONSTRAINT DF_Inventory_ReorderLevel DEFAULT (10),
    last_updated    DATETIME2(0)    NOT NULL
        CONSTRAINT DF_Inventory_LastUpdated DEFAULT (SYSUTCDATETIME()),
    CONSTRAINT PK_Inventory PRIMARY KEY CLUSTERED (warehouse_id, sku),
    CONSTRAINT CK_Inventory_Quantity_NonNegative CHECK (quantity >= 0),
    CONSTRAINT CK_Inventory_ReorderLevel_NonNegative CHECK (reorder_level >= 0),
    CONSTRAINT FK_Inventory_Warehouses FOREIGN KEY (warehouse_id)
        REFERENCES dbo.Warehouses (warehouse_id)
        ON DELETE NO ACTION
        ON UPDATE CASCADE,
    CONSTRAINT FK_Inventory_Products FOREIGN KEY (sku)
        REFERENCES dbo.Products (sku)
        ON DELETE CASCADE
        ON UPDATE CASCADE
);
GO

/* Helpful secondary indexes for common lookups */
CREATE NONCLUSTERED INDEX IX_Products_CategoryId ON dbo.Products (category_id);
CREATE NONCLUSTERED INDEX IX_Products_SupplierId ON dbo.Products (supplier_id);
CREATE NONCLUSTERED INDEX IX_Inventory_Sku       ON dbo.Inventory (sku);
GO
