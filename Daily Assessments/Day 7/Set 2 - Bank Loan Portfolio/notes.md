# Day 7 — Set 2: Bank Loan Portfolio (Notes)

> **Target runtimes:** SQL Server 2025 (T-SQL) and MongoDB 8.0 (`mongosh`).  
> Query outputs below were verified logically using Python 3.11 + SQLite 3.45.1 against an identical schema and dataset. Report anchor date: `2026-10-14` (60-day cutoff: `2026-08-15`).

## 1. Join-Selection Note (Q1–Q10)

| # | Question | Join Type | Justification |
|---|----------|-----------|---------------|
| Q1 | Loans overdue > 3 instalments | `INNER JOIN` | Every loan has a valid customer and branch; returns `1007` (6), `1004` (5), `1002` (4). |
| Q2 | Customers with loans in > 1 branch | `INNER JOIN` + `HAVING` | Filters to borrowers with `COUNT(DISTINCT branch_id) > 1` → `Aarav Sharma` (2), `Kabir Malhotra` (2). |
| Q3 | Guarantors who are also borrowers | `INNER JOIN` (self-join on `Customers`) + `EXISTS` | Joins `Customers` twice (`g` = guarantor, `b` = borrower) and checks the guarantor also appears in `Loans`. Returns all 5 guarantee records. |
| Q4 | Branches with no loans | `LEFT JOIN` (`IS NULL`) | Retains `5 | Madurai Main` despite zero loan rows. |
| Q5 | Branch total exposure | `LEFT JOIN` + `GROUP BY` | Includes `Madurai Main` with `loan_count = 0`, `total_exposure = 0.00`. |
| Q6 | Loans with zero repayments | `LEFT JOIN` (`IS NULL`) | Catches `1007 | Ritesh Gupta | 450000.00 | Delinquent`. |
| Q7 | Customers sharing the same branch | `INNER JOIN` (self-join on `Loans`) | `l1.customer_id < l2.customer_id` returns 6 unique pairs without duplicates. |
| Q8 | Repayment coverage ratio | `LEFT JOIN` + `GROUP BY` | Uses `COALESCE` so loan `1007` reports `0.00%` instead of disappearing. |
| Q9 | Borrower & guarantor summary | `LEFT JOIN` | Keeps loans with no guarantor record instead of dropping unsecured loans. |
| Q10 | Full branch-to-loan reconciliation | `FULL OUTER JOIN` | Audits both unused branches (`Madurai Main`) and any potentially orphaned loan rows. |

## 2. Correlated vs Uncorrelated Subqueries

| Aspect | Correlated Subquery (Task 2A) | Uncorrelated Subquery (Task 2B) |
|--------|-------------------------------|----------------------------------|
| **How it evaluates** | Inner query references `l.branch_id` from the outer row and is logically evaluated once per outer group. | Inner query executes once independently, returning the single scalar average of branch averages (`2,864,583.33`). |
| **Question answered** | "Does this customer's exposure at branch X exceed **branch X's own average loan**?" | "Does this customer's total portfolio exposure exceed the **bank-wide average of branch averages**?" |
| **Verified rows** | 4 rows: Aarav Sharma @ MG Road (`5,000,000`), Kabir Malhotra @ Anna Salai (`2,500,000`), Kabir Malhotra @ Connaught Place (`4,200,000`), Meera Joshi @ BKC (`6,500,000`). | 4 rows: Kabir Malhotra (`6,700,000`), Meera Joshi (`6,500,000`), Aarav Sharma (`5,600,000`), Sanjay Patel (`3,000,000`). |
| **Performance note** | Add an index on `Loans(branch_id, principal_amount)` so SQL Server can seek or rewrite as a hash aggregate join. | Cheaper by default because the derived table runs once. |

## 3. `EXISTS` / `NOT EXISTS` (No Repayment in Last 60 Days)

- **Customer-level:** `Ritesh Gupta` (id `5`) has loan `1007` and **no repayments** on or after `2026-08-15`. Note that Aarav Sharma (`1002` stale, `1001` paid `2026-10-05`) and Kabir Malhotra (`1004` stale, `1005` paid `2026-10-01`) are excluded at the customer level because another loan under their profile was paid recently.
- **Loan-level variant** (also included in `advanced_reports.sql`): catches all three stale loans (`1002`, `1004`, `1007`).

## 4. Nested Subquery — Branches With Max Loan > Bank-Wide Avg of Branch Maximums

- Branch maximums: BKC `6,500,000`, MG Road `5,000,000`, Connaught Place `4,200,000`, Anna Salai `2,500,000`.
- Bank-wide average of branch maximums: **`4,550,000.00`**.
- **Qualifying branches:**
  - `4 | BKC Branch | 6,500,000.00`
  - `1 | MG Road Branch | 5,000,000.00`

## 5. MongoDB `$lookup` Notes

- **Pipeline 1 & 2** use the concise `localField` / `foreignField` syntax to attach customer profiles and full repayment arrays.
- **Pipeline 3 (last repayment per loan)** uses the **correlated sub-pipeline** (`let` + `pipeline` with `$match`, `$sort`, `$limit: 1`). This avoids loading decades of repayment history into memory before slicing the latest entry.
- **Critical index:** Create `{ loan_id: 1, payment_date: -1 }` on `repayments` so the `$lookup` sub-pipeline uses an index scan and avoids an in-memory sort.
- **`preserveNullAndEmptyArrays: true`** in `$unwind` is the MongoDB equivalent of SQL's `LEFT JOIN` — ensuring loan `1007` (zero repayments) stays in the result with `last_payment_mode: "None"`.
