# Hexaware-SelvamathanS-QueueFlow

Mavericks Segue 2026 — Python Track Daily Assessments and Project repository for **Selvamathan S**.

## Repository Structure

```text
Hexaware-SelvamathanS-QueueFlow/
├── README.md
├── Project/
│   └── Readme.md
└── Daily Assessments/
    ├── Day 1/   # Problem Solving Techniques & Data Structures – I (Python)
    ├── Day 2/   # Problem Solving Techniques & Data Structures – II (Python)
    ├── Day 5/   # Databases, Normalisation & Data Definition (SQL Server 2025 + MongoDB 8.0)
    ├── Day 6/   # Functions, Aggregation, Grouping & Joins (SQL Server 2025 + MongoDB 8.0)
    ├── Day 7/   # Joins, Subqueries & Lookups (SQL Server 2025 + MongoDB 8.0)
    └── Day 8/   # CTEs, Window Functions & Transactions (SQL Server 2025 + MongoDB 8.0)
```

> Each day folder contains separate folders for **Set 1**, **Set 2**, and **Set 3**, with all required source files, scripts, execution outputs/expected result tables, ER/graph diagrams, and analysis notes specified in the assignment documents.

---

## Daily Assessments Index

### Python Track — Problem Solving & Data Structures

| Day | Topic | Sets | Deliverables |
| --- | --- | --- | --- |
| [Day 1](Daily%20Assessments/Day%201/Readme.md) | Problem Solving Techniques and Data Structures – I | [Set 1 — Retail Order Desk](Daily%20Assessments/Day%201/Set%201%20-%20Retail%20Order%20Desk/notes.md) · [Set 2 — Retail Banking Transaction Review](Daily%20Assessments/Day%201/Set%202%20-%20Retail%20Banking%20Transaction%20Review/notes.md) · [Set 3 — Hospital Appointment Desk](Daily%20Assessments/Day%201/Set%203%20-%20Hospital%20Appointment%20Desk/notes.md) | `.py` source, `orders_sample.csv`, `output.txt`, `notes.md` (traces, complexity tables, DS rationale) |
| [Day 2](Daily%20Assessments/Day%202/Readme.md) | Problem Solving Techniques and Data Structures – II | [Set 1 — E-Commerce Catalogue and Traffic Analysis](Daily%20Assessments/Day%202/Set%201%20-%20E-Commerce%20Catalogue%20and%20Traffic%20Analysis/notes.md) · [Set 2 — Insurance Claims Processing](Daily%20Assessments/Day%202/Set%202%20-%20Insurance%20Claims%20Processing/notes.md) · [Set 3 — Logistics Network and Delivery Windows](Daily%20Assessments/Day%202/Set%203%20-%20Logistics%20Network%20and%20Delivery%20Windows/notes.md) | `.py` source, `output.txt`, `notes.md` (decision table, edge-case coverage, Mermaid graph diagram) |

### Databases Track — SQL Server 2025 (T-SQL) & MongoDB 8.0 (`mongosh`)

