# Notes - Retail Price Change Audit

## Design Choice on Rejected Rows

In `trg_vw_product_price_guard`, using `THROW` inside the `INSTEAD OF UPDATE` trigger would roll back the statement's implicit transaction, erasing the row just inserted into `rejected_price_changes`. Instead, the trigger logs below-cost attempts, prints a warning, and applies only the valid rows (`selling_price >= cost_price`) to `product_price`. That keeps both the audit log (`price_audit`) and the rejection evidence (`rejected_price_changes`) durable.

## Two Risks of Triggers

1. **Hidden logic:** Anyone reading an `UPDATE` statement on `product_price` or `vw_product_price_edit` does not immediately see that extra inserts or row filtering happen behind the scenes. Debugging gets harder when developers forget triggers exist.
2. **Cascading and performance overhead:** `trg_vw_product_price_guard` updates `product_price`, which fires `trg_product_price_audit`. On large bulk price imports, row work, extra log writes, and nested firing slow down the statement and hold locks longer.

## When Application Code Is Better

Dynamic promotional pricing workflows (for example, temporary flash-sale approvals that notify a manager on Slack and apply coupon-specific discounts below base price) belong in application code or a service layer rather than a trigger. Triggers should stay focused on strict data invariants and lightweight auditing, not external calls or complex user-facing workflows.

## MongoDB Change Streams vs SQL Server Triggers

- **Replica set requirement:** `watch()` reads from the MongoDB oplog, so it requires a replica set or sharded cluster (`mongos`). It will not run against a standalone `mongod`.
- **Execution timing:** SQL Server triggers run **synchronously** inside the write transaction and can block or roll back the change. MongoDB change streams are **asynchronous** listeners that react after a write is committed (they cannot reject the write).
- **Before-images:** SQL Server provides `deleted` automatically. MongoDB needs `fullDocumentBeforeChange: "whenAvailable"` (plus collection-level `changeStreamPreAndPostImages`) to inspect the old price on updates.
