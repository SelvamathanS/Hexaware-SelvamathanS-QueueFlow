# Day 10 - Triggers and Change Detection

SQL Server 2025 DML triggers (`AFTER` and `INSTEAD OF`) paired with MongoDB 8.0 change stream listeners (`watch()`).

Each set uses its own database name so nothing collides with earlier days.

## Sets

- [Set 1 - Retail Price Change Audit](./Set%201%20-%20Retail%20Price%20Change%20Audit/) (`Day10RetailPriceAuditDB` / `day10_retail_price_audit.products`)
  - [triggers.sql](./Set%201%20-%20Retail%20Price%20Change%20Audit/triggers.sql): `AFTER UPDATE` price audit trigger and `INSTEAD OF UPDATE` below-cost guard view trigger.
  - [test_evidence.sql](./Set%201%20-%20Retail%20Price%20Change%20Audit/test_evidence.sql): single valid update, below-cost attempt, mixed multi-row update, and table verification queries.
  - [watch_changes.js](./Set%201%20-%20Retail%20Price%20Change%20Audit/watch_changes.js): `mongosh` change stream watching `insert`/`update` price changes.
  - [notes.md](./Set%201%20-%20Retail%20Price%20Change%20Audit/notes.md): trigger risks, app-code alternative, and change stream notes.
  - Outputs: [sql_output.txt](./Set%201%20-%20Retail%20Price%20Change%20Audit/sql_output.txt) · [sql_output.png](./Set%201%20-%20Retail%20Price%20Change%20Audit/sql_output.png) · [mongo_output.txt](./Set%201%20-%20Retail%20Price%20Change%20Audit/mongo_output.txt)

- [Set 2 - Bank Account Balance Guard](./Set%202%20-%20Bank%20Account%20Balance%20Guard/) (`Day10BankBalanceGuardDB` / `day10_bank_guard.fraud_alerts`)
  - [triggers.sql](./Set%202%20-%20Bank%20Account%20Balance%20Guard/triggers.sql): `AFTER INSERT, UPDATE, DELETE` transaction audit trigger, `INSTEAD OF UPDATE` Savings balance guard, and `TRIGGER_NESTLEVEL()` recursion guard demo.
  - [test_evidence.sql](./Set%202%20-%20Bank%20Account%20Balance%20Guard/test_evidence.sql): DML audit checks, 5-account batch rollback test, and recursive trigger stop test.
  - [watch_alerts.js](./Set%202%20-%20Bank%20Account%20Balance%20Guard/watch_alerts.js): `mongosh` change stream printing new fraud alerts.
  - [notes.md](./Set%202%20-%20Bank%20Account%20Balance%20Guard/notes.md): nesting limits, recursion prevention, hidden side effects, and batch rollback behavior.
  - Outputs: [sql_output.txt](./Set%202%20-%20Bank%20Account%20Balance%20Guard/sql_output.txt) · [sql_output.png](./Set%202%20-%20Bank%20Account%20Balance%20Guard/sql_output.png) · [mongo_output.txt](./Set%202%20-%20Bank%20Account%20Balance%20Guard/mongo_output.txt)

- [Set 3 - Hospital Bed Capacity Control](./Set%203%20-%20Hospital%20Bed%20Capacity%20Control/) (`Day10HospitalBedDB` / `day10_hospital_beds.ward_alerts`)
  - [triggers.sql](./Set%203%20-%20Hospital%20Bed%20Capacity%20Control/triggers.sql): set-based `AFTER INSERT` capacity guard trigger and `AFTER INSERT, UPDATE, DELETE` admission audit trigger.
  - [test_evidence.sql](./Set%203%20-%20Hospital%20Bed%20Capacity%20Control/test_evidence.sql): valid General admission, blocked ICU admission, multi-row rollback test, and update/delete audit checks.
  - [watch_wards.js](./Set%203%20-%20Hospital%20Bed%20Capacity%20Control/watch_wards.js): `mongosh` change stream filtering critical ward alerts.
  - [notes.md](./Set%203%20-%20Hospital%20Bed%20Capacity%20Control/notes.md): multi-row rollback explanation and `CHECK` constraint vs stored procedure vs trigger comparison.
  - Outputs: [sql_output.txt](./Set%203%20-%20Hospital%20Bed%20Capacity%20Control/sql_output.txt) · [sql_output.png](./Set%203%20-%20Hospital%20Bed%20Capacity%20Control/sql_output.png) · [mongo_output.txt](./Set%203%20-%20Hospital%20Bed%20Capacity%20Control/mongo_output.txt)

## How to Run

SQL Server 2025 (per set, run `triggers.sql` first, then `test_evidence.sql`):

```powershell
sqlcmd -S localhost -E -i "Set 1 - Retail Price Change Audit\triggers.sql"
sqlcmd -S localhost -E -i "Set 1 - Retail Price Change Audit\test_evidence.sql"
```

MongoDB 8.0 (`mongosh`, requires a replica set or `mongos`):

```powershell
mongosh "mongodb://localhost:27017/?replicaSet=rs0" --file "Set 1 - Retail Price Change Audit\watch_changes.js"
```
