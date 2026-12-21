# Day 2 - Set 2: Insurance Claims Processing Notes

Script: [set2_insurance_claims.py](set2_insurance_claims.py) | Output: [output.txt](output.txt)

## Complexity Table

| Task | Solution / Pattern | Time | Space | Key Detail |
| --- | --- | --- | --- | --- |
| 1. Claim ID BST | `ClaimBST` (insert, search, 3 traversals) | Insert/Search `O(h)`; Traversals `O(n)` | `O(n)` nodes; `O(h)` stack | `inorder` (left -> root -> right) gives sorted ascending order. |
| 2. Duplicate Claims | `dict` on normalized `(policy_no, incident_date)` | `O(n * L)` (`L` = key len) | `O(n)` | `re.sub(r"\s+", "", val).upper()` removes spaces and case differences. |
| 3. Stage Routing & Loops | Directed graph + BFS + 3-color DFS | `O(V + E)` | `O(V + E)` | BFS gives fewest-hop path; DFS finds directed cycles via gray nodes. |
| 4. Claims > 100 Streak | Reset sliding window | `O(n)` | `O(1)` | Moves `left = right + 1` whenever `count <= 100`. |
| 5. Merge Claim Lists | Two-pointer merge | `O(n + m)` | `O(n + m)` | Merges two sorted lists directly without re-sorting (`<=` keeps dups). |

## Collision Handling (Task 2)

1. **Normalize before hashing:** Values like `"  pol-1001  "` or `"POL - 1002"` are stripped of spaces and uppercased first so near-duplicates intentionally share the same key.
2. **Real hash collisions in `dict`:** Different keys can still hit the same bucket. Python `dict` uses open addressing with probing and still compares full tuple equality (`==`), so unrelated policies are never wrongly flagged.

## Edge-Case Tests

| Task | Test Case | Expected | Result |
| --- | --- | --- | --- |
| Task 1 (BST) | Empty BST (`inorder()`, `search('CLM-000')`) | `[]` and `False` | Passed (`assert`) |
| Task 1 (BST) | Duplicate ID (`CLM-250` twice) | Ignored; appears once | Passed |
| Task 2 (Duplicates) | Empty list `[]` | `[]` | Passed (`assert`) |
| Task 2 (Duplicates) | Single claim `[C1]` | `[]` | Passed (`assert`) |
| Task 2 (Duplicates) | Exact dup (`CLM-01` & `CLM-02`) | `EXACT DUPLICATE` | Passed |
| Task 2 (Duplicates) | Outer spaces + case (`"  pol-1001  "`) | `NEAR-DUPLICATE (case/spacing)` | Passed |
| Task 2 (Duplicates) | Inner spaces + case (`"POL - 1002"`, `"2026 - 10 - 08"`) | `NEAR-DUPLICATE (case/spacing)` | Passed |
| Task 2 (Duplicates) | Same policy/diff date & diff policy/same date | Not flagged | Passed |
| Task 3 (Graph) | Unreachable (`settlement -> registration`) | `None` | Passed |
| Task 3 (Graph) | DAG vs loop (`surveyor -> assessment`) | `None` vs `assessment -> surveyor -> assessment` | Passed |
| Task 4 (Window) | Empty list `[]` | `(0, -1, -1)` | Passed |
| Task 4 (Window) | Exactly `100` | Resets streak (`>` required) | Passed |
| Task 4 (Window) | All `> 100` | Length `4` | Passed |
| Task 5 (Merge) | Both empty, one empty, interleaved + dup `CLM-105` | Matches `sorted(a + b)` | Passed (`assert`) |
