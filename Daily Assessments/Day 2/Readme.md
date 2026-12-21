# Day 2 - Problem Solving Techniques and Data Structures - II

Python 3.11.9, standard library only, `SEED = 42`.

## Sets

| Set | Scenario | Script | Output | Notes |
| --- | --- | --- | --- | --- |
| Set 1 | E-Commerce Catalogue and Traffic Analysis | [set1_ecommerce.py](Set%201%20-%20E-Commerce%20Catalogue%20and%20Traffic%20Analysis/set1_ecommerce.py) | [output.txt](Set%201%20-%20E-Commerce%20Catalogue%20and%20Traffic%20Analysis/output.txt) | [notes.md](Set%201%20-%20E-Commerce%20Catalogue%20and%20Traffic%20Analysis/notes.md) |
| Set 2 | Insurance Claims Processing | [set2_insurance_claims.py](Set%202%20-%20Insurance%20Claims%20Processing/set2_insurance_claims.py) | [output.txt](Set%202%20-%20Insurance%20Claims%20Processing/output.txt) | [notes.md](Set%202%20-%20Insurance%20Claims%20Processing/notes.md) |
| Set 3 | Logistics Network and Delivery Windows | [set3_logistics_network.py](Set%203%20-%20Logistics%20Network%20and%20Delivery%20Windows/set3_logistics_network.py) | [output.txt](Set%203%20-%20Logistics%20Network%20and%20Delivery%20Windows/output.txt) | [notes.md](Set%203%20-%20Logistics%20Network%20and%20Delivery%20Windows/notes.md) |

## Quick Highlights

- **Set 1 Task 2 (100k SKUs, 10k lookups):** Built-in `dict` `24.54 ms` vs custom `ChainingHashTable` `48.16 ms` (**2.0x faster**). Small table shows collision on `SKU-101` & `SKU-106` (`bucket[4]`).
- **Set 1 Task 3 (Microservices DAG):** Valid deploy orders from both Kahn's BFS and DFS; cycle `cart -> inventory -> pricing -> cart` caught.
- **Set 2 Task 2 (Claims Hashing):** Normalizing spaces/case catches both exact and near-duplicate claims.
- **Set 3 Task 1 (Hub BST Skew):** Normal order height `4` (3 steps for `PNQ`); sorted order height `9` (`n - 1`, 10 steps for `PNQ`).
- **Set 3 Task 3 (10-Hub Network):** Mermaid graph, adjacency list, BFS fewest-hop paths, DFS reachability (`10/10` hubs from `DEL`).

## How to Run

```powershell
python "Daily Assessments/Day 2/Set 1 - E-Commerce Catalogue and Traffic Analysis/set1_ecommerce.py"
python "Daily Assessments/Day 2/Set 2 - Insurance Claims Processing/set2_insurance_claims.py"
python "Daily Assessments/Day 2/Set 3 - Logistics Network and Delivery Windows/set3_logistics_network.py"
```
