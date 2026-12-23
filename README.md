# Hexaware-SelvamathanS-QueueFlow

My daily assessments and project work for Mavericks Segue 2026 (Python Track).

All 10 days are organized below with separate folders for Set 1, Set 2, and Set 3. The Python scripts were run directly in the terminal, the SQL scripts were tested on local SQL Server 2025, and the MongoDB scripts were run on local MongoDB 9.0.9 using `mongosh`.

## Days

| Day | Topic | Sets |
| --- | --- | --- |
| [Day 1](Daily%20Assessments/Day%201/Readme.md) | Problem Solving & Data Structures – I (Python) | [Set 1](Daily%20Assessments/Day%201/Set%201%20-%20Retail%20Order%20Desk/notes.md) · [Set 2](Daily%20Assessments/Day%201/Set%202%20-%20Retail%20Banking%20Transaction%20Review/notes.md) · [Set 3](Daily%20Assessments/Day%201/Set%203%20-%20Hospital%20Appointment%20Desk/notes.md) |
| [Day 2](Daily%20Assessments/Day%202/Readme.md) | Problem Solving & Data Structures – II (Python) | [Set 1](Daily%20Assessments/Day%202/Set%201%20-%20E-Commerce%20Catalogue%20and%20Traffic%20Analysis/notes.md) · [Set 2](Daily%20Assessments/Day%202/Set%202%20-%20Insurance%20Claims%20Processing/notes.md) · [Set 3](Daily%20Assessments/Day%202/Set%203%20-%20Logistics%20Network%20and%20Delivery%20Windows/notes.md) |
| [Day 3](Daily%20Assessments/Day%203/Readme.md) | Agile & Scrum – Backlog Workshop | [Set 1](Daily%20Assessments/Day%203/Set%201%20-%20Online%20Grocery%20Delivery%20Application/backlog.md) · [Set 2](Daily%20Assessments/Day%203/Set%202%20-%20Insurance%20Claims%20Portal/backlog.md) · [Set 3](Daily%20Assessments/Day%203/Set%203%20-%20Hospital%20Appointment%20Booking%20Application/backlog.md) |
| [Day 4](Daily%20Assessments/Day%204/Readme.md) | Doing Scrum – Sprint Simulation | [Set 1](Daily%20Assessments/Day%204/Set%201%20-%20Digital%20Wallet%20Application%20-%20Mid-Sprint%20Change/sprint_simulation.md) · [Set 2](Daily%20Assessments/Day%204/Set%202%20-%20Airline%20Web%20Check-in%20-%20Blocked%20Dependency/sprint_plan.md) · [Set 3](Daily%20Assessments/Day%204/Set%203%20-%20E-Learning%20Platform%20-%20Scope%20Change%20Handling/sprint_plan.md) |
| [Day 5](Daily%20Assessments/Day%205/Readme.md) | Databases, Normalisation & DDL (MSSQL + MongoDB) | [Set 1](Daily%20Assessments/Day%205/Set%201%20-%20Retail%20Inventory%20and%20Product%20Reviews/notes.md) · [Set 2](Daily%20Assessments/Day%205/Set%202%20-%20Bank%20Branch%20Accounts%20and%20Customer%20Activity/notes.md) · [Set 3](Daily%20Assessments/Day%205/Set%203%20-%20Hospital%20Patient%20Records%20and%20Clinical%20Notes/notes.md) |
| [Day 6](Daily%20Assessments/Day%206/Readme.md) | Functions, Aggregation, Grouping & Joins (MSSQL + MongoDB) | [Set 1](Daily%20Assessments/Day%206/Set%201%20-%20Retail%20Sales%20Reporting/output.md) · [Set 2](Daily%20Assessments/Day%206/Set%202%20-%20Insurance%20Policy%20Reporting/output.md) · [Set 3](Daily%20Assessments/Day%206/Set%203%20-%20Telecom%20Usage%20and%20Billing%20Reporting/output.md) |
| [Day 7](Daily%20Assessments/Day%207/Readme.md) | Joins, Subqueries & Lookups (MSSQL + MongoDB) | [Set 1](Daily%20Assessments/Day%207/Set%201%20-%20Logistics%20Shipment%20Analysis/notes.md) · [Set 2](Daily%20Assessments/Day%207/Set%202%20-%20Bank%20Loan%20Portfolio/notes.md) · [Set 3](Daily%20Assessments/Day%207/Set%203%20-%20Retail%20Returns%20and%20Refunds/notes.md) |
| [Day 8](Daily%20Assessments/Day%208/Readme.md) | CTEs, Window Functions & Transactions (MSSQL + MongoDB) | [Set 1](Daily%20Assessments/Day%208/Set%201%20-%20Bank%20Funds%20Transfer/notes.md) · [Set 2](Daily%20Assessments/Day%208/Set%202%20-%20Airline%20Seat%20Booking/notes.md) · [Set 3](Daily%20Assessments/Day%208/Set%203%20-%20Retail%20Inventory%20Reservation/notes.md) |
| [Day 9](Daily%20Assessments/Day%209/Readme.md) | Views, Stored Procedures, Functions & Cursors (MSSQL + MongoDB) | [Set 1](Daily%20Assessments/Day%209/Set%201%20-%20Retail%20Order%20Fulfilment/notes.md) · [Set 2](Daily%20Assessments/Day%209/Set%202%20-%20Insurance%20Premium%20Processing/notes.md) · [Set 3](Daily%20Assessments/Day%209/Set%203%20-%20Telecom%20Low-Balance%20Follow-up/notes.md) |
| [Day 10](Daily%20Assessments/Day%2010/Readme.md) | Triggers & Change Detection (MSSQL + MongoDB) | [Set 1](Daily%20Assessments/Day%2010/Set%201%20-%20Retail%20Price%20Change%20Audit/notes.md) · [Set 2](Daily%20Assessments/Day%2010/Set%202%20-%20Bank%20Account%20Balance%20Guard/notes.md) · [Set 3](Daily%20Assessments/Day%2010/Set%203%20-%20Hospital%20Bed%20Capacity%20Control/notes.md) |

## Quick Commands

```powershell
# Python (Days 1 & 2)
python "Daily Assessments/Day 1/Set 1 - Retail Order Desk/set1_retail_order_desk.py"

# SQL Server 2025 (Days 5-10)
sqlcmd -S localhost -E -C -i "Daily Assessments/Day 9/Set 1 - Retail Order Fulfilment/views.sql"

# MongoDB (Days 5-10)
mongosh --file "Daily Assessments/Day 9/Set 1 - Retail Order Fulfilment/mongo_view.js"
```

## Notes
- Every Python and SQL folder has real output saved (`output.txt`, `sql_output.txt`) along with a PNG screenshot (`output.png`, `sql_output.png`).
- MongoDB outputs are saved in `mongo_output.txt` (change streams in Day 10 and multi-doc transactions in Day 8 require a replica set).
- Day 3 includes rendered board images (`jira_board.png`) built from each `jira_board.csv`, and Day 4 Set 1 includes `burndown_chart.png` plotted from `burndown.csv`.
