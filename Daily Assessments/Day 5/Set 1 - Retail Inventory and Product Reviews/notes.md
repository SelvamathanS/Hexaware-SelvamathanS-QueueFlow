# Day 5 – Set 1: Retail Inventory and Product Reviews

## 1. Anomalies in the Flat Spreadsheet

Original columns: `(SKU, product_name, category, supplier_name, supplier_phone, warehouse, quantity, reorder_level)`

| Anomaly | Example |
| --- | --- |
| **Insert** | Cannot add a new supplier or warehouse until a product SKU is stocked there. |
| **Update** | Changing `VoltEdge Distributors`'s phone number means editing every row for their products; missing one leaves mismatched data. |
| **Delete** | Deleting the last SKU in `WH-CBE-01` also loses the warehouse and supplier details. |

## 2. Normalisation to 3NF

1. **1NF:** Atomic values in every cell. Composite key for the flat sheet is `(sku, warehouse)`.
2. **2NF:** `product_name`, `category`, `supplier_name`, and `supplier_phone` depend only on `sku`, not `(sku, warehouse)`. Split into `Products` and `Inventory(warehouse_id, sku, quantity, reorder_level)`.
3. **3NF:** Remove transitive dependencies by pulling out `Suppliers` (`sku -> supplier_id -> supplier info`), `Categories` (`sku -> category_id -> category info`), and `Warehouses` (`warehouse_id -> warehouse info`).

Tables in [schema.sql](file:///C:/Users/ssmat/.gemini/antigravity/scratch/Hexaware-SelvamathanS-QueueFlow/Daily%20Assessments/Day%205/Set%201%20-%20Retail%20Inventory%20and%20Product%20Reviews/schema.sql): `Categories`, `Suppliers`, `Warehouses`, `Products`, `Inventory`.

## 3. ER Diagram

```mermaid
erDiagram
    CATEGORIES ||--o{ PRODUCTS : "classifies"
    SUPPLIERS  ||--o{ PRODUCTS : "supplies"
    PRODUCTS   ||--o{ INVENTORY : "stocked as"
    WAREHOUSES ||--o{ INVENTORY : "stores"

    CATEGORIES {
        int category_id PK
        nvarchar category_name UK
        nvarchar description
        datetime2 created_at
    }
    SUPPLIERS {
        int supplier_id PK
        nvarchar supplier_name UK
        varchar supplier_phone
        nvarchar contact_email UK
        nvarchar city
        bit is_active
    }
    WAREHOUSES {
        int warehouse_id PK
        varchar warehouse_code UK
        nvarchar warehouse_name
        nvarchar city
        int capacity_units
    }
    PRODUCTS {
        varchar sku PK
        nvarchar product_name
        int category_id FK
        int supplier_id FK
        decimal unit_price
        bit is_discontinued
        datetime2 created_at
    }
    INVENTORY {
        int warehouse_id PK, FK
        varchar sku PK, FK
        int quantity
        int reorder_level
        datetime2 last_updated
    }
```

## 4. SQL Server vs MongoDB Placement

- **`reviews` (MongoDB):** Free-text reviews have optional fields (title, tags, votes) and are usually fetched by SKU without joins.
- **`search_activity` (MongoDB):** Write-heavy search logs with nested `filters` and `clicked_skus` arrays fit JSON docs better than extra tables.
- **Core inventory tables (SQL Server):** Need ACID transactions, foreign keys, and `CHECK (quantity >= 0)` so stock can't go negative.

## 5. SQL Server vs MongoDB Operations

| Operation | SQL Server 2025 (T-SQL) | MongoDB 8.0 (`mongosh`) |
| --- | --- | --- |
| Create container | `CREATE TABLE dbo.Products (...)` | `dbRef.createCollection("reviews", { validator: { $jsonSchema: ... } })` |
| Schema rules | Column types, `NOT NULL`, `CHECK`, `UNIQUE`, `FOREIGN KEY` | `$jsonSchema` validator (`validationLevel: "strict"`) |
| Insert many | `INSERT INTO dbo.Products (...) VALUES (...), (...);` | `dbRef.reviews.insertMany([ ... ])` |
| Read with filter/sort | `SELECT ... FROM ... WHERE ... ORDER BY ...` | `dbRef.reviews.find({ ... }, { ... }).sort({ ... })` |
| Update one | `UPDATE dbo.Suppliers SET ... WHERE ...;` | `dbRef.reviews.updateOne({ ... }, { $inc: ..., $addToSet: ... })` |
| Delete | `DELETE FROM dbo.Products WHERE is_discontinued = 1;` | `dbRef.reviews.deleteOne({ sku: "SKU-EL-199", ... })` |
| Error handling | `TRY...CATCH` catches PK, FK, `CHECK`, `NOT NULL` errors | Validator rejects invalid docs with a write error |
