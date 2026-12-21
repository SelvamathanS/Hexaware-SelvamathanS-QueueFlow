# Day 8 — CTEs, Window Functions and Transactions

**Target Runtimes:** SQL Server 2025 (T-SQL) & MongoDB 8.0 (`mongosh`)  
**Topics Covered:** Correlated Subqueries · Common Table Expressions (CTEs) · Window Functions (`ROW_NUMBER`, `RANK`, `DENSE_RANK`, `LAG`, `LEAD`, `SUM() OVER`) · Transactions, ACID & Savepoints · Isolation Levels · MongoDB Multi-Document Transactions vs Single-Document Atomic Updates

## Structure

| Set | Folder | Files |
|-----|--------|-------|
| **Set 1** | `Set 1 - Bank Funds Transfer/` | `transfer.sql`, `statement_cte.sql`, `transaction.js`, `notes.md` |
| **Set 2** | `Set 2 - Airline Seat Booking/` | `booking_transaction.sql`, `ranking_report.sql`, `booking_txn.js`, `notes.md` |
| **Set 3** | `Set 3 - Retail Inventory Reservation/` | `reservation.sql`, `rank_report.sql`, `stock_update.js`, `notes.md` |

## Highlights

- **Set 1 (Bank Funds Transfer):** `dbo.usp_TransferFunds` with `BEGIN TRAN`, `COMMIT`, `ROLLBACK`, `TRY...CATCH`, `THROW`, `SET XACT_ABORT ON`, validation checks, deliberate post-debit failure proving full rollback, and `SAVE TRANSACTION FeePostingSavepoint` rolling back only fee posting while keeping the transfer. Includes monthly statement CTE (`ROW_NUMBER` + `LAG`), `READ COMMITTED` vs `SNAPSHOT` two-session timeline, and MongoDB replica-set multi-document transaction (`transaction.js`).
- **Set 2 (Airline Seat Booking):** Atomic seat reservation (`dbo.usp_BookSeat` with `UPDLOCK, HOLDLOCK`), explicit two-session concurrency walkthrough comparing `READ COMMITTED` vs `SERIALIZABLE`, `RANK()` vs `DENSE_RANK()` report with tied fares + CTE running revenue (`SUM() OVER` with `ROWS BETWEEN`), and MongoDB `booking_txn.js`.
- **Set 3 (Retail Inventory Reservation):** Atomic 2-item stock reservation (`dbo.usp_ReserveOrder2Items`) with insufficient-stock rollback proof, correlated subquery for stock below category average, Top-3-per-category CTE using `ROW_NUMBER() OVER (PARTITION BY ...)`, `LAG`/`LEAD` MoM revenue deltas, and MongoDB single-document atomic `$inc` update (`stock_update.js`).

## Local Verification

- **MongoDB `.js` syntax (`node --check`, Node.js v24.18.1):** All 3 scripts (`transaction.js`, `booking_txn.js`, `stock_update.js`) passed with zero syntax errors.
- **SQL logic & expected results (Python 3.11.9 + SQLite 3.45.1):** Verified Day 8 Set 1 rollback & savepoint balance transitions and CTE `ROW_NUMBER`/`LAG` statement table; Set 2 `RANK`/`DENSE_RANK` tied-fare output and running revenue; Set 3 valid reservation, insufficient-stock rollback, correlated subquery output, Top-3-per-category CTE, and `LAG`/`LEAD` MoM deltas.
- **Not executed live:** T-SQL-specific locking/isolation behavior (`TRY...CATCH`/`THROW`, `UPDLOCK`/`HOLDLOCK`, `SNAPSHOT` version store, `SERIALIZABLE` two-session lock waits) and MongoDB replica-set transactions require live SQL Server 2025 / MongoDB 8.0 servers.
