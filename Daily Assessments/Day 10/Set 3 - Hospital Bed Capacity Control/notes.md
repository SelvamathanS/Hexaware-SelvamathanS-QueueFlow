# Notes - Hospital Bed Capacity Control

## Multi-Row Insert Rollback Behavior

SQL Server fires `AFTER` triggers once per statement (not once per row) and runs them inside the same implicit transaction as the statement itself. In the multi-row test:

- `Pediatrics` has 1 free bed (`2/3`), so adding `Baby Aarav` alone is valid.
- `General` is already full (`5/5`), so adding `Suresh Babu` pushes it to `6/5`.

`trg_block_full_ward` groups `inserted` by `ward_id`, sees that `General` exceeds `capacity`, and executes `THROW 52001`. That rolls back the entire `INSERT` statement atomically — so `Baby Aarav` is also rolled back, `Pediatrics` stays at `2/3`, and neither row appears in `admissions` or `admission_audit`.

## CHECK Constraint vs Stored Procedure vs Trigger

- **`CHECK` constraint:** Best for enforcing `occupied_beds <= capacity` directly on `dbo.wards` itself (single-row rule, zero hidden logic, impossible to bypass with a direct `UPDATE` on `wards`). It cannot count incoming rows across `dbo.admissions`, so it cannot replace the admission logic on its own.
- **Stored procedure:** Usually the cleanest choice for bed admissions in production. One explicit transaction can lock the target `wards` row (`UPDLOCK`), validate capacity, insert into `admissions`, increment `occupied_beds`, and return a clear status code — without hidden trigger side effects.
- **Trigger:** Useful when multiple ad-hoc tools or legacy apps insert directly into `admissions` and you need a database-wide safety net and automatic audit trail regardless of caller.

## MongoDB Change Streams Note

`watch_wards.js` filters for `insert` events with `fullDocument.severity === "critical"` on `day10_hospital_beds.ward_alerts`. Because change streams rely on the oplog, they require a MongoDB replica set (or `mongos`) and react asynchronously after the alert document is written.
