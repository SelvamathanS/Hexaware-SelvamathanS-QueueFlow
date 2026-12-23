# Set 3 Notes – Telecom Low-Balance Follow-up

## Cursor vs Set-Based Timing

`views.sql` seeds 1,500 subscribers (1,000 Prepaid, 500 Postpaid) with roughly 500 Prepaid subscribers below balance `50.00`. `cursor.sql` inserts a low-balance notification for each qualifying subscriber using both a `LOCAL FAST_FORWARD` cursor and a single set-based `INSERT ... SELECT`, timing each run with `SYSDATETIME()` and `DATEDIFF(MILLISECOND, ...)`.

| Method | Rows Inserted | Elapsed Time (ms) |
| --- | ---: | ---: |
| Cursor | 500 | 175 ms |
| SetBased | 500 | 18 ms |

On the live SQL Server 2025 run, the set-based `INSERT ... SELECT` finished **9.7x faster** than the cursor (`18 ms` vs `175 ms` for 500 rows).

In SQL Server, the cursor incurs per-row `FETCH` overhead plus one `INSERT` statement and transaction log flush per iteration, whereas the set-based `INSERT ... SELECT` processes the entire qualifying batch in a single execution plan and batch write. On larger subscriber tables (tens or hundreds of thousands of rows), that gap widens quickly.

## Functions vs Stored Procedure

- `fn_ValidityDaysLeft` (scalar) computes remaining validity days clamped at `0` for expired subscribers.
- `fn_LastFiveRecharges` (inline TVF) returns the latest 5 recharge records and can be queried or joined via `CROSS APPLY` just like a parameterized view.
- `usp_Recharge` (stored procedure) enforces input and business checks (positive amount, active plan), updates balance and writes `recharge_history` atomically inside a transaction, rolls back on error, and returns `@NewBalance OUTPUT`.

## MongoDB View vs SQL Server View

- `vw_prepaid_subscribers` provides row-level filtering over normalized tables to hide Postpaid accounts, while `vw_recharge_summary` aggregates historical recharge totals.
- `vw_unread_counts_per_subscriber` in MongoDB runs a read-only aggregation pipeline (`$match` -> `$group` -> `$project` -> `$sort`) over `notification_log` on query, producing per-subscriber unread counts without maintaining a separate summary collection.
