# Day 2 - Set 1: E-Commerce Catalogue and Traffic Analysis Notes

Script: [set1_ecommerce.py](set1_ecommerce.py) | Output: [output.txt](output.txt)

## Decision Table

| Problem | DS / Pattern | Why | Time & Space | Result |
| --- | --- | --- | --- | --- |
| 1. Category browsing (15 items) | Binary Search Tree (`BST`) | `inorder` gives alphabetical order directly; `preorder`/`postorder` are useful for copying or deleting subtrees. | Insert/Search `O(h)` (`O(log n)` avg, `O(n)` worst); Traversal `O(n)` time, `O(h)` stack | 15 categories sorted in `inorder`; `Kitchen`/`Watches` found, `Drones` missing. |
| 2. SKU lookup (100k SKUs) | Chaining Hash Table (`HashTable`) vs `dict` | Hashing gives `O(1)` avg lookup. Small table (`size=5`) shows chaining collision (`SKU-101` & `SKU-106` -> `bucket[4]`). Built-in `dict` runs in C so it's faster. | `O(1)` avg, `O(n)` worst; `O(n)` space | Custom: build `347.08 ms`, lookup `110.74 ms` (`22,656` collisions). `dict`: build `125.46 ms`, lookup `9.70 ms` (**11.4x faster**). |
| 3. Deploy order & cycle check | Directed graph + Kahn's BFS + 3-color DFS | Edge `depends_on -> service` models deploy order. Kahn's BFS catches cycles if `len(order) < |V|`; 3-color DFS returns the exact cycle path. | `O(V + E)` time, `O(V + E)` space | Valid BFS & DFS orders; adding `inventory` depends on `cart` catches `cart -> inventory -> pricing -> cart`. |
| 4. Busiest 3-hour window | Fixed sliding window (`k = 180`) | Updates sum in `O(1)` per step (add right, drop left) instead of re-summing 180 items. | `O(n)` time, `O(1)` space | Peak: **`18:00 to 21:00`**, total `118,706`, avg `659.48` RPM. |
| 5. Gift-card pair sum | Two pointers (sorted list) | Move `left` right if sum is too small, move `right` left if too big. Skip dup values for unique pairs. | `O(n)` time, `O(1)` space | Target `1000` -> `[(200, 800), (300, 700), (400, 600)]`. |

## Collision & Practical Notes

- **Chaining demo (`size=5`):** Rolling hash `h = (h * 31 + ord(ch)) % 5` maps both `SKU-101` and `SKU-106` to `bucket[4]`. `get('SKU-106')` just checks that bucket list and returns `799.0`.
- **In real code:** Always use Python's `dict` instead of a custom hash table (faster, less memory, auto-resizes). For a large category BST, use a balanced tree (AVL / Red-Black) so sorted inserts don't slow lookups down to `O(n)`.
