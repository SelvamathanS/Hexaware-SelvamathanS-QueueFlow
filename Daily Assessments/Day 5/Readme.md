# Day 5 – Databases, Normalisation and Data Definition

Assignments covering relational normalisation (3NF/BCNF), DDL/DML integrity constraints in **Microsoft SQL Server 2025 (T-SQL)**, and schema-validated / capped document collections in **MongoDB 8.0 (`mongosh`)**.

## Target Engines & Local Verification

- **Relational scripts (`.sql`):** Written for **Microsoft SQL Server 2025 (T-SQL)** using `GO`, `IDENTITY`, `NVARCHAR`, `SYSUTCDATETIME()`, `TRY...CATCH`, `sp_rename`, `DROP TABLE IF EXISTS`, and SQL Server referential/transactional DDL semantics.
- **Document scripts (`.js`):** Written for **MongoDB 8.0 (`mongosh`)** using `db.getSiblingDB(...)`, `$jsonSchema` validation, capped collections, and CRUD methods (`insertMany`, `find`, `updateOne`, `deleteOne`).
- **Local Verification:** All `.js` scripts were syntax-checked with `node --check` (Node.js v24.18.1 — zero syntax errors). Live `sqlcmd` / MongoDB server instances were not running in this environment, so `.sql` scripts and `collections.js` scripts are reviewed manually for engine-specific T-SQL / `mongosh` correctness and seed row counts (`>= 10` rows per table in every set).

## Folder Contents

### Set 1 – Retail Inventory and Product Reviews
- [schema.sql](file:///C:/Users/ssmat/.gemini/antigravity/scratch/Hexaware-SelvamathanS-QueueFlow/Daily%20Assessments/Day%205/Set%201%20-%20Retail%20Inventory%20and%20Product%20Reviews/schema.sql) — `RetailInventoryDB` with 5 tables in 3NF, PK/FK/UNIQUE/CHECK (`quantity >= 0`), DEFAULT, and `ON DELETE`/`ON UPDATE` actions.
- [seed_data.sql](file:///C:/Users/ssmat/.gemini/antigravity/scratch/Hexaware-SelvamathanS-QueueFlow/Daily%20Assessments/Day%205/Set%201%20-%20Retail%20Inventory%20and%20Product%20Reviews/seed_data.sql) — 10+ rows per table, 4 deliberately failing `INSERT`s wrapped in `TRY...CATCH`, supplier phone `UPDATE`, and discontinued SKU `DELETE` with before/after `SELECT`s.
- [collections.js](file:///C:/Users/ssmat/.gemini/antigravity/scratch/Hexaware-SelvamathanS-QueueFlow/Daily%20Assessments/Day%205/Set%201%20-%20Retail%20Inventory%20and%20Product%20Reviews/collections.js) — `reviews` (`$jsonSchema` validator) and `search_activity` collections with `insertMany`, `find`, `updateOne`, and `deleteOne`.
- [notes.md](file:///C:/Users/ssmat/.gemini/antigravity/scratch/Hexaware-SelvamathanS-QueueFlow/Daily%20Assessments/Day%205/Set%201%20-%20Retail%20Inventory%20and%20Product%20Reviews/notes.md) — Insert/update/delete anomalies, 3NF decomposition, Mermaid ER diagram, MongoDB placement justification, and SQL Server vs MongoDB operations table.

### Set 2 – Bank Branch Accounts and Customer Activity
- [schema.sql](file:///C:/Users/ssmat/.gemini/antigravity/scratch/Hexaware-SelvamathanS-QueueFlow/Daily%20Assessments/Day%205/Set%202%20-%20Bank%20Branch%20Accounts%20and%20Customer%20Activity/schema.sql) — `BankBranchDB` in 3NF/BCNF, `IDENTITY` keys, `CHECK` (`balance >= 0` for Savings), `UNIQUE` account numbers, justified cascading rules, and `DELETE` vs `TRUNCATE` vs `DROP` demo on `dbo.DdlDemoLog`.
- [seed_data.sql](file:///C:/Users/ssmat/.gemini/antigravity/scratch/Hexaware-SelvamathanS-QueueFlow/Daily%20Assessments/Day%205/Set%202%20-%20Bank%20Branch%20Accounts%20and%20Customer%20Activity/seed_data.sql) — 10+ rows per table, DML demo (`INSERT`/`UPDATE`/`DELETE`), and Q3 2026 high-balance account query using `AND`, `OR`, `IN`, and `BETWEEN`.
- [collections.js](file:///C:/Users/ssmat/.gemini/antigravity/scratch/Hexaware-SelvamathanS-QueueFlow/Daily%20Assessments/Day%205/Set%202%20-%20Bank%20Branch%20Accounts%20and%20Customer%20Activity/collections.js) — Capped collection `customer_activity_logs`, 20 documents, and query for the last 5 `LOGIN` events of `C-5001`.
- [notes.md](file:///C:/Users/ssmat/.gemini/antigravity/scratch/Hexaware-SelvamathanS-QueueFlow/Daily%20Assessments/Day%205/Set%202%20-%20Bank%20Branch%20Accounts%20and%20Customer%20Activity/notes.md) — 3NF/BCNF justification, candidate/composite keys, Mermaid ER diagram, `DROP`/`TRUNCATE`/`DELETE` comparison table, and MongoDB activity-log rationale.

### Set 3 – Hospital Patient Records and Clinical Notes
- [schema.sql](file:///C:/Users/ssmat/.gemini/antigravity/scratch/Hexaware-SelvamathanS-QueueFlow/Daily%20Assessments/Day%205/Set%203%20-%20Hospital%20Patient%20Records%20and%20Clinical%20Notes/schema.sql) — `HospitalRecordsDB` (`Departments`, `Doctors`, `Patients`, `Visits`, `Billing` renamed to `Invoices`), date/amount/default `'Open'` constraints, `ALTER TABLE ADD insurance_id`, `sp_rename`, and `DROP CONSTRAINT`.
- [seed_data.sql](file:///C:/Users/ssmat/.gemini/antigravity/scratch/Hexaware-SelvamathanS-QueueFlow/Daily%20Assessments/Day%205/Set%203%20-%20Hospital%20Patient%20Records%20and%20Clinical%20Notes/seed_data.sql) — 10+ rows per table, DML demo, and queries for September 2026 visits and department doctors using `WHERE` and `LIKE`.
- [collections.js](file:///C:/Users/ssmat/.gemini/antigravity/scratch/Hexaware-SelvamathanS-QueueFlow/Daily%20Assessments/Day%205/Set%203%20-%20Hospital%20Patient%20Records%20and%20Clinical%20Notes/collections.js) — `clinical_notes` collection supporting variable document shapes (`OUTPATIENT_SOAP` and `DISCHARGE_SUMMARY`) and diagnosis query.
- [notes.md](file:///C:/Users/ssmat/.gemini/antigravity/scratch/Hexaware-SelvamathanS-QueueFlow/Daily%20Assessments/Day%205/Set%203%20-%20Hospital%20Patient%20Records%20and%20Clinical%20Notes/notes.md) — Step-by-step decomposition to 3NF, Mermaid ER diagram, documented effect of every `ALTER TABLE`/`sp_rename` change, and three explicit assumptions.

## How to Run

1. **SQL Server 2025:** Execute `schema.sql` first, then `seed_data.sql` in SSMS, Azure Data Studio, or `sqlcmd -S <server> -i schema.sql`.
2. **MongoDB 8.0:** Execute `mongosh "mongodb://localhost:27017" collections.js` inside each set folder.
