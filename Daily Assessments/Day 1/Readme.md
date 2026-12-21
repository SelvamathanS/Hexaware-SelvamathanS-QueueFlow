# Day 1 - Problem Solving Techniques and Data Structures - I

Python 3.11.9, standard library only, `SEED = 42`.

## Sets

| Set | Scenario | Script | Output | Notes |
| --- | --- | --- | --- | --- |
| Set 1 | Retail Order Desk | [set1_retail_order_desk.py](Set%201%20-%20Retail%20Order%20Desk/set1_retail_order_desk.py) | [output.txt](Set%201%20-%20Retail%20Order%20Desk/output.txt) | [notes.md](Set%201%20-%20Retail%20Order%20Desk/notes.md) |
| Set 2 | Retail Banking Transaction Review | [set2_retail_banking.py](Set%202%20-%20Retail%20Banking%20Transaction%20Review/set2_retail_banking.py) | [output.txt](Set%202%20-%20Retail%20Banking%20Transaction%20Review/output.txt) | [notes.md](Set%202%20-%20Retail%20Banking%20Transaction%20Review/notes.md) |
| Set 3 | Hospital Appointment Desk | [set3_hospital_appointments.py](Set%203%20-%20Hospital%20Appointment%20Desk/set3_hospital_appointments.py) | [output.txt](Set%203%20-%20Hospital%20Appointment%20Desk/output.txt) | [notes.md](Set%203%20-%20Hospital%20Appointment%20Desk/notes.md) |

## Quick Results

- **Set 1 Task 1 (50k orders, 500 lookups):** Binary search `3.285 ms` (`14.6` avg cmp) vs linear `1,299.586 ms` (`24,388.5` avg cmp) — **395.6x faster**.
- **Set 1 Task 2 (10k orders, desc):** Insertion `11,227.70 ms`, merge `62.53 ms`, `sorted()` `7.00 ms`.
- **Set 2 Task 1 (100k txn IDs, 1k lookups):** Binary `10.154 ms` (`15.66` avg cmp) vs linear `8,302.017 ms` (`50,677.3` avg cmp) — **817.6x faster**.
- **Set 2 Task 5 (100k amounts min/max):** Divide-and-conquer used **17.2% fewer comparisons** (`165,534` vs `199,998`).
- **Set 3 Task 1 (20k patients, 1k lookups):** Binary `5.371 ms` (`13.34` avg cmp) vs linear `1,251.056 ms` (`9,779.0` avg cmp) — **232.9x faster**.
- **Set 3 Task 3 (5k bookings):** Hash map `2.509 ms` vs list scan `960.701 ms` — **382.9x faster**.

## How to Run

```powershell
python "Daily Assessments/Day 1/Set 1 - Retail Order Desk/set1_retail_order_desk.py"
python "Daily Assessments/Day 1/Set 2 - Retail Banking Transaction Review/set2_retail_banking.py"
python "Daily Assessments/Day 1/Set 3 - Hospital Appointment Desk/set3_hospital_appointments.py"
```

Note for Set 1: [orders_sample.csv](Set%201%20-%20Retail%20Order%20Desk/orders_sample.csv) is a 50-row sample. When you run the script, it loads `orders.csv` if it exists, otherwise it generates a 50k-row temp CSV (`seed=42`) and deletes it afterwards (add `--write-csv` to save it).
