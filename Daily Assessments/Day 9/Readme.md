# Day 9 – Views, Stored Procedures, Functions and Cursors

SQL Server 2025 and MongoDB 8.0 exercises covering views (`WITH CHECK OPTION` and column/row masking), transactional stored procedures, scalar and inline table-valued functions, cursors vs set-based rewrites, and MongoDB aggregation views.

Each set uses its own SQL Server database and MongoDB database so nothing collides with earlier days.

## Structure

- [Set 1 – Retail Order Fulfilment](Set%201%20-%20Retail%20Order%20Fulfilment/)
  - DBs: `Day9RetailFulfilmentDB` / `day9_retail_fulfilment`
  - Files: [views.sql](Set%201%20-%20Retail%20Order%20Fulfilment/views.sql), [procedures.sql](Set%201%20-%20Retail%20Order%20Fulfilment/procedures.sql), [cursor.sql](Set%201%20-%20Retail%20Order%20Fulfilment/cursor.sql), [mongo_view.js](Set%201%20-%20Retail%20Order%20Fulfilment/mongo_view.js), [notes.md](Set%201%20-%20Retail%20Order%20Fulfilment/notes.md)
  - Outputs: [sql_output.txt](Set%201%20-%20Retail%20Order%20Fulfilment/sql_output.txt) · [sql_output.png](Set%201%20-%20Retail%20Order%20Fulfilment/sql_output.png) · [mongo_output.txt](Set%201%20-%20Retail%20Order%20Fulfilment/mongo_output.txt)
- [Set 2 – Insurance Premium Processing](Set%202%20-%20Insurance%20Premium%20Processing/)
  - DBs: `Day9InsuranceRenewalDB` / `day9_insurance_renewal`
  - Files: [views.sql](Set%202%20-%20Insurance%20Premium%20Processing/views.sql), [procedures.sql](Set%202%20-%20Insurance%20Premium%20Processing/procedures.sql), [cursor.sql](Set%202%20-%20Insurance%20Premium%20Processing/cursor.sql), [mongo_view.js](Set%202%20-%20Insurance%20Premium%20Processing/mongo_view.js), [notes.md](Set%202%20-%20Insurance%20Premium%20Processing/notes.md)
  - Outputs: [sql_output.txt](Set%202%20-%20Insurance%20Premium%20Processing/sql_output.txt) · [sql_output.png](Set%202%20-%20Insurance%20Premium%20Processing/sql_output.png) · [mongo_output.txt](Set%202%20-%20Insurance%20Premium%20Processing/mongo_output.txt)
- [Set 3 – Telecom Low-Balance Follow-up](Set%203%20-%20Telecom%20Low-Balance%20Follow-up/)
  - DBs: `Day9TelecomBalanceDB` / `day9_telecom_balance`
  - Files: [views.sql](Set%203%20-%20Telecom%20Low-Balance%20Follow-up/views.sql), [procedures.sql](Set%203%20-%20Telecom%20Low-Balance%20Follow-up/procedures.sql), [cursor.sql](Set%203%20-%20Telecom%20Low-Balance%20Follow-up/cursor.sql), [mongo_view.js](Set%203%20-%20Telecom%20Low-Balance%20Follow-up/mongo_view.js), [notes.md](Set%203%20-%20Telecom%20Low-Balance%20Follow-up/notes.md)
  - Outputs: [sql_output.txt](Set%203%20-%20Telecom%20Low-Balance%20Follow-up/sql_output.txt) · [sql_output.png](Set%203%20-%20Telecom%20Low-Balance%20Follow-up/sql_output.png) · [mongo_output.txt](Set%203%20-%20Telecom%20Low-Balance%20Follow-up/mongo_output.txt)

## How to Run

For each set, run the SQL scripts in order against SQL Server using `sqlcmd`:

1. `views.sql` (creates the database, schema, seed data, and views)
2. `procedures.sql` (creates functions, stored procedures, and runs sample tests)
3. `cursor.sql` (runs both cursor and set-based approaches and compares results)

Run the MongoDB view script with `mongosh`:

```bash
mongosh --file "Set 1 - Retail Order Fulfilment/mongo_view.js"
mongosh --file "Set 2 - Insurance Premium Processing/mongo_view.js"
mongosh --file "Set 3 - Telecom Low-Balance Follow-up/mongo_view.js"
```

All scripts are safe to re-run from scratch.
