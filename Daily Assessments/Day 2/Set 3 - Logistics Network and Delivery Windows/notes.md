# Day 2 - Set 3: Logistics Network and Delivery Windows Notes

Script: [set3_logistics_network.py](set3_logistics_network.py) | Output: [output.txt](output.txt)

## 10-Hub Network Diagram (Task 3)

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

### Adjacency List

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

## BST Height & Sorted-Input Skew (Task 1)

Height counts **edges** on the longest root-to-leaf path (empty = `-1`, single node = `0`).

| Order Type | Insertion Sequence | Height (Edges) | Height (Nodes) | Steps to find `PNQ` | Steps to miss `COK` |
| --- | --- | --- | --- | --- | --- |
| Balanced-like | `['HYD', 'CCU', 'AMD', 'DEL', 'BOM', 'BLR', 'MAA', 'PNQ', 'JAI', 'LKO']` | `4` | `5` | `3` | `3` |
| Sorted | `['AMD', 'BLR', 'BOM', 'CCU', 'DEL', 'HYD', 'JAI', 'LKO', 'MAA', 'PNQ']` | `9` (`n - 1`) | `10` | `10` | `5` |

When inserted in sorted order, every new hub goes to the right child, so the BST turns into a linked list and search/insert drops from `O(log n)` to `O(n)`. In production, use a balanced tree (AVL / Red-Black) or shuffle input first.

## Algorithm Choices

| Task | Algorithm / DS | Time / Space | Why |
| --- | --- | --- | --- |
| 1. Hub BST | Unbalanced BST | `O(h)` search/insert / `O(n)` space | Clearly shows how insert order affects height and steps. |
| 2. Parcel Tracking | Two `dict`s (`tracking_no -> scans`, `(tracking_no, hub) -> timestamps`) | `O(n)` build, `O(1)` lookup / `O(n)` space | Separates normal multi-hub transit (`PKT-9001`: `DEL -> JAI -> BOM`) from same-hub double scans (`PKT-9002` at `BLR`, `PKT-9003` at `MAA`). |
| 3. Hub Routing | Adjacency list + BFS + DFS | `O(V + E)` / `O(V + E)` | Adjacency list avoids wasting space on a sparse graph. BFS finds fewest hops (`DEL -> CCU -> MAA`, 2 hops); DFS lists all reachable hubs from `DEL` (`10/10`). |
| 4. Peak 4-hr Window | Fixed sliding window (`k = 4`) | `O(n)` / `O(1)` aux | Max sum also gives max average for fixed `k`. Peak is `15:00 to 19:00` (`[1120, 1290, 1340, 1180]`, total `4,930`, avg `1,232.50`/hr). |
| 5. Route Palindrome | Regex tokens + two pointers | `O(n)` / `O(n)` tokens | Compares hub codes (not individual chars), ignores case and separators (`->`, `/`, `-`, `|`, `,`, spaces), and stops on first mismatch. |
