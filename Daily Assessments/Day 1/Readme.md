# Day 1 – Problem Solving Techniques and Data Structures – I

**Track:** Python Track (Mavericks Segue 2026)  
**Environment:** Python 3.11.9, standard library only, deterministic `SEED = 42`  
**Topics:** Algorithm Basics · Data Structures Basics · Sorting Techniques · Searching Techniques · Greedy vs Dynamic Programming

## Sets Overview

| Set | Business Scenario | Script | Console Output | Notes & Traces |
| --- | --- | --- | --- | --- |
| **Set 1** | Retail Order Desk | [set1_retail_order_desk.py](Set%201%20-%20Retail%20Order%20Desk/set1_retail_order_desk.py) | [output.txt](Set%201%20-%20Retail%20Order%20Desk/output.txt) | [notes.md](Set%201%20-%20Retail%20Order%20Desk/notes.md) |
| **Set 2** | Retail Banking Transaction Review | [set2_retail_banking.py](Set%202%20-%20Retail%20Banking%20Transaction%20Review/set2_retail_banking.py) | [output.txt](Set%202%20-%20Retail%20Banking%20Transaction%20Review/output.txt) | [notes.md](Set%202%20-%20Retail%20Banking%20Transaction%20Review/notes.md) |
| **Set 3** | Hospital Appointment Desk | [set3_hospital_appointments.py](Set%203%20-%20Hospital%20Appointment%20Desk/set3_hospital_appointments.py) | [output.txt](Set%203%20-%20Hospital%20Appointment%20Desk/output.txt) | [notes.md](Set%203%20-%20Hospital%20Appointment%20Desk/notes.md) |

## Key Benchmark Highlights

- **Set 1 – Task 1 (50,000 orders, 500 lookups):** Binary search (`3.285 ms`, avg `14.6` comparisons) was **395.6x faster** than linear search (`1,299.586 ms`, avg `24,388.5` comparisons).
- **Set 1 – Task 2 (10,000 orders, descending):** Insertion sort took `11,227.70 ms`, merge sort took `62.53 ms`, and Python's built-in `sorted()` (Timsort) took `7.00 ms`.
- **Set 2 – Task 1 (100,000 txn IDs, 1,000 lookups):** Binary search (`10.154 ms`, avg `15.66` comparisons) was **817.6x faster** than linear search (`8,302.017 ms`, avg `50,677.3` comparisons).
- **Set 2 – Task 5 (100,000 amounts, Min/Max):** Divide-and-conquer saved **17.2% comparisons** (`165,534` vs `199,998`).
- **Set 3 – Task 1 (20,000 patients, 1,000 lookups):** Binary search (`5.371 ms`, avg `13.34` comparisons) was **232.9x faster** than linear search (`1,251.056 ms`, avg `9,779.0` comparisons).
- **Set 3 – Task 3 (5,000 bookings, double-booking check):** Hash map (`2.509 ms`) was **382.9x faster** than list scan (`960.701 ms`).

## How to Run

```powershell
python "Daily Assessments/Day 1/Set 1 - Retail Order Desk/set1_retail_order_desk.py"
python "Daily Assessments/Day 1/Set 2 - Retail Banking Transaction Review/set2_retail_banking.py"
python "Daily Assessments/Day 1/Set 3 - Hospital Appointment Desk/set3_hospital_appointments.py"
```

> **Dataset note (Set 1):** A compact 50-row [`orders_sample.csv`](Set%201%20-%20Retail%20Order%20Desk/orders_sample.csv) is committed for inspection. On run, `set1_retail_order_desk.py` loads `orders.csv` if present, or deterministically generates a full 50,000-row CSV (`seed=42`) in temporary storage and removes it on exit (pass `--write-csv` to persist `orders.csv` locally).
