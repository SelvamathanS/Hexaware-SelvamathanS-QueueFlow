# Set 1 Notes – Retail Order Fulfilment

## Cursor vs Set-Based

- `usp_FlagPendingOrders_Cursor` walks stale pending orders one row at a time using `LOCAL FAST_FORWARD` and executes a separate `INSERT` per iteration. That adds loop overhead, extra round-trips inside the engine, and more transaction log activity as row counts grow.
- The set-based `INSERT ... SELECT` expresses the same filter and projection in a single statement, letting SQL Server pick an efficient plan and write all follow-up rows together.
- On small sets like this sample, both produce identical results immediately; in production batch jobs, set-based is the default choice and cursors are reserved for logic that genuinely cannot be written as a set operation.

## Scalar / Inline TVF vs Stored Procedure

- `fn_OrderTotalWithTax` (scalar) and `fn_CustomerOrders` (inline TVF) are read-only and composable directly inside `SELECT`, `WHERE`, or `JOIN` clauses. Inline TVFs expand into the caller's query plan like parameterized views, so they generally optimize much better than multi-statement TVFs or scalar UDFs called row-by-row.
- `usp_PlaceOrder` (stored procedure) manages state changes, explicit transactions (`BEGIN TRAN` / `COMMIT` / `ROLLBACK`), locking hints (`UPDLOCK, ROWLOCK`), error handling (`TRY...CATCH` + `THROW`), and `OUTPUT` parameters. Functions are not allowed to perform side-effecting writes.

## MongoDB View vs SQL Server View

- Both are non-materialized virtual definitions evaluated when queried (no extra row/document storage unless materialized separately).
- SQL Server views are defined with `SELECT` queries, enforce schema/column hiding cleanly (e.g., hiding `cost_price` and `supplier_name`), and simple single-table views can be updatable with `WITH CHECK OPTION`.
- MongoDB views are strictly read-only aggregation pipelines (`$group`, `$project`, `$sort`, etc.) attached to a collection via `db.createView()`. They inherit indexes from the underlying collection and suit flexible status/summary aggregations over nested documents.
