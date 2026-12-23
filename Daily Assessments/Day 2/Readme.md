# Day 2 - Problem Solving and Data Structures (Part 2)

Covers BSTs, hashing/collisions, graphs (BFS/DFS/cycle detection), sliding windows, and two pointers in plain Python. Each set has `output.txt` and `output.png` from running the script.

## Sets

| Set | Topic | Script | Output | Notes |
| --- | --- | --- | --- | --- |
| Set 1 | E-Commerce Catalogue and Traffic Analysis | [set1_ecommerce.py](Set%201%20-%20E-Commerce%20Catalogue%20and%20Traffic%20Analysis/set1_ecommerce.py) | [output.txt](Set%201%20-%20E-Commerce%20Catalogue%20and%20Traffic%20Analysis/output.txt) · [output.png](Set%201%20-%20E-Commerce%20Catalogue%20and%20Traffic%20Analysis/output.png) | [notes.md](Set%201%20-%20E-Commerce%20Catalogue%20and%20Traffic%20Analysis/notes.md) |
| Set 2 | Insurance Claims Processing | [set2_insurance_claims.py](Set%202%20-%20Insurance%20Claims%20Processing/set2_insurance_claims.py) | [output.txt](Set%202%20-%20Insurance%20Claims%20Processing/output.txt) · [output.png](Set%202%20-%20Insurance%20Claims%20Processing/output.png) | [notes.md](Set%202%20-%20Insurance%20Claims%20Processing/notes.md) |
| Set 3 | Logistics Network and Delivery Windows | [set3_logistics_network.py](Set%203%20-%20Logistics%20Network%20and%20Delivery%20Windows/set3_logistics_network.py) | [output.txt](Set%203%20-%20Logistics%20Network%20and%20Delivery%20Windows/output.txt) · [output.png](Set%203%20-%20Logistics%20Network%20and%20Delivery%20Windows/output.png) | [notes.md](Set%203%20-%20Logistics%20Network%20and%20Delivery%20Windows/notes.md) |

## Quick Takeaways

- In Set 1, Python's built-in `dict` beat my custom chaining `HashTable` (`9.70 ms` vs `110.74 ms` for 10k lookups on 100k SKUs).
- Set 2 handles case/space differences when catching near-duplicate claims and covers empty/boundary tests.
- In Set 3, inserting hub codes in sorted order skewed the BST height from `4` up to `9`.

## How to Run

```powershell
python "Daily Assessments/Day 2/Set 1 - E-Commerce Catalogue and Traffic Analysis/set1_ecommerce.py"
python "Daily Assessments/Day 2/Set 2 - Insurance Claims Processing/set2_insurance_claims.py"
python "Daily Assessments/Day 2/Set 3 - Logistics Network and Delivery Windows/set3_logistics_network.py"
```
