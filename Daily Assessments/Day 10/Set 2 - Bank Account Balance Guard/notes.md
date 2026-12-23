# Notes - Bank Account Balance Guard

## Batch Rollback Behavior

When the 5-account update runs through `vw_accounts_edit`, `trg_vw_accounts_guard` inspects the entire `inserted` virtual table. Because account 104 (`Savings`) would drop from `800.00` to `-200.00`, `THROW 51001` aborts the trigger and SQL Server rolls back the statement's transaction. Even the valid rows (101, 102, 103, and Current account 105) remain untouched.

## Nesting Limits and Recursion Prevention

- **32-level nesting limit:** SQL Server allows triggers to fire other triggers (or themselves) up to 32 levels deep. Reaching level 33 aborts the statement with an error.
- **`TRIGGER_NESTLEVEL()` guard:** Checking `IF TRIGGER_NESTLEVEL() > 1 RETURN;` stops `trg_recursive_demo` on re-entry even when `RECURSIVE_TRIGGERS` is `ON`.
- **Database and server controls:**
  - `ALTER DATABASE Day10BankBalanceGuardDB SET RECURSIVE_TRIGGERS OFF;` disables direct self-recursion at the database level.
  - `EXEC sp_configure 'nested triggers', 0; RECONFIGURE;` disables trigger-to-trigger nesting across the instance (typically left to DBAs because it affects every database on the server).

## Hidden Side Effects

Triggers fire automatically during DML, so a developer writing a simple `UPDATE` or `DELETE` may not expect extra rows written to `transaction_audit` or another table being touched inside `trg_recursive_demo`. Keeping triggers small and documenting them clearly avoids surprising failures and lock contention.

## MongoDB Change Streams Note

`watch()` in `watch_alerts.js` listens to `day10_bank_guard.fraud_alerts` asynchronously using the oplog. It requires a MongoDB replica set (or `mongos`) and only fires after an alert insert has already committed.
