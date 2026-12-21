# Day 2 – Set 1: E-Commerce Catalogue and Traffic Analysis (Decision Table)

**Source:** [set1_ecommerce.py](set1_ecommerce.py) | **Output:** [output.txt](output.txt)

## Decision Table

| Problem | Data Structure / Pattern | Reason | Time & Space Complexity | Observed Result |
| --- | --- | --- | --- | --- |
| **1. Product category browsing (15 categories)** | Binary Search Tree (`CategoryBST`) | Maintains categories ordered hierarchically: `inorder` returns alphabetically sorted catalogue automatically, `preorder` aids serialization/cloning, and `postorder` supports bottom-up subtree deletion. | Insert/Search: `O(h)` (`O(log n)` avg, `O(n)` worst skewed); Traversal: `O(n)` time, `O(h)` stack | 15 categories sorted in `inorder`; `Kitchen`/`Watches` found, `Drones` not found. |
| **2. Instant SKU lookup (100,000 SKUs)** | Separate-Chaining Hash Table → Built-in `dict` | Key-to-bucket hashing gives average `O(1)` lookup independent of catalogue size. Small table (`cap=5`) explicitly demonstrates collision resolution via chaining (`SKU-101` & `SKU-106` both hash to `bucket[4]`). Built-in `dict` uses C-level open addressing with perturbation probing, eliminating Python loop/list-node overhead. | Insert/Lookup: `O(1)` avg, `O(n)` worst; Space: `O(n)` | `ChainingHashTable (cap=131,071)`: build `426.68 ms`, lookup `48.16 ms` (`22,656` collisions). Built-in `dict`: build `97.47 ms`, lookup `24.54 ms` (**2.0x faster**). |
| **3. Microservice deployment order & cycle check** | Directed Graph + Kahn's BFS Topological Sort + 3-Color DFS | Edge direction `dependency -> dependent` captures deployment precedence directly. Kahn's BFS iteratively emits zero-indegree services (and flags cycles if `len(order) < |V|`). 3-color DFS (unvisited/visiting/done) both emits a valid reverse-postorder deployment sequence and extracts the exact cycle path when circular dependencies exist. | `O(V + E)` time, `O(V + E)` space | Valid BFS & DFS orders produced; adding `inventory` depends on `cart` triggers cycle detection: `cart -> inventory -> pricing -> cart`. |
| **4. Busiest continuous 3-hour traffic window** | Fixed-Size Sliding Window (`k = 180`) | Recomputing each 180-minute sum from scratch wastes work overlapping `179` minutes. Sliding adds the incoming minute and subtracts the outgoing minute in `O(1)` per step. | `O(n)` time, `O(1)` auxiliary space | Peak window: **`18:00 to 21:00`**, total `118,706` requests, avg `659.48` RPM (verified against brute force). |
| **5. Order pairs summing to gift-card value** | Converging Two Pointers (on sorted list) | Because values are sorted, if `sum < target` only advancing `left` can increase it; if `sum > target` only retreating `right` can decrease it. Skipping duplicate values yields unique pairs cleanly. | `O(n)` time, `O(1)` auxiliary space | Target `1000` → unique pairs `[(200, 800), (300, 700), (400, 600)]` (verified against brute force). |

## Notes on Collision & Production Trade-offs

- **Chaining demo (`capacity=5`):** Polynomial rolling hash `h = (h * 31 + ord(ch)) % 5` maps both `'SKU-101'` and `'SKU-106'` to `bucket[4]`. Chaining stores both `(key, value)` pairs in that bucket list, and `get('SKU-106')` scans only `bucket[4]` to return `799.0`.
- **Production recommendation:** Always prefer Python's `dict` over custom Python hash tables (faster, memory-efficient, automatic resizing at ~2/3 load factor, SipHash-protected against hash-flooding DoS). For Task 1 category trees at scale, prefer a self-balancing tree (AVL / Red-Black / B-Tree) so sorted insertions cannot degrade lookup to `O(n)`.
