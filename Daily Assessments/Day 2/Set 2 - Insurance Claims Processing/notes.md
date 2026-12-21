# Day 2 – Set 2: Insurance Claims Processing (Complexity & Test Coverage)

**Source:** [set2_insurance_claims.py](set2_insurance_claims.py) | **Output:** [output.txt](output.txt)

## Complexity Table per Solution

| Task | Solution / Pattern | Time Complexity | Space Complexity | Key Detail |
| --- | --- | --- | --- | --- |
| **1. Claim ID BST** | `ClaimBST` (`insert`, `search`, 3 traversals) | Insert/Search: `O(h)` (`O(log n)` avg, `O(n)` worst); Traversals: `O(n)` | `O(n)` nodes; `O(h)` recursion stack | **`inorder`** (left → root → right) visits every smaller ID before the current node and every larger ID after it — guaranteed sorted ascending order by the BST invariant. |
| **2. Duplicate / Near-Duplicate Claims** | Hash Map (`dict`) on normalized `(policy_no, incident_date)` | `O(n · L)` (`L` = avg key string length; `O(1)` avg lookup per claim) | `O(n)` | `re.sub(r"\s+", "", val).upper()` collapses case and leading/trailing/internal spacing differences (e.g., `"  pol-1001  "` and `"POL - 1002"`). |
| **3. Approval Stage Routing & Loop Detection** | Directed Graph + BFS (shortest path) + 3-Color DFS (cycle detection) | `O(V + E)` | `O(V + E)` | Unweighted BFS explores level by level, guaranteeing fewest-hop paths. 3-color DFS detects back-edges (gray nodes) to pinpoint exact rework loops. |
| **4. Longest Run of Claims > 100** | Variable/Reset Sliding Window | `O(n)` | `O(1)` | Advances `right` across all days; resets `left = right + 1` whenever `count <= 100` (strictly greater than 100). |
| **5. Merge Two Regional Claim Lists** | Two-Pointer Linear Merge | `O(n + m)` | `O(n + m)` output | Avoids re-sorting (`O((n+m) log(n+m))`) by advancing whichever pointer holds the smaller claim ID (`<=` preserves duplicates & stability). |

## Collision Handling Explanation (Task 2)

1. **Key normalization first:** Near-duplicates such as `"POL-1001"` vs `"  pol-1001  "` or `"POL - 1002"` vs `"pol-1002"` are canonicalized **before** hashing so they intentionally map to the exact same key tuple.
2. **Hash collisions in Python `dict`:** Distinct canonical keys can still land on the same hash table slot. Python's `dict` resolves collisions using **open addressing with pseudo-random perturbation probing** and automatically resizes when load exceeds ~2/3. Crucially, `dict` always verifies full **tuple equality (`==`)** before declaring a match — so two genuinely different policies that collide on hash bucket are **never** falsely flagged as duplicates.

## Edge-Case Test Coverage

| Task | Test Case | Expected Behavior | Verified? |
| --- | --- | --- | --- |
| **Task 1 (BST)** | Empty BST (`inorder()`, `search('CLM-000')`) | `[]` and `False` (no crash on `root=None`) | Yes (`assert` passed) |
| **Task 1 (BST)** | Duplicate claim ID (`CLM-250` inserted twice) | Silently ignored; appears once in `inorder` | Yes |
| **Task 2 (Duplicates)** | Empty input list `[]` | Returns `[]` | Yes (`assert` passed) |
| **Task 2 (Duplicates)** | Single claim `[C1]` | Returns `[]` | Yes (`assert` passed) |
| **Task 2 (Duplicates)** | Exact duplicate (`CLM-01` & `CLM-02`) | Flagged as `EXACT DUPLICATE` | Yes |
| **Task 2 (Duplicates)** | Case + leading/trailing spaces (`"  pol-1001  "`) | Flagged as `NEAR-DUPLICATE (case/spacing)` | Yes |
| **Task 2 (Duplicates)** | Internal spacing + case (`"POL - 1002"` vs `"pol-1002"`, `"2026 - 10 - 08"`) | Flagged as `NEAR-DUPLICATE (case/spacing)` | Yes |
| **Task 2 (Duplicates)** | Same policy, different date / same date, different policy | Not flagged (distinct keys) | Yes |
| **Task 3 (Graph)** | Unreachable route (`settlement -> registration`) | Returns `None` (`unreachable`) | Yes |
| **Task 3 (Graph)** | Acyclic DAG vs rework cycle (`surveyor -> assessment`) | `None` on DAG; `assessment -> surveyor -> assessment` on cycle | Yes |
| **Task 4 (Sliding Window)** | Empty list `[]` | `(0, -1, -1)` | Yes |
| **Task 4 (Sliding Window)** | Boundary value exactly `100` | Resets streak (must strictly exceed `100`) | Yes |
| **Task 4 (Sliding Window)** | All values `> 100` | Full list length `4` | Yes |
| **Task 5 (Merge)** | Both empty / one empty / interleaved with duplicate `CLM-105` | Matches `sorted(a + b)` in every case | Yes (`assert` passed) |
