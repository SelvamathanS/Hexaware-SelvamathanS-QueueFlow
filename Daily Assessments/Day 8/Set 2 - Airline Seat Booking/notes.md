# Day 8 — Set 2: Airline Seat Booking (Notes)

> **Target runtimes:** SQL Server 2025 (T-SQL) and MongoDB 8.0 (`mongosh` on a replica set).  
> Ranking and running-total outputs were verified locally via Python 3.11 + SQLite 3.45.1.

## 1. Observed Behavior: `READ COMMITTED` vs `SERIALIZABLE` (Two Sessions on Seat `12C`)

| Step | `READ COMMITTED` (naive check-then-update) | `SERIALIZABLE` (bare `SELECT`) | `UPDLOCK, HOLDLOCK` (in `usp_BookSeat`) |
|------|--------------------------------------------|---------------------------------|-----------------------------------------|
| T1 | Session A checks `status` → `'Available'` (shared lock released immediately). | Session A checks `status` → `'Available'` (holds S-lock until commit). | Session A checks `status` → `'Available'` (**holds U-lock** until commit). |
| T2 | Session B checks `status` → also reads `'Available'`. | Session B checks `status` → also reads `'Available'` (S-locks are compatible). | Session B checks `status` → **blocks** waiting for Session A's U-lock. |
| T3 | Both sessions insert bookings and update seat to `'Booked'` → **double booking bug!** | Both attempt `UPDATE` (need X-lock while the other holds S-lock) → **deadlock (Error 1205)**; one session is rolled back. | Session A inserts booking, sets `'Booked'`, and `COMMIT`s. |
| T4 | Data corruption (two passengers share seat `12C`). | Correct data, but the victim must handle Error 1205 retry. | Session B unblocks, reads `'Booked'`, and cleanly throws error `51002` — **no deadlock, no double booking**. |

Adding a `UNIQUE` filtered index on `Bookings(seat_id)` for confirmed bookings acts as a final defense-in-depth safety net.

## 2. `RANK()` vs `DENSE_RANK()` & Running Total Revenue (`ranking_report.sql`)

Both flights intentionally contain **tied fares** (`7,500.00` on `AI101`; `5,200.00` on `AI204`).

| flight_no | booking_id | full_name | fare_paid | `RANK()` | `DENSE_RANK()` | running_revenue |
|-----------|------------|-----------|-----------|----------|----------------|-----------------|
| AI101 | 101 | Asha | 15000.00 | 1 | 1 | 15000.00 |
| AI101 | 102 | Bala | 7500.00 | **2** | **2** | 22500.00 |
| AI101 | 103 | Chitra | 7500.00 | **2** | **2** | 30000.00 |
| AI101 | 104 | Dev | 5000.00 | **4** *(gap!)* | **3** *(no gap)* | 35000.00 |
| AI204 | 201 | Esha | 12000.00 | 1 | 1 | 12000.00 |
| AI204 | 202 | Farhan | 5200.00 | **2** | **2** | 17200.00 |
| AI204 | 203 | Gita | 5200.00 | **2** | **2** | 22400.00 |
| AI204 | 204 | Hari | 4800.00 | **4** *(gap!)* | **3** *(no gap)* | 27200.00 |

- **`RANK()`** skips numbers after a tie (`1, 2, 2, 4`) — useful when positional placement matters (e.g., "4th-highest fare").
- **`DENSE_RANK()`** leaves **no gaps** (`1, 2, 2, 3`) — useful for price-tier reporting (e.g., "top 3 distinct fare tiers").
- **`ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW`** ensures the running revenue adds strictly row by row even when fares tie (preventing `RANGE` mode from jumping from `15,000` straight to `30,000` on both tied rows).
