# Day 6 – Functions, Aggregation, Grouping and Joins

Reporting assignments covering scalar functions, `GROUP BY`, `HAVING`, `LEFT JOIN`, `NULL` semantics, and window aggregations in **Microsoft SQL Server 2025 (T-SQL)** alongside aggregation pipelines in **MongoDB 8.0 (`mongosh`)**.

## Target Engines & Local Verification

- **Relational scripts (`.sql`):** Written as self-contained **Microsoft SQL Server 2025 (T-SQL)** scripts (database creation, schema, seed data, and reporting queries) using `TOP (n) WITH TIES`, `FORMAT`, `DATEADD`, `DATEDIFF`, `UPPER`, `CONCAT`, `ROUND`, `CASE`, CTEs, and window functions.
- **Document scripts (`.js`):** Written for **MongoDB 8.0 (`mongosh`)** using `$match`, `$unwind`, `$group`, `$project`, `$sort`, `$limit`, `$dateToString`, `$hour`, and `$round`.
- **Reference Date:** Time-relative queries use `DECLARE @AsOfDate DATE = '2026-10-14';` (matching the assignment date) so expected outputs in each `output.md` are deterministic and reproducible.
- **Local Verification:**
  - All `.js` files passed `node --check` (Node.js v24.18.1 — zero syntax errors).
  - Every Day 6 SQL query and MongoDB aggregation pipeline result table in `output.md` was mathematically verified locally using **Python 3.11 + SQLite** against the exact seed rows (adapting only dialect-specific formatting functions such as `FORMAT` and `DATEDIFF`).
  - Live `sqlcmd` and MongoDB server instances were not run in this environment.

## Folder Contents

### Set 1 – Retail Sales Reporting
- [reports.sql](file:///C:/Users/ssmat/.gemini/antigravity/scratch/Hexaware-SelvamathanS-QueueFlow/Daily%20Assessments/Day%206/Set%201%20-%20Retail%20Sales%20Reporting/reports.sql) — 8 reporting queries, formatted customer summary (`UPPER`, `CONCAT`, `DATEDIFF`, `FORMAT`, `ROUND`), and `NULL` behaviour demo (`COUNT(*)`, `COUNT(col)`, `AVG`).
- [reports.js](file:///C:/Users/ssmat/.gemini/antigravity/scratch/Hexaware-SelvamathanS-QueueFlow/Daily%20Assessments/Day%206/Set%201%20-%20Retail%20Sales%20Reporting/reports.js) — Mirrors the SQL orders dataset with 3 pipelines: month-wise sales, top 5 products, and average basket value per city.
- [output.md](file:///C:/Users/ssmat/.gemini/antigravity/scratch/Hexaware-SelvamathanS-QueueFlow/Daily%20Assessments/Day%206/Set%201%20-%20Retail%20Sales%20Reporting/output.md) — Verified expected result sets for every SQL query and MongoDB pipeline plus concrete `NULL` explanation.

### Set 2 – Insurance Policy Reporting
- [reports.sql](file:///C:/Users/ssmat/.gemini/antigravity/scratch/Hexaware-SelvamathanS-QueueFlow/Daily%20Assessments/Day%206/Set%202%20-%20Insurance%20Policy%20Reporting/reports.sql) — 8 management queries, `DATEADD`/`DATEDIFF`/`CASE` age bands, masked policy numbers, and `WHERE` vs `HAVING` comparison query.
- [reports.js](file:///C:/Users/ssmat/.gemini/antigravity/scratch/Hexaware-SelvamathanS-QueueFlow/Daily%20Assessments/Day%206/Set%202%20-%20Insurance%20Policy%20Reporting/reports.js) — `claims_notes` collection with 3 pipelines: claims per status, average settlement time, and top 3 damage categories.
- [output.md](file:///C:/Users/ssmat/.gemini/antigravity/scratch/Hexaware-SelvamathanS-QueueFlow/Daily%20Assessments/Day%206/Set%202%20-%20Insurance%20Policy%20Reporting/output.md) — Expected result tables and `WHERE` vs `HAVING` walkthrough.

### Set 3 – Telecom Usage and Billing Reporting
- [reports.sql](file:///C:/Users/ssmat/.gemini/antigravity/scratch/Hexaware-SelvamathanS-QueueFlow/Daily%20Assessments/Day%206/Set%203%20-%20Telecom%20Usage%20and%20Billing%20Reporting/reports.sql) — 8 telecom reporting queries, formatted invoice numbers & due-date status labels, and `NULL` effect demo on `SUM` and `AVG`.
- [reports.js](file:///C:/Users/ssmat/.gemini/antigravity/scratch/Hexaware-SelvamathanS-QueueFlow/Daily%20Assessments/Day%206/Set%203%20-%20Telecom%20Usage%20and%20Billing%20Reporting/reports.js) — `usage_events` collection with 3 pipelines: hourly usage, average session length, and busiest cell tower.
- [output.md](file:///C:/Users/ssmat/.gemini/antigravity/scratch/Hexaware-SelvamathanS-QueueFlow/Daily%20Assessments/Day%206/Set%203%20-%20Telecom%20Usage%20and%20Billing%20Reporting/output.md) — Purpose and verified result set table for every query/pipeline plus `NULL` effect explanation.

## How to Run

1. **SQL Server 2025:** Run `reports.sql` directly in SSMS, Azure Data Studio, or `sqlcmd -S <server> -i reports.sql`.
2. **MongoDB 8.0:** Run `mongosh "mongodb://localhost:27017" reports.js` inside each set folder.
