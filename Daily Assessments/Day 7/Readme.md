# Day 7 - Joins, Subqueries and Lookups

Scripts target SQL Server 2025 (T-SQL) and MongoDB 8.0 (`mongosh`); no live server is installed locally.

## Files

| Set | Folder | Files |
|-----|--------|-------|
| Set 1 | `Set 1 - Logistics Shipment Analysis/` | `advanced_reports.sql`, `reports.js`, `notes.md` |
| Set 2 | `Set 2 - Bank Loan Portfolio/` | `advanced_reports.sql`, `reports.js`, `notes.md` |
| Set 3 | `Set 3 - Retail Returns and Refunds/` | `advanced_reports.sql`, `reports.js`, `notes.md` |

## What's Inside

- **Set 1 (Logistics):** 10 join queries (inner, left, full outer, self join), relational division, carrier avg delay above overall avg (`1.9231`), `IN`/`EXISTS`/`ANY`/`ALL`, 2 join rewrites, 2nd-highest cost per hub, and 3 `$lookup` pipelines.
- **Set 2 (Bank Loan Portfolio):** 10 join queries (fixed date `2026-10-14`), correlated vs uncorrelated subqueries, `EXISTS`/`NOT EXISTS` for no payment in 60 days, nested branch max query (`4,550,000.00`), and 3 `$lookup` pipelines.
- **Set 3 (Retail Returns & Refunds):** 10 join queries, `NOT IN` NULL pitfall (**0 rows**) vs `NOT EXISTS` (**2 rows**), regional `ANY`/`ALL`, 2 nested subqueries, and 3 `$lookup` pipelines.
