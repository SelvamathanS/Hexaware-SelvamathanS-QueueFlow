# Set 2 Notes – Insurance Premium Processing

## Cursor vs Set-Based

- The cursor version iterates overdue `'Active'` policies one row at a time, issuing separate `UPDATE` and `INSERT` statements per policy into `policies` and `status_log`.
- The set-based rewrite updates every overdue policy in one `UPDATE` statement, captures `deleted.policy_id` and `deleted.status` via `OUTPUT ... INTO` a table variable (avoiding SQL Server's restriction on `OUTPUT INTO` directly targeting a table with a foreign key), and bulk-inserts all audit entries into `status_log` inside one transaction.
- Both approaches log the exact same overdue policies; the set-based form is cleaner, atomic, and scales far better during month-end batch runs.

## Functions vs Stored Procedure

- `fn_PremiumWithNoClaimDiscount` is a scalar function encapsulating the NCB pricing rule so both `usp_RenewPolicy` and `fn_AgentRenewalQuotes` reuse one source of truth.
- `fn_AgentRenewalQuotes` is an inline table-valued function that returns upcoming quotes for a single agent and can be filtered or joined directly in `SELECT` statements. Note that referencing a scalar UDF inside an inline TVF can hurt performance on large policy tables unless SQL Server 2019+ scalar UDF inlining applies.
- `usp_RenewPolicy` owns the workflow rules that cannot live in a function: locking the policy row, rejecting lapsed policies and pending claims, updating `policies`, writing `renewal_audit`, rolling back on failure, and returning output values.

## MongoDB View vs SQL Server View

- `vw_policy_due` in SQL Server enforces relational joins across `policies`, `customers`, and `agents` while shielding PII columns (`aadhaar_last4`, `pan_masked`) from downstream reporting users.
- `vw_unresolved_complaints` in MongoDB filters and projects flexible communication documents through an aggregation pipeline (`$match`, `$project`, `$sort`). Like SQL Server views, it stores no duplicated documents and always reflects the latest state of `customer_communications`.
