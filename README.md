# Hexaware-SelvamathanS-QueueFlow

Daily assessments and project repo for Mavericks Segue 2026 (Python Track).

## Folder Structure

```text
Daily Assessments/
├── Day 1/   # Problem Solving & Data Structures - I (Python)
├── Day 2/   # Problem Solving & Data Structures - II (Python)
├── Day 5/   # Databases, Normalisation & DDL (SQL Server + MongoDB)
├── Day 6/   # Functions, Aggregation, Grouping & Joins (SQL Server + MongoDB)
├── Day 7/   # Joins, Subqueries & $lookup (SQL Server + MongoDB)
└── Day 8/   # CTEs, Window Functions & Transactions (SQL Server + MongoDB)
Project/
```

Each day folder has separate subfolders for Set 1, Set 2, and Set 3.

## Assessments

| Day | Topic | Sets |
| --- | --- | --- |
| [Day 1](Daily%20Assessments/Day%201/Readme.md) | Problem Solving & Data Structures – I | [Set 1](Daily%20Assessments/Day%201/Set%201%20-%20Retail%20Order%20Desk/notes.md) · [Set 2](Daily%20Assessments/Day%201/Set%202%20-%20Retail%20Banking%20Transaction%20Review/notes.md) · [Set 3](Daily%20Assessments/Day%201/Set%203%20-%20Hospital%20Appointment%20Desk/notes.md) |
| [Day 2](Daily%20Assessments/Day%202/Readme.md) | Problem Solving & Data Structures – II | [Set 1](Daily%20Assessments/Day%202/Set%201%20-%20E-Commerce%20Catalogue%20and%20Traffic%20Analysis/notes.md) · [Set 2](Daily%20Assessments/Day%202/Set%202%20-%20Insurance%20Claims%20Processing/notes.md) · [Set 3](Daily%20Assessments/Day%202/Set%203%20-%20Logistics%20Network%20and%20Delivery%20Windows/notes.md) |
| [Day 5](Daily%20Assessments/Day%205/Readme.md) | Normalisation & DDL | [Set 1](Daily%20Assessments/Day%205/Set%201%20-%20Retail%20Inventory%20and%20Product%20Reviews/notes.md) · [Set 2](Daily%20Assessments/Day%205/Set%202%20-%20Bank%20Branch%20Accounts%20and%20Customer%20Activity/notes.md) · [Set 3](Daily%20Assessments/Day%205/Set%203%20-%20Hospital%20Patient%20Records%20and%20Clinical%20Notes/notes.md) |
| [Day 6](Daily%20Assessments/Day%206/Readme.md) | Functions, Aggregation, Grouping & Joins | [Set 1](Daily%20Assessments/Day%206/Set%201%20-%20Retail%20Sales%20Reporting/output.md) · [Set 2](Daily%20Assessments/Day%206/Set%202%20-%20Insurance%20Policy%20Reporting/output.md) · [Set 3](Daily%20Assessments/Day%206/Set%203%20-%20Telecom%20Usage%20and%20Billing%20Reporting/output.md) |
| [Day 7](Daily%20Assessments/Day%207/Readme.md) | Joins, Subqueries & Lookups | [Set 1](Daily%20Assessments/Day%207/Set%201%20-%20Logistics%20Shipment%20Analysis/notes.md) · [Set 2](Daily%20Assessments/Day%207/Set%202%20-%20Bank%20Loan%20Portfolio/notes.md) · [Set 3](Daily%20Assessments/Day%207/Set%203%20-%20Retail%20Returns%20and%20Refunds/notes.md) |
| [Day 8](Daily%20Assessments/Day%208/Readme.md) | CTEs, Window Functions & Transactions | [Set 1](Daily%20Assessments/Day%208/Set%201%20-%20Bank%20Funds%20Transfer/notes.md) · [Set 2](Daily%20Assessments/Day%208/Set%202%20-%20Airline%20Seat%20Booking/notes.md) · [Set 3](Daily%20Assessments/Day%208/Set%203%20-%20Retail%20Inventory%20Reservation/notes.md) |

## Running the Files

```powershell
# Python (Days 1 & 2)
python "Daily Assessments/Day 1/Set 1 - Retail Order Desk/set1_retail_order_desk.py"

# SQL Server 2025
sqlcmd -S localhost -E -i "Daily Assessments/Day 5/Set 1 - Retail Inventory and Product Reviews/schema.sql"

# MongoDB 8.0
mongosh --file "Daily Assessments/Day 5/Set 1 - Retail Inventory and Product Reviews/collections.js"
```
