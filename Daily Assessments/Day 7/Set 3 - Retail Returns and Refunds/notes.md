# Day 7 — Set 3: Retail Returns and Refunds (Notes)

> **Target runtimes:** SQL Server 2025 (T-SQL) and MongoDB 8.0 (`mongosh`).  
> Query outputs below were verified logically using Python 3.11 + SQLite 3.45.1 against an identical schema and dataset.

## 1. Join & Subquery Choices (Q1–Q10)

| # | Question | Construct Used | Verified Result Summary |
|---|----------|----------------|-------------------------|
| Q1 | Products with return rate > 10% | `LEFT JOIN` + `HAVING` | `Wireless Earbuds` (`14/100 = 14.00%`), `Smart Watch` (`7/50 = 14.00%`). |
| Q2 | Customers with returns but no refund | `LEFT JOIN` (`IS NULL`) | `9 | Riya Sen | Wireless Earbuds`, `10 | Lakshmi Nair | Cotton Kurta`. |
| Q3 | Stores ranked by refund value | `LEFT JOIN` + `GROUP BY` | Delhi Galleria (`38,400`), Kochi Arcade (`24,000`), Flagship South (`22,100`), Marina Mall (`21,600`), Jaipur Plaza (`7,200`). |
| Q4 | Employees & managers | `LEFT JOIN` (self-join) | Preserves top-level `Rakesh Menon` (`None (Top Level)`). |
| Q5 | Returns by region & reason | `INNER JOIN` + `GROUP BY` | Aggregates strictly recorded returns per store region. |
| Q6 | Products with zero returns | `LEFT JOIN` (`IS NULL`) | `15 | Laptop Stand`. |
| Q7 | Store refund-to-return ratio | `LEFT JOIN` + `NULLIF` | `NULLIF(..., 0)` prevents divide-by-zero for stores with zero returns. |
| Q8 | Customers returning across multiple stores | `INNER JOIN` (self-join) | Uses `r1.store_id < r2.store_id` to emit unique store pairs. |
| Q9 | Full reconciliation of returns vs refunds | `FULL OUTER JOIN` | Surfaces both unrefunded returns (`9`, `10`) **and** goodwill refund `9` (`return_id = NULL`). |
| Q10 | Employees approving above-avg refunds | `INNER JOIN` + scalar subquery | Compares each refund against `AVG(refund_amount)`. |

## 2. Explicit Demonstration: `NOT IN` NULL Pitfall vs `NOT EXISTS`

In our seed data, `Refunds` contains refund_id `9` (`Goodwill`, `return_id = NULL`).

| Query Pattern | SQL Snippet | Rows Returned | Why |
|---------------|-------------|---------------|-----|
| **`NOT IN` (Broken)** | `WHERE r.return_id NOT IN (SELECT return_id FROM Refunds)` | **0 rows** | Expands to `r.return_id <> 1 AND ... AND r.return_id <> NULL`. Because `x <> NULL` evaluates to `UNKNOWN`, the whole `AND` chain becomes `UNKNOWN` (or `FALSE`), filtering out **every** row. |
| **`NOT IN` (Workaround)** | `WHERE r.return_id NOT IN (SELECT return_id FROM Refunds WHERE return_id IS NOT NULL)` | **2 rows** (`9 | Riya Sen`, `10 | Lakshmi Nair`) | Excludes `NULL` from the list so all comparisons return `TRUE` or `FALSE`. |
| **`NOT EXISTS` (Recommended)** | `WHERE NOT EXISTS (SELECT 1 FROM Refunds rf WHERE rf.return_id = r.return_id)` | **2 rows** (`9 | Riya Sen`, `10 | Lakshmi Nair`) | Uses two-valued row-existence logic; `rf.return_id = r.return_id` evaluating to `UNKNOWN` simply means "no match", never poisoning the entire query. |

## 3. `ANY` vs `ALL` — Store Refunds vs Other Stores in Same Region

| Store | Region | Total Refunds | `> ALL` others? | `> ANY` others? |
|-------|--------|---------------|-----------------|-----------------|
| Kochi Arcade | South | `24,000.00` | **Yes** (beats 22,100 & 21,600) | **Yes** |
| Flagship South | South | `22,100.00` | No | **Yes** (beats 21,600) |
| Marina Mall | South | `21,600.00` | No | No |
| Delhi Galleria | North | `38,400.00` | **Yes** (beats 7,200) | **Yes** |
| Jaipur Plaza | North | `7,200.00` | No | No |

## 4. Two Nested Subqueries — Expected Results

- **Nested 1 (Products with total refund > avg product refund of `22,660.00`):**
  - `11 | Smart Watch | 56,000.00`
  - `10 | Wireless Earbuds | 32,500.00`
- **Nested 2 (Highest refund store per region):**
  - `North | 4 | Delhi Galleria | 38,400.00`
  - `South | 3 | Kochi Arcade | 24,000.00`

## 5. MongoDB `$lookup` vs SQL Server Joins

| Dimension | SQL Server Joins | MongoDB `$lookup` |
|-----------|------------------|-------------------|
| **Output shape** | Flat rectangular rows (1-to-many multiplies parent rows). | Nested array inside the parent document (preserves document structure). |
| **Join type** | Supports `INNER`, `LEFT`, `RIGHT`, `FULL OUTER`, `CROSS`. | Always performs a **left outer join** (pair with `$unwind` for `INNER` semantics). |
| **Multi-table hops** | Chain joins directly in `FROM` clause. | Chain multiple `$lookup` stages (as in Pipeline 2: `returns_feedback → returns → products`). |
| **Optimizer maturity** | Cost-based optimizer picks hash, merge, or nested-loop joins automatically. | Generally executes nested-loop lookups per document; requires proper indexes on `foreignField` to stay fast. |
| **Best use case** | Complex analytical reporting, ad-hoc joins, strict FK integrity. | Operational APIs reading rich nested documents (or feedback enriched with return context). |
