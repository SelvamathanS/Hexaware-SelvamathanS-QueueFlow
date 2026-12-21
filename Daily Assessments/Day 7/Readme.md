# Day 7 — Joins, Subqueries and Lookups

**Target Runtimes:** SQL Server 2025 (T-SQL) & MongoDB 8.0 (`mongosh`)  
**Topics Covered:** Equi & Self Joins · Subqueries (`IN`, `EXISTS`, `ANY`, `ALL`) · Relational Division · Nested Subqueries · `NOT IN` NULL Pitfall · MongoDB `$lookup`

## Structure

| Set | Folder | Files |
|-----|--------|-------|
| **Set 1** | `Set 1 - Logistics Shipment Analysis/` | `advanced_reports.sql`, `reports.js`, `notes.md` |
| **Set 2** | `Set 2 - Bank Loan Portfolio/` | `advanced_reports.sql`, `reports.js`, `notes.md` |
| **Set 3** | `Set 3 - Retail Returns and Refunds/` | `advanced_reports.sql`, `reports.js`, `notes.md` |

## Highlights

- **Set 1 (Logistics):** Self-contained T-SQL schema + seed, 10 join queries (`INNER`, `LEFT`, `FULL OUTER`, self-join), relational division ("customers who shipped to every hub"), carriers with avg delay above overall avg (`1.9231`), `IN`/`EXISTS`/`ANY`/`ALL` subqueries, 2 join rewrites verified identical, nested 2nd-highest cost per origin hub, and 3 MongoDB `$lookup` pipelines.
- **Set 2 (Bank Loan Portfolio):** Self-contained T-SQL schema + seed (anchored to `'2026-10-14'`), 10 join queries including overdue > 3 instalments, multi-branch borrowers, guarantor-borrower self-join, and branches with no loans; correlated vs uncorrelated exposure subqueries; `EXISTS`/`NOT EXISTS` for no repayment in last 60 days; nested subquery for branches exceeding average branch maximum (`4,550,000.00`); and 3 MongoDB `$lookup` pipelines including last repayment per loan via correlated `$lookup` sub-pipeline.
- **Set 3 (Retail Returns & Refunds):** Self-contained T-SQL schema + seed with an intentional `NULL` `return_id` goodwill refund demonstrating `NOT IN` returning **0 rows** vs `NOT EXISTS` returning the **2** unrefunded returns; regional `ANY`/`ALL` comparisons; 2 nested subqueries with expected results; and 3 MongoDB `$lookup` pipelines on `returns_feedback`.

## Local Verification

- **MongoDB `.js` syntax (`node --check`, Node.js v24.18.1):** All 3 `reports.js` files passed with zero syntax errors. (`db.getSiblingDB()` is used instead of shell-only `use <db>` so scripts remain valid JavaScript as well as valid `mongosh`.)
- **SQL logic & expected results (Python 3.11.9 + SQLite 3.45.1):** Verified all schemas, seed datasets, joins (emulating `FULL OUTER JOIN` via `LEFT JOIN ... UNION ALL`), relational division, `IN`/`EXISTS` vs join rewrite equivalence, `NOT IN` NULL pitfall vs `NOT EXISTS`, nested subqueries, and `ANY`/`ALL` region thresholds.
- **Not executed live:** Full T-SQL batches (`GO`, `FULL OUTER JOIN`, native `ANY`/`ALL`, SQL Server `DECIMAL` casting) and MongoDB `mongosh` pipelines require a live SQL Server 2025 / MongoDB 8.0 server.