| Day | Topic | Sets | Deliverables |
| --- | --- | --- | --- |
| [Day 5](Daily%20Assessments/Day%205/Readme.md) | Databases, Normalisation and Data Definition | [Set 1 — Retail Inventory and Product Reviews](Daily%20Assessments/Day%205/Set%201%20-%20Retail%20Inventory%20and%20Product%20Reviews/notes.md) · [Set 2 — Bank Branch Accounts and Customer Activity](Daily%20Assessments/Day%205/Set%202%20-%20Bank%20Branch%20Accounts%20and%20Customer%20Activity/notes.md) · [Set 3 — Hospital Patient Records and Clinical Notes](Daily%20Assessments/Day%205/Set%203%20-%20Hospital%20Patient%20Records%20and%20Clinical%20Notes/notes.md) | `schema.sql`, `seed_data.sql`, `collections.js`, `notes.md` (3NF/BCNF, Mermaid ER diagrams) |
| [Day 6](Daily%20Assessments/Day%206/Readme.md) | Functions, Aggregation, Grouping and Joins | [Set 1 — Retail Sales Reporting](Daily%20Assessments/Day%206/Set%201%20-%20Retail%20Sales%20Reporting/output.md) · [Set 2 — Insurance Policy Reporting](Daily%20Assessments/Day%206/Set%202%20-%20Insurance%20Policy%20Reporting/output.md) · [Set 3 — Telecom Usage and Billing Reporting](Daily%20Assessments/Day%206/Set%203%20-%20Telecom%20Usage%20and%20Billing%20Reporting/output.md) | `reports.sql`, `reports.js`, `output.md` (verified result sets, NULL/`WHERE` vs `HAVING` analysis) |
| [Day 7](Daily%20Assessments/Day%207/Readme.md) | Joins, Subqueries and Lookups | [Set 1 — Logistics Shipment Analysis](Daily%20Assessments/Day%207/Set%201%20-%20Logistics%20Shipment%20Analysis/notes.md) · [Set 2 — Bank Loan Portfolio](Daily%20Assessments/Day%207/Set%202%20-%20Bank%20Loan%20Portfolio/notes.md) · [Set 3 — Retail Returns and Refunds](Daily%20Assessments/Day%207/Set%203%20-%20Retail%20Returns%20and%20Refunds/notes.md) | `advanced_reports.sql`, `reports.js`, `notes.md` (join selection, `NOT IN` NULL pitfall, `$lookup` notes) |
| [Day 8](Daily%20Assessments/Day%208/Readme.md) | CTEs, Window Functions and Transactions | [Set 1 — Bank Funds Transfer](Daily%20Assessments/Day%208/Set%201%20-%20Bank%20Funds%20Transfer/notes.md) · [Set 2 — Airline Seat Booking](Daily%20Assessments/Day%208/Set%202%20-%20Airline%20Seat%20Booking/notes.md) · [Set 3 — Retail Inventory Reservation](Daily%20Assessments/Day%208/Set%203%20-%20Retail%20Inventory%20Reservation/notes.md) | `transfer.sql` / `booking_transaction.sql` / `reservation.sql`, CTE/ranking SQL, `.js` transaction scripts, `notes.md` |

---

## Verification Summary

- **Python (Days 1–2):** Pure Python 3.11 standard library with deterministic `SEED = 42`. All 6 scripts executed with exit code `0`, and their real stdout is committed in each set's `output.txt`.
- **MongoDB 8.0 (`mongosh`) scripts (Days 5–8):** All 12 `.js` files passed `node --check` syntax verification (Node.js v24.18.1).
- **SQL Server 2025 (T-SQL) scripts (Days 5–8):** Written using native T-SQL syntax (`GO`, `IDENTITY(1,1)`, `NVARCHAR`, `FORMAT`, `DATEADD`, `DATEDIFF`, `TRY...CATCH`, `THROW`, `SAVE TRANSACTION`, `UPDLOCK`/`HOLDLOCK`). Query math, CTEs, window functions, `NOT IN` NULL behavior, and rollback/savepoint logic were cross-checked against equivalent SQLite schemas; live SQL Server and MongoDB instances were not available in the local verification environment.

## How to Run Locally

```powershell
# Python assignments (Days 1 & 2)
python "Daily Assessments/Day 1/Set 1 - Retail Order Desk/set1_retail_order_desk.py"

# SQL Server 2025 (T-SQL) — run against an active SQL Server instance
sqlcmd -S localhost -E -i "Daily Assessments/Day 5/Set 1 - Retail Inventory and Product Reviews/schema.sql"

# MongoDB 8.0 — run against an active mongod instance (replica set required for Day 8 multi-doc txns)
mongosh --file "Daily Assessments/Day 5/Set 1 - Retail Inventory and Product Reviews/collections.js"
```
