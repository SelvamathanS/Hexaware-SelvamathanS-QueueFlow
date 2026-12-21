# Day 1 - Set 1: Retail Order Desk Notes

Script: [set1_retail_order_desk.py](set1_retail_order_desk.py) | Output: [output.txt](output.txt) | Sample CSV: [orders_sample.csv](orders_sample.csv)

## Data Note

Only a 50-row `orders_sample.csv` is saved in the repo. The script reads `orders.csv` if present; otherwise it generates 50,000 rows (`seed=42`, with 5 duplicate pairs) in a temp file and cleans it up on exit. Pass `--write-csv` to keep `orders.csv`.

## Complexity & Why We Picked Each DS

| Task | Approach / DS | Time (Best / Avg / Worst) | Space | Result | Reason |
| --- | --- | --- | --- | --- | --- |
| 1. Order Lookup | Linear search (`list`) | `O(1)` / `O(n)` / `O(n)` | `O(1)` | `1,299.586 ms` (avg `24,388.5` cmp) | Works unsorted, but slow for 50k rows. |
| 1. Order Lookup | Binary search (sorted `list`) | `O(1)` / `O(log n)` / `O(log n)` | `O(1)` | `3.285 ms` (avg `14.6` cmp) | Cuts range in half each step (max 16 cmp). **395.6x faster**. |
| 2. Dispatch Sort | Insertion sort (desc) | `O(n)` / `O(n^2)` / `O(n^2)` | `O(1)` | `11,227.70 ms` (10k rows) | Simple, stable, in-place. Only good for small or nearly sorted lists. |
| 2. Dispatch Sort | Merge sort (desc) | `O(n log n)` / `O(n log n)` / `O(n log n)` | `O(n)` | `62.53 ms` (10k rows) | Always `O(n log n)` and stable (`>=` keeps order on ties). |
| 2. Dispatch Sort | `sorted()` (Timsort) | `O(n)` / `O(n log n)` / `O(n log n)` | `O(n)` | `7.00 ms` (10k rows) | Built-in C implementation, fastest in real code. |
| 3. Duplicate Check | `dict` keyed by `(customerId, amount, YYYY-MM-DD HH:MM)` | `O(n)` / `O(n)` / `O(n^2)`* | `O(n)` | `60.76 ms` (50k rows, 5 pairs) | Single pass instead of nested loops. *(Minute buckets miss `:59` -> `:00` pairs; Set 2 handles exact 60s gap.)* |
| 4. Undo & Dispatch | Linked-list Stack/Queue vs `list`/`deque` | `O(1)` per op | `O(n)` | Stack: `167.52` vs `38.07 ms`; Queue: `130.83` vs `51.81 ms` | Both avoid `list.pop(0)` shifting. Built-in `list`/`deque` are faster since they're in C. |
| 5. Refund Change | Greedy vs DP | Greedy: `O(d log d + amt/min)`; DP: `O(amount * d)` | Greedy: `O(1)`; DP: `O(amount)` | INR `2893`: both `9`; `[1,3,4]` for `6`: Greedy `3`, DP `2` | Greedy only works on standard coin sets like INR. DP always finds the minimum. |

*\*Worst-case hashing with heavy collisions; in practice `O(n)`.*

## Task 2 Trace (First 3 Passes, Desc by Amount)

Input: `['O1:450', 'O2:1200', 'O3:300', 'O4:950', 'O5:1500', 'O6:700', 'O7:1200', 'O8:200']`

### Insertion Sort

| Pass | Key | What Happened | Array After |
| --- | --- | --- | --- |
| 1 (`i=1`) | `O2:1200` | `450 < 1200`, shift `O1` right | `['O2:1200', 'O1:450', 'O3:300', 'O4:950', 'O5:1500', 'O6:700', 'O7:1200', 'O8:200']` |
| 2 (`i=2`) | `O3:300` | `450 >= 300`, no shift | `['O2:1200', 'O1:450', 'O3:300', 'O4:950', 'O5:1500', 'O6:700', 'O7:1200', 'O8:200']` |
| 3 (`i=3`) | `O4:950` | shift `O3` and `O1`, insert at index 1 | `['O2:1200', 'O4:950', 'O1:450', 'O3:300', 'O5:1500', 'O6:700', 'O7:1200', 'O8:200']` |

Final: `['O5:1500', 'O2:1200', 'O7:1200', 'O4:950', 'O6:700', 'O1:450', 'O3:300', 'O8:200']` (`O2` stays before `O7`, so stable).

### Merge Sort (First 3 Bottom-Up Merges)

| Step | Depth | Left | Right | Merged |
| --- | --- | --- | --- | --- |
| 1 | 2 | `[450]` | `[1200]` | `[1200, 450]` |
| 2 | 2 | `[300]` | `[950]` | `[950, 300]` |
| 3 | 1 | `[1200, 450]` | `[950, 300]` | `[1200, 950, 450, 300]` |

## Task 5 - Where Greedy Fails

- **`[1, 3, 4]`, refund `6`:** Greedy takes `4, 1, 1` (3 coins). DP takes `3, 3` (2 coins).
- **`[1, 5, 6, 9]`, refund `11`:** Greedy takes `9, 1, 1` (3 coins). DP takes `5, 6` (2 coins).
