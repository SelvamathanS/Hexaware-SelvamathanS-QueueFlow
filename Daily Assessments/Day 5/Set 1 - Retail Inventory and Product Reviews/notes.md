# Day 5 – Set 1: Retail Inventory and Product Reviews (`notes.md`)

## 1. Anomalies Found in the Original Flat Spreadsheet

Original columns: `(SKU, product_name, category, supplier_name, supplier_phone, warehouse, quantity, reorder_level)`

| Anomaly Type | Concrete Example in the Spreadsheet |
| --- | --- |
| **Insert Anomaly** | A new supplier or a newly leased warehouse cannot be recorded until at least one product SKU is stocked there. |
| **Update Anomaly** | Changing `supplier_phone` for `VoltEdge Distributors` requires editing every single row that carries a product from that supplier; missing one row creates conflicting phone numbers. |
| **Delete Anomaly** | Deleting the last discontinued SKU stocked in `WH-CBE-01` accidentally erases the warehouse record and the supplier's contact details. |

## 2. Normalisation to 3NF

1. **1NF (Atomic values & primary key):** Every cell contains a single atomic value (one warehouse per row, one phone number per cell). Composite key candidate for the flat sheet is `(sku, warehouse)`.
2. **2NF (Remove partial dependencies):**
   - `product_name`, `category`, `supplier_name`, and `supplier_phone` depend only on `sku`, not on `(sku, warehouse)`.
   - Split into `Products(sku, ...)` and `Inventory(warehouse_id, sku, quantity, reorder_level)`.
3. **3NF (Remove transitive dependencies):**
   - `sku -> supplier_id -> (supplier_name, supplier_phone, contact_email, city)` is transitive, so extract `Suppliers`.
   - `sku -> category_id -> (category_name, description)` is transitive, so extract `Categories`.
   - `warehouse_id -> (warehouse_code, warehouse_name, city, capacity_units)` is extracted into `Warehouses` so stock rows only store foreign keys and metrics.

Final tables in [schema.sql](file:///C:/Users/ssmat/.gemini/antigravity/scratch/Hexaware-SelvamathanS-QueueFlow/Daily%20Assessments/Day%205/Set%201%20-%20Retail%20Inventory%20and%20Product%20Reviews/schema.sql): `Categories`, `Suppliers`, `Warehouses`, `Products`, `Inventory`.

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

## 4. SQL Server vs MongoDB Placement Justification

- **`reviews` (MongoDB):** Free-text customer reviews vary in optional metadata (title, tags, media, helpfulness votes) and are read per SKU without needing multi-table relational joins.
- **`search_activity` (MongoDB):** High-volume, write-heavy clickstream searches carry nested filter objects and variable clicked-SKU arrays that fit self-contained JSON documents better than rigid normalised tables.
- **`Categories`, `Suppliers`, `Warehouses`, `Products`, `Inventory` (SQL Server):** Core inventory requires strict ACID transactions, foreign-key integrity, and `CHECK (quantity >= 0)` guarantees to prevent overselling.

## 5. Comparison of SQL Server and MongoDB Operations Used

| Operation | SQL Server 2025 (T-SQL) | MongoDB 8.0 (`mongosh`) |
| --- | --- | --- |
| Create container | `CREATE TABLE dbo.Products (...)` | `dbRef.createCollection("reviews", { validator: { $jsonSchema: ... } })` |
| Schema enforcement | Column types, `NOT NULL`, `CHECK`, `UNIQUE`, `FOREIGN KEY` | `$jsonSchema` validator (`validationLevel: "strict"`) |
| Insert multiple rows/docs | `INSERT INTO dbo.Products (...) VALUES (...), (...);` | `dbRef.reviews.insertMany([ ... ])` |
| Retrieve with filter & sort | `SELECT ... FROM ... WHERE ... ORDER BY ...` | `dbRef.reviews.find({ ... }, { ... }).sort({ ... })` |
| Update single record | `UPDATE dbo.Suppliers SET ... WHERE ...;` | `dbRef.reviews.updateOne({ ... }, { $inc: ..., $addToSet: ... })` |
| Delete record(s) | `DELETE FROM dbo.Products WHERE is_discontinued = 1;` | `dbRef.reviews.deleteOne({ sku: "SKU-EL-199", ... })` |
| Error / integrity handling | `TRY...CATCH` catches PK, FK, `CHECK`, and `NOT NULL` errors | Validator rejects non-matching documents with write error |
