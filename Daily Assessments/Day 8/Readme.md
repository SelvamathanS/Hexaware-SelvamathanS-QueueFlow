# Day 8 - CTEs, Window Functions and Transactions

Scripts target SQL Server 2025 (T-SQL) and MongoDB 8.0 (`mongosh`); no live server is installed locally.

## Files

| Set | Folder | Files |
|-----|--------|-------|
| Set 1 | `Set 1 - Bank Funds Transfer/` | `transfer.sql`, `statement_cte.sql`, `transaction.js`, `notes.md` |
| Set 2 | `Set 2 - Airline Seat Booking/` | `booking_transaction.sql`, `ranking_report.sql`, `booking_txn.js`, `notes.md` |
| Set 3 | `Set 3 - Retail Inventory Reservation/` | `reservation.sql`, `rank_report.sql`, `stock_update.js`, `notes.md` |

## What's Inside

- **Set 1 (Bank Funds Transfer):** `usp_TransferFunds` with `BEGIN TRAN`/`COMMIT`/`ROLLBACK`, `TRY...CATCH`/`THROW`, rollback test, and `FeePostingSavepoint`; statement CTE (`ROW_NUMBER`, `LAG`); `READ COMMITTED` vs `SNAPSHOT` timeline; MongoDB multi-doc txn (`transaction.js`).
- **Set 2 (Airline Seat Booking):** `usp_BookSeat` with `UPDLOCK, HOLDLOCK`, two-session `READ COMMITTED` vs `SERIALIZABLE` walkthrough, `RANK()` vs `DENSE_RANK()` report with running revenue (`SUM() OVER`), and MongoDB `booking_txn.js`.
- **Set 3 (Retail Inventory Reservation):** `usp_ReserveOrder2Items` with insufficient-stock rollback test, correlated subquery below category avg, Top-3-per-category CTE (`ROW_NUMBER`), `LAG`/`LEAD` MoM revenue change, and single-doc atomic `$inc` (`stock_update.js`).
