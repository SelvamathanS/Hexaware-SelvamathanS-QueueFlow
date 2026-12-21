# Day 1 – Set 2: Retail Banking Transaction Review (Complexity & Justification)

**Source:** [set2_retail_banking.py](set2_retail_banking.py) | **Output:** [output.txt](output.txt)

## Complexity Table

| Task | Algorithm / Data Structure | Best Case | Average Case | Worst Case | Space | Justification |
| --- | --- | --- | --- | --- | --- | --- |
| **1. Transaction Lookup** | Binary Search (sorted `list`) | `O(1)` (`1` cmp) | `O(log n)` (`15.66` cmp) | `O(log n)` (`17` cmp) | `O(1)` | Transaction IDs are sorted; binary search halves 100,000 IDs per step (**817.6x faster** than linear search over 1,000 lookups). |
| **1. Transaction Lookup** | Linear Search (`list`) | `O(1)` (`1` cmp) | `O(n)` (`50,677.3` cmp) | `O(n)` (`100,000` cmp) | `O(1)` | Baseline comparison; unacceptable for interactive auditor lookups at 100k+ daily volume. |
| **2. Statement Sort** | Insertion Sort (stable) | `O(n)` | `O(n^2)` | `O(n^2)` | `O(1)` | Stable and in-place; efficient for small or nearly chronological statements (`2,026.45 ms` on 5,000 rows). |
| **2. Statement Sort** | Merge Sort (stable) | `O(n log n)` | `O(n log n)` | `O(n log n)` | `O(n)` | Predictable `O(n log n)` runtime (`27.00 ms` on 5,000 rows — **75x faster** than insertion sort) while preserving tie order. |
| **3. Duplicate Postings (60s)** | Sort + Hash Map `(account, amount, merchant) -> (ts, txn)` | `O(n log n)` | `O(n log n)` | `O(n log n)` | `O(n)` | Exact timestamp delta check catches cross-minute duplicates (`10:00:50` → `10:01:20` = 30s) and ignores gaps `> 60s`. *(If input arrives strictly in timestamp order, sorting is skipped for `O(n)`.)* |
| **4. Review Queue & Reversal Stack** | Custom Singly Linked List (`Node` head/tail) | `O(1)` | `O(1)` | `O(1)` | `O(n)` | Built without library collections: FIFO guarantees fair chronological review; LIFO naturally reverses the most recent adjustment first. |
| **5. Daily Min & Max** | Divide-and-Conquer (recursive) | `O(n)` | `O(n)` | `O(n)` | `O(log n)` stack | Compares elements in pairs to cut comparisons (`165,534` vs `199,998`, **17.2% fewer**). Recursion depth for 100,000 rows is only `17`. |
| **5. Daily Min & Max** | Brute-Force Scan | `O(n)` | `O(n)` | `O(n)` | `O(1)` | `2(n - 1)` comparisons, zero recursion overhead. In CPython, iterative scan (`15.77 ms`) beat recursive D&C (`50.73 ms`) due to function-call/tuple overhead — illustrating why asymptotic comparison count and Python runtime constant factors both matter. |

## Why Stability Matters (Task 2)

A sort is **stable** if records with equal keys retain their original relative order. In banking statements, related postings frequently share the exact same timestamp:

```text
Original ledger order (same timestamp 2026-10-14 10:15:00):
  seq=2 | TXN-102 | ATM-Cash     | 500.00
  seq=3 | TXN-103 | ATM-Fee      |  25.00
  seq=5 | TXN-105 | SMS-AlertFee |  10.00
```

- Using `>` in **Insertion Sort** and `<=` in **Merge Sort** guarantees the output preserves `['TXN-102', 'TXN-103', 'TXN-105']` so the withdrawal always appears **before** its associated fee and alert charge.
- An unstable sort (or accidentally writing `<` instead of `<=` in merge sort) can reorder `ATM-Fee` before `ATM-Cash`, making running balances and audit trails look incorrect.

## Note on Task 3 Data Structure Choice

A plain `set` of `(account, amount, minute_bucket)` misses duplicates that straddle a minute boundary (e.g., `10:00:50` and `10:01:20`). Storing the latest `(timestamp, transaction)` in a `dict` keyed by `(account, round(amount, 2), merchant.strip().upper())` resolves lookups in `O(1)` average time, handles merchant casing differences (`Flipkart` vs `FLIPKART`), and accurately enforces the exact `0 <= delta <= 60` second rule.

## Note on Task 5 Comparison Count vs Theoretical Formula

For powers of two ($n = 2^k$), pair-wise D&C performs exactly $\frac{3n}{2} - 2$ comparisons. Because $n = 100{,}000$ is not a power of two, recursive halving produces occasional odd-sized leaves (1-element base cases instead of 2-element base cases), giving `165,534` comparisons — still **34,464 fewer** than brute-force's `199,998`.
