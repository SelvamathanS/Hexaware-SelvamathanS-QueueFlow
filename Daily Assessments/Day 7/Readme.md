# Day 7 - Joins, Subqueries and Lookups

All SQL scripts target **SQL Server 2025 (T-SQL)** and were tested live (`3/3` passed). MongoDB scripts were run as-is via `mongosh` and their outputs are saved in `mongo_output.txt`.

## Sets

| Set | Folder | Files | Outputs |
| --- | --- | --- | --- |
| Set 1 | Logistics Shipment Analysis | [advanced_reports.sql](Set%201%20-%20Logistics%20Shipment%20Analysis/advanced_reports.sql) · [reports.js](Set%201%20-%20Logistics%20Shipment%20Analysis/reports.js) · [notes.md](Set%201%20-%20Logistics%20Shipment%20Analysis/notes.md) | [sql_output.txt](Set%201%20-%20Logistics%20Shipment%20Analysis/sql_output.txt) · [sql_output.png](Set%201%20-%20Logistics%20Shipment%20Analysis/sql_output.png) · [mongo_output.txt](Set%201%20-%20Logistics%20Shipment%20Analysis/mongo_output.txt) |
| Set 2 | Bank Loan Portfolio | [advanced_reports.sql](Set%202%20-%20Bank%20Loan%20Portfolio/advanced_reports.sql) · [reports.js](Set%202%20-%20Bank%20Loan%20Portfolio/reports.js) · [notes.md](Set%202%20-%20Bank%20Loan%20Portfolio/notes.md) | [sql_output.txt](Set%202%20-%20Bank%20Loan%20Portfolio/sql_output.txt) · [sql_output.png](Set%202%20-%20Bank%20Loan%20Portfolio/sql_output.png) · [mongo_output.txt](Set%202%20-%20Bank%20Loan%20Portfolio/mongo_output.txt) |
| Set 3 | Retail Returns and Refunds | [advanced_reports.sql](Set%203%20-%20Retail%20Returns%20and%20Refunds/advanced_reports.sql) · [reports.js](Set%203%20-%20Retail%20Returns%20and%20Refunds/reports.js) · [notes.md](Set%203%20-%20Retail%20Returns%20and%20Refunds/notes.md) | [sql_output.txt](Set%203%20-%20Retail%20Returns%20and%20Refunds/sql_output.txt) · [sql_output.png](Set%203%20-%20Retail%20Returns%20and%20Refunds/sql_output.png) · [mongo_output.txt](Set%203%20-%20Retail%20Returns%20and%20Refunds/mongo_output.txt) |

## Quick Summary
- **Set 1 (Logistics):** 10 join queries (inner, left, full outer, self join), `IN`/`EXISTS`/`ANY`/`ALL`, 2 join rewrites, 2nd-highest cost per hub, and 3 `$lookup` pipelines.
- **Set 2 (Bank Loans):** 10 queries, correlated vs uncorrelated subqueries, `EXISTS`/`NOT EXISTS` for no repayment in 60 days, nested branch-max query, and 3 `$lookup` pipelines.
- **Set 3 (Returns & Refunds):** 10 queries, `NOT IN` NULL pitfall (`0` rows) vs `NOT EXISTS` (`2` rows), regional `ANY`/`ALL`, 2 nested subqueries, and 3 `$lookup` pipelines. *(In `mongo_output.txt`, Pipeline 2 hits a `$round` error inside `$group` on MongoDB 9.0.9 — the `.js` file was left untouched as requested.)*
