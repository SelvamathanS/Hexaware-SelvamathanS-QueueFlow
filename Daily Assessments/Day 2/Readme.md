# Day 2 – Problem Solving Techniques and Data Structures – II

**Track:** Python Track (Mavericks Segue 2026)  
**Environment:** Python 3.11.9, standard library only, deterministic `SEED = 42`  
**Topics:** Binary Search Trees · Hashing & HashMaps · Graphs (BFS/DFS, Topological Sort, Cycle Detection) · Two-Pointer & Sliding Window Patterns

## Sets Overview

| Set | Business Scenario | Script | Console Output | Notes & Diagrams |
| --- | --- | --- | --- | --- |
| **Set 1** | E-Commerce Catalogue and Traffic Analysis | [set1_ecommerce.py](Set%201%20-%20E-Commerce%20Catalogue%20and%20Traffic%20Analysis/set1_ecommerce.py) | [output.txt](Set%201%20-%20E-Commerce%20Catalogue%20and%20Traffic%20Analysis/output.txt) | [notes.md](Set%201%20-%20E-Commerce%20Catalogue%20and%20Traffic%20Analysis/notes.md) |
| **Set 2** | Insurance Claims Processing | [set2_insurance_claims.py](Set%202%20-%20Insurance%20Claims%20Processing/set2_insurance_claims.py) | [output.txt](Set%202%20-%20Insurance%20Claims%20Processing/output.txt) | [notes.md](Set%202%20-%20Insurance%20Claims%20Processing/notes.md) |
| **Set 3** | Logistics Network and Delivery Windows | [set3_logistics_network.py](Set%203%20-%20Logistics%20Network%20and%20Delivery%20Windows/set3_logistics_network.py) | [output.txt](Set%203%20-%20Logistics%20Network%20and%20Delivery%20Windows/output.txt) | [notes.md](Set%203%20-%20Logistics%20Network%20and%20Delivery%20Windows/notes.md) |

## Key Highlights

- **Set 1 – Task 2 (100,000 SKUs, 10,000 lookups):** Built-in `dict` (`24.54 ms`) was **2.0x faster** than custom `ChainingHashTable` (`48.16 ms`), with a clean single-collision bucket demo (`SKU-101` & `SKU-106` → `bucket[4]`).
- **Set 1 – Task 3 (Microservices DAG):** Valid deployment orders produced via both BFS Kahn's and DFS; circular dependency (`cart -> inventory -> pricing -> cart`) detected cleanly.
- **Set 2 – Task 2 (Insurance Claims Hashing):** Canonical normalization catches exact duplicates and near-duplicates differing in letter case or internal/surrounding spaces; full edge-case test coverage documented.
- **Set 3 – Task 1 (Hub BST Skew):** Balanced insertion order gave height `4` (3 steps to find `PNQ`); sorted input degenerated to a chain of height `9` (`n - 1`, 10 steps to find `PNQ`).
- **Set 3 – Task 3 (10-Hub Network):** Full Mermaid topology diagram + adjacency list + BFS fewest-hop routes + DFS reachability (`10/10` hubs from `DEL`).

## How to Run

```powershell
python "Daily Assessments/Day 2/Set 1 - E-Commerce Catalogue and Traffic Analysis/set1_ecommerce.py"
python "Daily Assessments/Day 2/Set 2 - Insurance Claims Processing/set2_insurance_claims.py"
python "Daily Assessments/Day 2/Set 3 - Logistics Network and Delivery Windows/set3_logistics_network.py"
```
