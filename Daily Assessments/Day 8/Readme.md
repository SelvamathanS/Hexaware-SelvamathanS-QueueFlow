# Day 8 - CTEs, Window Functions and Transactions

All SQL scripts target **SQL Server 2025 (T-SQL)** and were tested live (`6/6` passed after fixing savepoint `XACT_ABORT` handling in Set 1 and giving Set 3 its own DB name `RetailReservationDB`). MongoDB scripts were run as-is via `mongosh` and their real outputs are saved in `mongo_output.txt`.

## Sets

| Set | Folder | Files | Outputs |
| --- | --- | --- | --- |
| Set 1 | Bank Funds Transfer | [transfer.sql](Set%201%20-%20Bank%20Funds%20Transfer/transfer.sql) · [statement_cte.sql](Set%201%20-%20Bank%20Funds%20Transfer/statement_cte.sql) · [transaction.js](Set%201%20-%20Bank%20Funds%20Transfer/transaction.js) · [notes.md](Set%201%20-%20Bank%20Funds%20Transfer/notes.md) | [sql_output.txt](Set%201%20-%20Bank%20Funds%20Transfer/sql_output.txt) · [sql_output.png](Set%201%20-%20Bank%20Funds%20Transfer/sql_output.png) · [mongo_output.txt](Set%201%20-%20Bank%20Funds%20Transfer/mongo_output.txt) |
| Set 2 | Airline Seat Booking | [booking_transaction.sql](Set%202%20-%20Airline%20Seat%20Booking/booking_transaction.sql) · [ranking_report.sql](Set%202%20-%20Airline%20Seat%20Booking/ranking_report.sql) · [booking_txn.js](Set%202%20-%20Airline%20Seat%20Booking/booking_txn.js) · [notes.md](Set%202%20-%20Airline%20Seat%20Booking/notes.md) | [sql_output.txt](Set%202%20-%20Airline%20Seat%20Booking/sql_output.txt) · [sql_output.png](Set%202%20-%20Airline%20Seat%20Booking/sql_output.png) · [mongo_output.txt](Set%202%20-%20Airline%20Seat%20Booking/mongo_output.txt) |
| Set 3 | Retail Inventory Reservation | [reservation.sql](Set%203%20-%20Retail%20Inventory%20Reservation/reservation.sql) · [rank_report.sql](Set%203%20-%20Retail%20Inventory%20Reservation/rank_report.sql) · [stock_update.js](Set%203%20-%20Retail%20Inventory%20Reservation/stock_update.js) · [notes.md](Set%203%20-%20Retail%20Inventory%20Reservation/notes.md) | [sql_output.txt](Set%203%20-%20Retail%20Inventory%20Reservation/sql_output.txt) · [sql_output.png](Set%203%20-%20Retail%20Inventory%20Reservation/sql_output.png) · [mongo_output.txt](Set%203%20-%20Retail%20Inventory%20Reservation/mongo_output.txt) |

## Quick Summary
- **Set 1 (Bank Transfer):** `usp_TransferFunds` with `TRY...CATCH`/`THROW`, rollback proof, and `SAVE TRANSACTION FeePostingSavepoint`; monthly statement CTE with `ROW_NUMBER`/`LAG`; `READ COMMITTED` vs `SNAPSHOT` notes; MongoDB multi-doc transaction script.
- **Set 2 (Airline Booking):** `usp_BookSeat` using `UPDLOCK, HOLDLOCK`, two-session isolation walkthrough, `RANK`/`DENSE_RANK` + running revenue (`SUM() OVER`), and MongoDB booking transaction script.
- **Set 3 (Inventory Reservation):** `usp_ReserveOrder2Items` with insufficient-stock rollback proof, correlated subquery below category average, Top-3-per-category CTE (`ROW_NUMBER`), `LAG`/`LEAD` MoM revenue change, and single-doc atomic `$inc` update.

> Note on MongoDB Set 1 & Set 2: local MongoDB runs in standalone mode (`NoReplicationEnabled`) and the `.js` scripts were kept untouched as requested; `stock_update.js` in Set 3 runs cleanly.
