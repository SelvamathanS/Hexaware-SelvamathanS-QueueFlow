# Day 1 – Set 1: Retail Order Desk (Complexity & DS Rationale)

**Source:** [set1_retail_order_desk.py](set1_retail_order_desk.py) | **Output:** [output.txt](output.txt) | **Sample Data:** [orders_sample.csv](orders_sample.csv)

## Dataset Strategy (`orders.csv`)

To keep the repository lightweight while benchmarking the full **50,000-record** volume required by Task 1, a compact 50-row `orders_sample.csv` is committed here. When `set1_retail_order_desk.py` runs, it loads `orders.csv` if present in this folder; otherwise it deterministically generates a 50,000-row CSV (`seed=42`, with 5 deliberate duplicate-order pairs) in the OS temp directory, parses it via `csv.DictReader`, and removes the temp file on exit. Pass `--write-csv` to keep `orders.csv` on disk.

## Complexity & Data-Structure Rationale

| Task | Approach / Data Structure | Time (Best / Avg / Worst) | Space | Observed Benchmark | Rationale |
| --- | --- | --- | --- | --- | --- |
| **1. Order Lookup** | Linear Search on `list` | `O(1)` / `O(n)` / `O(n)` | `O(1)` | `1,299.586 ms` (500 lookups, avg `24,388.5` cmp) | Works on unsorted data, but scans ~half the file on average and all 50,000 rows on misses. |
| **1. Order Lookup** | Binary Search on sorted `list` | `O(1)` / `O(log n)` / `O(log n)` | `O(1)` | `3.285 ms` (500 lookups, avg `14.6` cmp) | Halves the search space each step (`ceil(log2(50000)) = 16` max). **395.6x faster** than linear search. |
| **2. Dispatch Ranking** | Insertion Sort (desc) | `O(n)` / `O(n^2)` / `O(n^2)` | `O(1)` | `11,227.70 ms` (10,000 orders) | Simple, stable, in-place; fast only on tiny or nearly sorted batches. |
| **2. Dispatch Ranking** | Merge Sort (desc) | `O(n log n)` / `O(n log n)` / `O(n log n)` | `O(n)` | `62.53 ms` (10,000 orders) | Guaranteed `O(n log n)` and stable (`>=` tie-break), avoiding quicksort worst cases. |
| **2. Dispatch Ranking** | Built-in `sorted()` (Timsort) | `O(n)` / `O(n log n)` / `O(n log n)` | `O(n)` | `7.00 ms` (10,000 orders) | C-implemented adaptive hybrid of merge + insertion sort; best choice for production Python. |
| **3. Duplicate Detection** | `dict` keyed by `(customerId, amount, YYYY-MM-DD HH:MM)` | `O(n)` / `O(n)` / `O(n^2)`* | `O(n)` | `60.76 ms` (50,000 orders, 5 pairs flagged) | Single pass with average `O(1)` hash lookup instead of `O(n^2)` pairwise comparison. *(Note: fixed minute buckets miss pairs crossing `:59` → `:00`; Set 2 uses an exact 60s delta check.)* |
| **4. Undo & Dispatch** | Custom Linked-List Stack & Queue vs `list` & `collections.deque` | `O(1)` push/pop/enq/deq | `O(n)` | Stack: `167.52 ms` vs `38.07 ms`; Queue: `130.83 ms` vs `51.81 ms` (50,000 ops) | Both implementations are `O(1)` per operation, avoiding `list.pop(0)`'s `O(n)` shift. Built-in `list`/`deque` are C-backed and ~2.5–4.4x faster with lower per-node memory overhead. |
| **5. Refund Change** | Greedy vs Bottom-Up DP | Greedy: `O(d log d + amt/min_coin)`; DP: `O(amount * d)` | Greedy: `O(1)` aux; DP: `O(amount)` | INR `2893`: both `9` notes; `[1,3,4]` for `6`: Greedy `3` vs DP `2` | Greedy works only on canonical currency systems (like INR/USD). Non-canonical sets break the greedy choice property; DP guarantees global optimality via optimal substructure. |

*\*Theoretical worst-case hashing with adversarial collisions; practically `O(n)` with CPython's hash function.*

## Typed Trace – Task 2 (First 3 Passes, Descending by Amount)

**Input:** `['O1:450', 'O2:1200', 'O3:300', 'O4:950', 'O5:1500', 'O6:700', 'O7:1200', 'O8:200']`

### Insertion Sort (first 3 outer-loop passes)

| Pass | Key Inserted | Action Taken | Array After Pass |
| --- | --- | --- | --- |
| **1** (`i=1`) | `O2:1200` | `450 < 1200` → shift `O1:450` right, place `O2:1200` at index 0 | `['O2:1200', 'O1:450', 'O3:300', 'O4:950', 'O5:1500', 'O6:700', 'O7:1200', 'O8:200']` |
| **2** (`i=2`) | `O3:300` | `450 >= 300` → no shifts, stays at index 2 | `['O2:1200', 'O1:450', 'O3:300', 'O4:950', 'O5:1500', 'O6:700', 'O7:1200', 'O8:200']` |
| **3** (`i=3`) | `O4:950` | Shift `O3:300` and `O1:450` right; stop at `O2:1200 >= 950`, insert at index 1 | `['O2:1200', 'O4:950', 'O1:450', 'O3:300', 'O5:1500', 'O6:700', 'O7:1200', 'O8:200']` |

**Final sorted:** `['O5:1500', 'O2:1200', 'O7:1200', 'O4:950', 'O6:700', 'O1:450', 'O3:300', 'O8:200']` (`O2` remains before `O7` — stable).

### Merge Sort (first 3 bottom-up merge steps)

| Merge Step | Recursion Depth | Left Sublist | Right Sublist | Merged Result |
| --- | --- | --- | --- | --- |
| **1** | 2 | `[450]` | `[1200]` | `[1200, 450]` |
| **2** | 2 | `[300]` | `[950]` | `[950, 300]` |
| **3** | 1 | `[1200, 450]` | `[950, 300]` | `[1200, 950, 450, 300]` |

## Task 5 – Why Greedy Fails

- **Set `[1, 3, 4]`, refund `6`:** Greedy picks `4` immediately, leaving `2`, forcing `1 + 1` → **3 coins** `[4, 1, 1]`. DP checks `dp[6] = min(dp[5]+1, dp[3]+1, dp[2]+1) = 2` → **2 coins** `[3, 3]`.
- **Set `[1, 5, 6, 9]`, refund `11`:** Greedy picks `9 + 1 + 1` → **3 coins**. DP finds `5 + 6` → **2 coins**.
