# Day 5 – Normalisation and Data Definition

Scripts target SQL Server 2025 (T-SQL) and MongoDB 8.0 (`mongosh`); there is no live DB server running locally here, so `.js` files are syntax-checked with `node --check` and `.sql` files are reviewed manually.

## Set 1 – Retail Inventory and Product Reviews
- [schema.sql](file:///C:/Users/ssmat/.gemini/antigravity/scratch/Hexaware-SelvamathanS-QueueFlow/Daily%20Assessments/Day%205/Set%201%20-%20Retail%20Inventory%20and%20Product%20Reviews/schema.sql) — `RetailInventoryDB` 3NF schema with PK, FK, UNIQUE, CHECK, and DEFAULT constraints.
- [seed_data.sql](file:///C:/Users/ssmat/.gemini/antigravity/scratch/Hexaware-SelvamathanS-QueueFlow/Daily%20Assessments/Day%205/Set%201%20-%20Retail%20Inventory%20and%20Product%20Reviews/seed_data.sql) — sample rows, 4 failing insert tests (`TRY...CATCH`), phone update, and discontinued SKU delete.
- [collections.js](file:///C:/Users/ssmat/.gemini/antigravity/scratch/Hexaware-SelvamathanS-QueueFlow/Daily%20Assessments/Day%205/Set%201%20-%20Retail%20Inventory%20and%20Product%20Reviews/collections.js) — `reviews` (with `$jsonSchema`) and `search_activity` collections with basic CRUD.
- [notes.md](file:///C:/Users/ssmat/.gemini/antigravity/scratch/Hexaware-SelvamathanS-QueueFlow/Daily%20Assessments/Day%205/Set%201%20-%20Retail%20Inventory%20and%20Product%20Reviews/notes.md) — anomalies, 3NF steps, ER diagram, and SQL vs MongoDB notes.

## Set 2 – Bank Branch Accounts and Customer Activity
- [schema.sql](file:///C:/Users/ssmat/.gemini/antigravity/scratch/Hexaware-SelvamathanS-QueueFlow/Daily%20Assessments/Day%205/Set%202%20-%20Bank%20Branch%20Accounts%20and%20Customer%20Activity/schema.sql) — `BankBranchDB` 3NF/BCNF schema, Savings balance check, and `DELETE`/`TRUNCATE`/`DROP` test table demo.
- [seed_data.sql](file:///C:/Users/ssmat/.gemini/antigravity/scratch/Hexaware-SelvamathanS-QueueFlow/Daily%20Assessments/Day%205/Set%202%20-%20Bank%20Branch%20Accounts%20and%20Customer%20Activity/seed_data.sql) — sample data, DML demo, and Q3 2026 account filter query.
- [collections.js](file:///C:/Users/ssmat/.gemini/antigravity/scratch/Hexaware-SelvamathanS-QueueFlow/Daily%20Assessments/Day%205/Set%202%20-%20Bank%20Branch%20Accounts%20and%20Customer%20Activity/collections.js) — capped `customer_activity_logs` collection with 20 docs and last 5 logins query.
- [notes.md](file:///C:/Users/ssmat/.gemini/antigravity/scratch/Hexaware-SelvamathanS-QueueFlow/Daily%20Assessments/Day%205/Set%202%20-%20Bank%20Branch%20Accounts%20and%20Customer%20Activity/notes.md) — 3NF/BCNF notes, keys, ER diagram, and `DROP`/`TRUNCATE`/`DELETE` table.

## Set 3 – Hospital Patient Records and Clinical Notes
- [schema.sql](file:///C:/Users/ssmat/.gemini/antigravity/scratch/Hexaware-SelvamathanS-QueueFlow/Daily%20Assessments/Day%205/Set%203%20-%20Hospital%20Patient%20Records%20and%20Clinical%20Notes/schema.sql) — `HospitalRecordsDB` schema plus `ALTER TABLE`, `sp_rename` (`Billing` to `Invoices`), and `DROP CONSTRAINT`.
- [seed_data.sql](file:///C:/Users/ssmat/.gemini/antigravity/scratch/Hexaware-SelvamathanS-QueueFlow/Daily%20Assessments/Day%205/Set%203%20-%20Hospital%20Patient%20Records%20and%20Clinical%20Notes/seed_data.sql) — sample data, DML demo, and Sept 2026 / Cardiology queries.
- [collections.js](file:///C:/Users/ssmat/.gemini/antigravity/scratch/Hexaware-SelvamathanS-QueueFlow/Daily%20Assessments/Day%205/Set%203%20-%20Hospital%20Patient%20Records%20and%20Clinical%20Notes/collections.js) — `clinical_notes` with SOAP and discharge summary doc shapes.
- [notes.md](file:///C:/Users/ssmat/.gemini/antigravity/scratch/Hexaware-SelvamathanS-QueueFlow/Daily%20Assessments/Day%205/Set%203%20-%20Hospital%20Patient%20Records%20and%20Clinical%20Notes/notes.md) — 3NF steps, ER diagram, `ALTER TABLE` effects, and 3 assumptions.

## How to Run
1. SQL Server: run `schema.sql`, then `seed_data.sql`.
2. MongoDB: run `mongosh "mongodb://localhost:27017" collections.js` inside each set folder.
