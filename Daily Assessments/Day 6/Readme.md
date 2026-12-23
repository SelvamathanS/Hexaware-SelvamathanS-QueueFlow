# Day 6 - Functions, Aggregation, Grouping and Joins

SQL queries target **SQL Server 2025 (T-SQL)** and JS pipelines target **MongoDB (`mongosh`)**. Both were executed locally and the real outputs are saved in each set folder (`sql_output.txt`, `sql_output.png`, and `mongo_output.txt`). Reference date used for date queries: `'2026-10-14'`.

## Sets

### Set 1 - Retail Sales Reporting
- [reports.sql](Set%201%20-%20Retail%20Sales%20Reporting/reports.sql) · [reports.js](Set%201%20-%20Retail%20Sales%20Reporting/reports.js) · [output.md](Set%201%20-%20Retail%20Sales%20Reporting/output.md)
- Real outputs: [sql_output.txt](Set%201%20-%20Retail%20Sales%20Reporting/sql_output.txt) · [sql_output.png](Set%201%20-%20Retail%20Sales%20Reporting/sql_output.png) · [mongo_output.txt](Set%201%20-%20Retail%20Sales%20Reporting/mongo_output.txt)
- Covers 8 sales queries, string/date/math formatting (`UPPER`, `CONCAT`, `DATEDIFF`, `FORMAT`, `ROUND`), `NULL` behavior in `COUNT`/`AVG`, and 3 MongoDB aggregation pipelines.

### Set 2 - Insurance Policy Reporting
- [reports.sql](Set%202%20-%20Insurance%20Policy%20Reporting/reports.sql) · [reports.js](Set%202%20-%20Insurance%20Policy%20Reporting/reports.js) · [output.md](Set%202%20-%20Insurance%20Policy%20Reporting/output.md)
- Real outputs: [sql_output.txt](Set%202%20-%20Insurance%20Policy%20Reporting/sql_output.txt) · [sql_output.png](Set%202%20-%20Insurance%20Policy%20Reporting/sql_output.png) · [mongo_output.txt](Set%202%20-%20Insurance%20Policy%20Reporting/mongo_output.txt)
- Covers 8 policy queries, age bands, masked policy numbers, `WHERE` vs `HAVING`, and 3 `claims_notes` pipelines.

### Set 3 - Telecom Usage and Billing Reporting
- [reports.sql](Set%203%20-%20Telecom%20Usage%20and%20Billing%20Reporting/reports.sql) · [reports.js](Set%203%20-%20Telecom%20Usage%20and%20Billing%20Reporting/reports.js) · [output.md](Set%203%20-%20Telecom%20Usage%20and%20Billing%20Reporting/output.md)
- Real outputs: [sql_output.txt](Set%203%20-%20Telecom%20Usage%20and%20Billing%20Reporting/sql_output.txt) · [sql_output.png](Set%203%20-%20Telecom%20Usage%20and%20Billing%20Reporting/sql_output.png) · [mongo_output.txt](Set%203%20-%20Telecom%20Usage%20and%20Billing%20Reporting/mongo_output.txt)
- Covers 8 telecom billing queries, formatted invoice labels/due dates, `NULL` effect on `SUM`/`AVG`, and 3 `usage_events` pipelines.

## How to Run
1. SQL Server: `sqlcmd -S localhost -E -C -i reports.sql`
2. MongoDB: `mongosh --file reports.js`
