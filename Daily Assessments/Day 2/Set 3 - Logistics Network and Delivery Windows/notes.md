# Day 2 – Set 3: Logistics Network and Delivery Windows (Graph, BST Skew & Algorithm Choices)

**Source:** [set3_logistics_network.py](set3_logistics_network.py) | **Output:** [output.txt](output.txt)

## 10-Hub Courier Network Diagram (Task 3)

```mermaid
graph LR
    DEL["DEL (Central Depot)"] --- JAI
    DEL --- LKO
    DEL --- AMD
    DEL --- CCU
    JAI --- AMD
    JAI --- BOM
    LKO --- CCU
    LKO --- HYD
    AMD --- BOM
    AMD --- PNQ
    BOM --- PNQ
    BOM --- HYD
    BOM --- BLR
    PNQ --- HYD
    PNQ --- BLR
    CCU --- HYD
    CCU --- MAA
    HYD --- MAA
    HYD --- BLR
    BLR --- MAA
```

### Adjacency List Representation

```text
AMD -> ['BOM', 'DEL', 'JAI', 'PNQ']
BLR -> ['BOM', 'HYD', 'MAA', 'PNQ']
BOM -> ['AMD', 'BLR', 'HYD', 'JAI', 'PNQ']
CCU -> ['DEL', 'HYD', 'LKO', 'MAA']
DEL -> ['AMD', 'CCU', 'JAI', 'LKO']
HYD -> ['BLR', 'BOM', 'CCU', 'LKO', 'MAA', 'PNQ']
JAI -> ['AMD', 'BOM', 'DEL']
LKO -> ['CCU', 'DEL', 'HYD']
MAA -> ['BLR', 'CCU', 'HYD']
PNQ -> ['AMD', 'BLR', 'BOM', 'HYD']
```

## BST Height & Effect of Sorted Input (Task 1)

*(Height convention: number of **edges** on the longest root-to-leaf path; empty = `-1`, single node = `0`.)*

| Insertion Order | Order Sequence | Height (Edges) | Height (Nodes) | Steps to find `PNQ` | Steps to miss `COK` |
| --- | --- | --- | --- | --- | --- |
| **Balanced-like** | `['HYD', 'CCU', 'AMD', 'DEL', 'BOM', 'BLR', 'MAA', 'PNQ', 'JAI', 'LKO']` | **`4`** | `5` | `3` | `3` |
| **Alphabetically Sorted** | `['AMD', 'BLR', 'BOM', 'CCU', 'DEL', 'HYD', 'JAI', 'LKO', 'MAA', 'PNQ']` | **`9`** (`n - 1`) | `10` | `10` | `5` |

- **Why sorted input hurts:** Every new hub code is strictly larger than the previous one, so every insertion attaches to the **right child**. The BST collapses into a singly linked list of height `n - 1`, degrading search/insert from `O(log n)` to **`O(n)`** (worst-case `10` steps instead of `~3–4` for 10 hubs; at 10,000 hubs that's `10,000` steps instead of `~14`!).
- **Mitigation:** Use a self-balancing tree (AVL / Red-Black tree) in production, or randomize/shuffle batch loads before insertion.

## Algorithm Choice Explanation (All Tasks)

| Task | Chosen Algorithm / DS | Time / Space | Why It Fits |
| --- | --- | --- | --- |
| **1. Hub Code BST** | Unbalanced BST (for analysis) | `O(h)` search/insert (`O(log n)` avg, `O(n)` skewed) / `O(n)` space | Directly illustrates how insertion order dictates tree height and lookup latency. |
| **2. Parcel Tracking & Duplicate Scans** | `dict` (`tracking_no -> scans`) + `dict` (`(tracking_no, hub) -> timestamps`) | `O(n)` build, `O(1)` avg lookup / `O(n)` space | Distinguishes **normal multi-hub transit** (`PKT-9001`: `DEL -> JAI -> BOM`, OK) from **same-hub double scans** (`PKT-9002` scanned 2x at `BLR`, `PKT-9003` scanned 2x at `MAA`). |
| **3. Hub Routing (10 Hubs)** | Adjacency List + **BFS** (fewest hops) + **DFS** (reachability) | `O(V + E)` time / `O(V + E)` space | Sparse graphs waste space as adjacency matrices (`O(V^2)`). BFS guarantees the **minimum-hop path** on unweighted routes (`DEL -> CCU -> MAA`, 2 hops), while DFS cleanly enumerates all hubs reachable from depot `DEL` (`10/10` hubs). |
| **4. Peak 4-Hour Parcel Window** | Fixed-Size Sliding Window (`k = 4`) | `O(n)` time / `O(1)` aux space | Maximizing sum automatically maximizes average for fixed `k`. Updates the running sum in `O(1)` per hour → finds `15:00 to 19:00` (`[1120, 1290, 1340, 1180]`, total `4,930`, avg `1,232.50`/hr). |
| **5. Route Palindrome Check** | Regex tokenization + Converging Two Pointers | `O(n)` time / `O(n)` tokens | Compares **hub-code tokens** rather than raw characters (so `"DEL -> BOM -> DEL"` is a palindrome even though `"LED"` ≠ `"DEL"`), ignores case and arbitrary separators (`->`, `/`, `-`, `|`, `,`, spaces), and exits early on the first mismatch. |
