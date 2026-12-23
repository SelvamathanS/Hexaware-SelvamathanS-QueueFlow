# Day 1 - Problem Solving and Data Structures (Part 1)

All three sets are written in plain Python (no `main()` wrapper, no extra libraries) and run directly in the terminal. Each folder has the real output saved in `output.txt` and a screenshot in `output.png`.

## Sets

| Set | Topic | Script | Output | Notes |
| --- | --- | --- | --- | --- |
| Set 1 | Retail Order Desk | [set1_retail_order_desk.py](Set%201%20-%20Retail%20Order%20Desk/set1_retail_order_desk.py) | [output.txt](Set%201%20-%20Retail%20Order%20Desk/output.txt) · [output.png](Set%201%20-%20Retail%20Order%20Desk/output.png) | [notes.md](Set%201%20-%20Retail%20Order%20Desk/notes.md) |
| Set 2 | Retail Banking Transaction Review | [set2_retail_banking.py](Set%202%20-%20Retail%20Banking%20Transaction%20Review/set2_retail_banking.py) | [output.txt](Set%202%20-%20Retail%20Banking%20Transaction%20Review/output.txt) · [output.png](Set%202%20-%20Retail%20Banking%20Transaction%20Review/output.png) | [notes.md](Set%202%20-%20Retail%20Banking%20Transaction%20Review/notes.md) |
| Set 3 | Hospital Appointment Desk | [set3_hospital_appointments.py](Set%203%20-%20Hospital%20Appointment%20Desk/set3_hospital_appointments.py) | [output.txt](Set%203%20-%20Hospital%20Appointment%20Desk/output.txt) · [output.png](Set%203%20-%20Hospital%20Appointment%20Desk/output.png) | [notes.md](Set%203%20-%20Hospital%20Appointment%20Desk/notes.md) |

## What Stands Out from the Runs

- Binary search is way faster than linear search across all three sets (`119.3x` in Set 1, `635.7x` in Set 2, `76.8x` in Set 3).
- For 10k orders in Set 1, insertion sort took `25,036.77 ms` while merge sort took `173.89 ms` and Python's `sorted()` took `6.84 ms`.
- In Set 2, divide-and-conquer min/max used fewer comparisons (`165,534` vs `199,998`).
- In Set 3, checking double-booked slots with a dict (`2.987 ms`) beat scanning a list (`1,003.335 ms`).

## How to Run

```powershell
python "Daily Assessments/Day 1/Set 1 - Retail Order Desk/set1_retail_order_desk.py"
python "Daily Assessments/Day 1/Set 2 - Retail Banking Transaction Review/set2_retail_banking.py"
python "Daily Assessments/Day 1/Set 3 - Hospital Appointment Desk/set3_hospital_appointments.py"
```

For Set 1, [orders_sample.csv](Set%201%20-%20Retail%20Order%20Desk/orders_sample.csv) is just a 50-row sample. When the script runs, it builds a temporary 50k-row `orders.csv` (`seed=42`) if one isn't there and deletes it at the end.
