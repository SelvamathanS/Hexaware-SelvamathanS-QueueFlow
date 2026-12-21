# Day 1 - Set 2: Retail Banking Transaction Review Notes

Script: [set2_retail_banking.py](set2_retail_banking.py) | Output: [output.txt](output.txt)

## Complexity Table

| Task | Algorithm / DS | Best | Avg | Worst | Space | Notes |
| --- | --- | --- | --- | --- | --- | --- |
| 1. Txn Lookup | Binary search (`list`) | `O(1)` (`1` cmp) | `O(log n)` (`15.66` cmp) | `O(log n)` (`17` cmp) | `O(1)` | IDs are already sorted. **635.7x faster** than linear for 1k lookups. |
| 1. Txn Lookup | Linear search (`list`) | `O(1)` (`1` cmp) | `O(n)` (`50,677.3` cmp) | `O(n)` (`100,000` cmp) | `O(1)` | Too slow at 100k+ records. |
| 2. Statement Sort | Insertion sort (stable) | `O(n)` | `O(n^2)` | `O(n^2)` | `O(1)` | `5,137.65 ms` on 5k rows; good only for tiny/almost sorted data. |
| 2. Statement Sort | Merge sort (stable) | `O(n log n)` | `O(n log n)` | `O(n log n)` | `O(n)` | `38.08 ms` on 5k rows (**134.9x faster**) and keeps tie order. |
| 3. Duplicate Postings | Sort + `dict` `(account, amount, merchant) -> (ts, txn)` | `O(n log n)` | `O(n log n)` | `O(n log n)` | `O(n)` | Catches exact `<= 60s` gaps even across minute boundaries (or `O(n)` if already sorted). |
| 4. Queue & Stack | Custom singly linked list | `O(1)` | `O(1)` | `O(1)` | `O(n)` | FIFO for fair review order, LIFO to undo the latest adjustment. |
| 5. Daily Min/Max | Divide-and-conquer (recursive) | `O(n)` | `O(n)` | `O(n)` | `O(log n)` | `165,534` cmp vs `199,998` (**17.2% fewer**). |
| 5. Daily Min/Max | Brute-force scan | `O(n)` | `O(n)` | `O(n)` | `O(1)` | More comparisons (`2(n-1)`), but faster in Python (`12.99 ms` vs `63.46 ms`) because no recursion overhead. |

## Why Stability Matters (Task 2)

Some transactions share the same timestamp:

```text
2026-10-14 10:15:00
  seq=2 | TXN-102 | ATM-Cash     | 500.00
  seq=3 | TXN-103 | ATM-Fee      |  25.00
  seq=5 | TXN-105 | SMS-AlertFee |  10.00
```

- Using `>` in insertion sort and `<=` in merge sort keeps `['TXN-102', 'TXN-103', 'TXN-105']` in original order.
- An unstable sort (or using `<` instead of `<=`) could put the fee before the ATM withdrawal.

## Task 3 DS Note

A `set` with minute buckets misses pairs like `10:00:50` and `10:01:20`. Using a `dict` keyed by `(account, round(amount, 2), merchant.strip().upper())` to store the latest `(timestamp, txn)` handles case differences and checks the exact `0 <= delta <= 60` seconds.

## Task 5 Comparison Count

Pairwise divide-and-conquer gives exactly $\frac{3n}{2} - 2$ comparisons when $n$ is a power of 2. Since `100,000` isn't a power of 2, some branches hit 1-element leaves, giving `165,534` comparisons — still **34,464 fewer** than brute force's `199,998`.
