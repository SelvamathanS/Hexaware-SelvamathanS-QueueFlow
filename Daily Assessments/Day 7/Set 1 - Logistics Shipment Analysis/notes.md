# Day 7 — Set 1: Logistics Shipment Analysis (Notes)

> **Target runtimes:** SQL Server 2025 (T-SQL) and MongoDB 8.0 (`mongosh`).  
> Query outputs below were verified logically using Python 3.11 + SQLite 3.45.1 against an identical schema and dataset.

## 1. Join Type Chosen for Every Question (Q1–Q10)

| # | Question | Join Type | Justification |
|---|----------|-----------|---------------|
| Q1 | Shipments delayed > 2 days with carrier & customer names | `INNER JOIN` | Only assigned shipments with valid carriers and customers are relevant for delay SLA penalties. |
| Q2 | Hubs with no outbound shipments | `LEFT JOIN` (`IS NULL` anti-join) | Preserves every hub including `Kochi Coastal` (hub 5) which has no matching origin shipments. |
| Q3 | Reconcile all carriers against all shipments | `FULL OUTER JOIN` | Surfaces orphan rows on **both** sides: unused carrier `ReserveAir` (id 5) and unassigned shipment `113` (`carrier_id = NULL`). |
| Q4 | Employees with their supervisors | `LEFT JOIN` (self-join) | Joins `Employees` to itself (`e.manager_id = m.emp_id`). `LEFT` retains the VP Operations (`manager_id IS NULL`). |
| Q5 | Customers and total shipping spend | `LEFT JOIN` + `GROUP BY` | Ensures customers with zero shipments (`Quiet Traders`, spend `0.00`) are still reported. |
| Q6 | Delivery events for In Transit / Delayed shipments | `INNER JOIN` | Only shipments with active tracking events are needed; excludes delivered/pending records. |
| Q7 | Unique shipment pairs sharing origin hub & carrier | `INNER JOIN` (self-join) | Uses `s1.shipment_id < s2.shipment_id` to prevent self-pairs and duplicate reversed pairs `(114, 105)`. |
| Q8 | Route summary (origin city → destination city) | `INNER JOIN` × 2 on `Hubs` | Role-playing dimension aliases (`oh`, `dh`) resolve both foreign keys against the same lookup table. |
| Q9 | Shipments handled by staff whose manager is at another hub | `INNER JOIN` + self-join | Compares `e.hub_id <> m.hub_id` across employee and supervisor rows. |
| Q10 | Full reconciliation of hubs vs outbound counts | `FULL OUTER JOIN` + `GROUP BY` | Guarantees every hub appears (even count `0` for Kochi Coastal) and surfaces any invalid hub reference. |

## 2. Key Verified Outputs

- **Q1 (Delayed > 2 days — 7 rows):** `104` (CoastalLine, 4d), `105` (FastFreight, 4d), `107` (CoastalLine, 4d), `101` (FastFreight, 3d), `110` (SwiftHaul, 3d), `111` (CoastalLine, 3d), `114` (FastFreight, 3d).
- **Q2 (Hubs with no outbound shipments):** `5 | Kochi Coastal | Kochi`.
- **Q3 (`FULL OUTER JOIN`):** Includes `(5, ReserveAir, NULL, NULL)` and `(NULL, NULL, 113, Pending)` plus all 13 assigned shipments (15 rows total).
- **Q5 (Customer spend):** Apex Retail `20500.00` (5), GreenMart `13400.00` (3), Zenith Auto `10100.00` (3), Nova Pharma `9100.00` (3), Quiet Traders `0.00` (0).
- **Q7 (Same origin & carrier pair):** `(105, 114)` at origin hub `2`, carrier `1`.
- **Relational Division (customers who shipped to every destination hub):** `1 | Apex Retail` (shipped to hubs 1, 2, 3, 4, and 5).
- **Carriers with avg delay > overall avg (`1.9231` days):** `CoastalLine` (`3.67`), `FastFreight` (`2.25`).
- **Nested Subquery — 2nd-highest shipping cost per origin hub:**

| hub_id | hub_name | shipment_id | shipping_cost |
|--------|----------|-------------|---------------|
| 1 | Mumbai Central | 103 | 4200.00 |
| 2 | Delhi North | 114 | 4600.00 |
| 3 | Bengaluru Tech | 109 | 3900.00 |
| 4 | Chennai Port | 110 | 3600.00 |

- **`> ANY` Economy (`> 2100.00`):** 13 shipments. **`> ALL` Economy (`> 2900.00`):** 11 shipments (`3100.00`–`5100.00`).

> **T-SQL Note:** In SQL Server, `AVG(actual_days - expected_days)` performs **integer division** and truncates `1.9231` to `1`. Casting to `DECIMAL(10,2)` inside `AVG()` prevents that bug.

## 3. Subquery vs Join Rewrites (Readability & Performance)

| Rewrite | Original Form | Join Form | Verified Rows | Readability Verdict |
|---------|---------------|-----------|---------------|---------------------|
| **A** | `dest_hub_id IN (SELECT hub_id FROM Hubs WHERE region = 'South')` | `INNER JOIN Hubs h ON s.dest_hub_id = h.hub_id WHERE h.region = 'South'` | `[102, 103, 104, 106, 107, 111, 113, 114]` | **Join is clearer** when you may also want to display `h.hub_name` or `h.region`. `IN` is slightly cleaner if you strictly want a semi-join filter with zero risk of row multiplication. |
| **B** | `EXISTS (SELECT 1 FROM Shipments s WHERE s.customer_id = cu.customer_id AND delay > 2)` | `SELECT DISTINCT cu.* FROM Customers cu INNER JOIN Shipments s ... WHERE delay > 2` | `[(1, Apex Retail), (2, Nova Pharma), (3, GreenMart), (4, Zenith Auto)]` | **`EXISTS` is more readable and safer** because it expresses intent ("has at least one delayed shipment") and never duplicates customer rows, avoiding an extra `DISTINCT` sort/hash operator. |

SQL Server's query optimizer often produces identical semi-join execution plans for `IN` and `EXISTS` when no columns from the inner table are selected, so choose based on intent and duplicate-safety.

## 4. MongoDB: When Embedding Is Better Than `$lookup`

In `reports.js`, `$lookup` joins normalized collections (`shipments`, `delivery_events`, `customers`, `carriers`). Embedding vs `$lookup` trade-off for logistics:

| Scenario | Prefer **Embedding** | Prefer **`$lookup` (Referencing)** |
|----------|----------------------|------------------------------------|
| **Delivery events inside a shipment** | Bounded (usually 3–15 events), always read together with the shipment, immutable append-only history — single-document read with zero join overhead. | Only if shipments accumulate thousands of GPS pings (risking the 16 MB BSON limit) or events are queried globally independently of shipments. |
| **Carrier metadata (`name`, `tier`)** | Small snapshot (`carrier_name` at booking time) avoids joins on hot tracking views. | Best referenced when carrier attributes (SLA contracts, tier rules) change frequently and must stay consistent in one place. |
| **Customer profile & all shipments** | Do **not** embed all shipments inside `customers` — unbounded growth over years causes document bloat and write amplification. | Ideal for `$lookup` (`customers` → `shipments`) with indexes on `shipments.customer_id`. |
