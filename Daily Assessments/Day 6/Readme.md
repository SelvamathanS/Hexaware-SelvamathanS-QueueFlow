# Day 6 – Functions, Aggregation, Grouping and Joins

Scripts target SQL Server 2025 (T-SQL) and MongoDB 8.0 (`mongosh`); there is no live DB server running locally here, so `.js` files are syntax-checked with `node --check` and expected outputs in `output.md` were checked against the seed data using Python/SQLite.

Reference date for date-relative queries: `@AsOfDate = '2026-10-14'`.

## Set 1 – Retail Sales Reporting
- [reports.sql](file:///C:/Users/ssmat/.gemini/antigravity/scratch/Hexaware-SelvamathanS-QueueFlow/Daily%20Assessments/Day%206/Set%201%20-%20Retail%20Sales%20Reporting/reports.sql) — 8 reporting queries, formatted summary (`UPPER`, `CONCAT`, `DATEDIFF`, `FORMAT`, `ROUND`), and `NULL` demo (`COUNT`/`AVG`).
- [reports.js](file:///C:/Users/ssmat/.gemini/antigravity/scratch/Hexaware-SelvamathanS-QueueFlow/Daily%20Assessments/Day%206/Set%201%20-%20Retail%20Sales%20Reporting/reports.js) — 3 pipelines: month-wise sales, top 5 products, and avg basket value per city.
- [output.md](file:///C:/Users/ssmat/.gemini/antigravity/scratch/Hexaware-SelvamathanS-QueueFlow/Daily%20Assessments/Day%206/Set%201%20-%20Retail%20Sales%20Reporting/output.md) — expected outputs and `NULL` explanation.

## Set 2 – Insurance Policy Reporting
- [reports.sql](file:///C:/Users/ssmat/.gemini/antigravity/scratch/Hexaware-SelvamathanS-QueueFlow/Daily%20Assessments/Day%206/Set%202%20-%20Insurance%20Policy%20Reporting/reports.sql) — 8 queries, age bands (`DATEDIFF`/`CASE`), masked policy numbers, and `WHERE` vs `HAVING` demo.
- [reports.js](file:///C:/Users/ssmat/.gemini/antigravity/scratch/Hexaware-SelvamathanS-QueueFlow/Daily%20Assessments/Day%206/Set%202%20-%20Insurance%20Policy%20Reporting/reports.js) — 3 pipelines: claims per status, avg settlement days, and top 3 damage categories.
- [output.md](file:///C:/Users/ssmat/.gemini/antigravity/scratch/Hexaware-SelvamathanS-QueueFlow/Daily%20Assessments/Day%206/Set%202%20-%20Insurance%20Policy%20Reporting/output.md) — expected outputs and `WHERE` vs `HAVING` notes.

## Set 3 – Telecom Usage and Billing Reporting
- [reports.sql](file:///C:/Users/ssmat/.gemini/antigravity/scratch/Hexaware-SelvamathanS-QueueFlow/Daily%20Assessments/Day%206/Set%203%20-%20Telecom%20Usage%20and%20Billing%20Reporting/reports.sql) — 8 queries, formatted invoice labels/due status, and `NULL` demo on `SUM`/`AVG`.
- [reports.js](file:///C:/Users/ssmat/.gemini/antigravity/scratch/Hexaware-SelvamathanS-QueueFlow/Daily%20Assessments/Day%206/Set%203%20-%20Telecom%20Usage%20and%20Billing%20Reporting/reports.js) — 3 pipelines: hourly usage, avg session length, and busiest cell tower.
- [output.md](file:///C:/Users/ssmat/.gemini/antigravity/scratch/Hexaware-SelvamathanS-QueueFlow/Daily%20Assessments/Day%206/Set%203%20-%20Telecom%20Usage%20and%20Billing%20Reporting/output.md) — query purposes, expected outputs, and `NULL` explanation.

## How to Run
1. SQL Server: run `reports.sql`.
2. MongoDB: run `mongosh "mongodb://localhost:27017" reports.js` inside each set folder.
