# Day 5 - Databases, Normalisation and DDL

All SQL scripts use **SQL Server 2025 (T-SQL)** and all JS scripts use **MongoDB (`mongosh`)**. Both were run locally and the real outputs are saved in each set folder (`sql_output.txt`, `sql_output.png`, and `mongo_output.txt`).

## Sets

### Set 1 - Retail Inventory and Product Reviews
- [schema.sql](Set%201%20-%20Retail%20Inventory%20and%20Product%20Reviews/schema.sql) — `RetailInventoryDB` 3NF tables with PK, FK, UNIQUE, CHECK, and DEFAULT constraints.
- [seed_data.sql](Set%201%20-%20Retail%20Inventory%20and%20Product%20Reviews/seed_data.sql) — sample rows, 4 failing insert tests (`TRY...CATCH`), phone update, and discontinued SKU delete.
- [collections.js](Set%201%20-%20Retail%20Inventory%20and%20Product%20Reviews/collections.js) — `reviews` (with `$jsonSchema`) and `search_activity` collections with CRUD calls.
- [notes.md](Set%201%20-%20Retail%20Inventory%20and%20Product%20Reviews/notes.md) — anomalies, 3NF steps, ER diagram, SQL vs Mongo notes.
- Outputs: [sql_output.txt](Set%201%20-%20Retail%20Inventory%20and%20Product%20Reviews/sql_output.txt) · [sql_output.png](Set%201%20-%20Retail%20Inventory%20and%20Product%20Reviews/sql_output.png) · [mongo_output.txt](Set%201%20-%20Retail%20Inventory%20and%20Product%20Reviews/mongo_output.txt)

### Set 2 - Bank Branch Accounts and Customer Activity
- [schema.sql](Set%202%20-%20Bank%20Branch%20Accounts%20and%20Customer%20Activity/schema.sql) — `BankBranchDB` 3NF/BCNF schema, Savings balance check, and `DELETE`/`TRUNCATE`/`DROP` demo.
- [seed_data.sql](Set%202%20-%20Bank%20Branch%20Accounts%20and%20Customer%20Activity/seed_data.sql) — sample data, DML demo, and Q3 2026 account query.
- [collections.js](Set%202%20-%20Bank%20Branch%20Accounts%20and%20Customer%20Activity/collections.js) — capped `customer_activity_logs` collection with 20 docs and last 5 logins query.
- [notes.md](Set%202%20-%20Bank%20Branch%20Accounts%20and%20Customer%20Activity/notes.md) — 3NF/BCNF notes, keys, ER diagram, `DROP`/`TRUNCATE`/`DELETE` comparison.
- Outputs: [sql_output.txt](Set%202%20-%20Bank%20Branch%20Accounts%20and%20Customer%20Activity/sql_output.txt) · [sql_output.png](Set%202%20-%20Bank%20Branch%20Accounts%20and%20Customer%20Activity/sql_output.png) · [mongo_output.txt](Set%202%20-%20Bank%20Branch%20Accounts%20and%20Customer%20Activity/mongo_output.txt)

### Set 3 - Hospital Patient Records and Clinical Notes
- [schema.sql](Set%203%20-%20Hospital%20Patient%20Records%20and%20Clinical%20Notes/schema.sql) — `HospitalRecordsDB` schema plus `ALTER TABLE`, `sp_rename`, and `DROP CONSTRAINT`.
- [seed_data.sql](Set%203%20-%20Hospital%20Patient%20Records%20and%20Clinical%20Notes/seed_data.sql) — sample data, DML demo, and Sept 2026 / Cardiology queries.
- [collections.js](Set%203%20-%20Hospital%20Patient%20Records%20and%20Clinical%20Notes/collections.js) — `clinical_notes` collection with SOAP and discharge summary doc shapes.
- [notes.md](Set%203%20-%20Hospital%20Patient%20Records%20and%20Clinical%20Notes/notes.md) — 3NF steps, ER diagram, `ALTER TABLE` effects, 3 assumptions.
- Outputs: [sql_output.txt](Set%203%20-%20Hospital%20Patient%20Records%20and%20Clinical%20Notes/sql_output.txt) · [sql_output.png](Set%203%20-%20Hospital%20Patient%20Records%20and%20Clinical%20Notes/sql_output.png) · [mongo_output.txt](Set%203%20-%20Hospital%20Patient%20Records%20and%20Clinical%20Notes/mongo_output.txt)

## How to Run
1. SQL Server: `sqlcmd -S localhost -E -C -i schema.sql` then `seed_data.sql`.
2. MongoDB: `mongosh --file collections.js`.
