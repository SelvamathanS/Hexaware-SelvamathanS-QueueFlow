# Day 1 - Set 3: Hospital Appointment Desk Notes

Script: [set3_hospital_appointments.py](set3_hospital_appointments.py) | Output: [output.txt](output.txt)

## Complexity & Summary

| Task | Algorithm / DS | Time (Avg / Worst) | Space | Result | Reason |
| --- | --- | --- | --- | --- | --- |
| 1. Patient Lookup | Linear vs Binary search (20k, 1k lookups) | `O(n)` vs `O(log n)` | `O(1)` | `1,475.638 ms` (avg `9,779.0` cmp) vs `19.210 ms` (avg `13.34` cmp) | **76.8x faster** since patient IDs are sorted. |
| 2. Sort Roster | Selection sort by `(urgency, arrival_min)` | `O(n^2)` / `O(n^2)` | `O(1)` | `1,988` swaps, `1,310.58 ms` (2k rows) | Few swaps (`<= n-1`), but always does `n(n-1)/2` comparisons. |
| 2. Sort Roster | Quick sort (median-of-three pivot) | `O(n log n)` / `O(n^2)` | `O(log n)` avg | `12,810` swaps, `11.01 ms` (2k rows) | **119.0x faster** despite more swaps. Median-of-three helps avoid worst-case splits. |
| 3. Double Bookings | Hash dict `(patient_id, slot)` vs list scan | `O(n)` vs `O(n^2)` | `O(n)` | `2.987 ms` vs `1,003.335 ms` (5k rows, 97 conflicts) | **335.9x faster** than scanning a list every time. |
| 4. Walk-In & History | Linked-list Queue & Stack | `O(1)` per op | `O(n)` | FIFO tokens, LIFO history | Avoids `list.pop(0)` cost; matches real token/back-button behavior. |
| 5. Shift Schedule | DP (binary search) vs Greedy | Both `O(n log n)` | `O(n)` | Count: DP=`5`, ES=`3`, SD=`4`, EF=`5`; Weighted: DP=`180`, EF=`120` | DP works for both max count and max total duration. |

## Task 2 Sort Trace

Input: `[('A1', (3, 550)), ('A2', (1, 570)), ('A3', (4, 540)), ('A4', (2, 560)), ('A5', (1, 545)), ('A6', (2, 555))]`  
(Urgency `1`=Critical to `4`=Routine; ties broken by `arrival_min`.)

### Selection Sort (5 passes, 2 swaps)

| Pass | Min Found | Swap | Array After |
| --- | --- | --- | --- |
| 1 | `A5 (1, 545)` idx 4 | `0 <-> 4` | `[A5(1,545), A2(1,570), A3(4,540), A4(2,560), A1(3,550), A6(2,555)]` |
| 2 | `A2 (1, 570)` idx 1 | none | `[A5(1,545), A2(1,570), A3(4,540), A4(2,560), A1(3,550), A6(2,555)]` |
| 3 | `A6 (2, 555)` idx 5 | `2 <-> 5` | `[A5(1,545), A2(1,570), A6(2,555), A4(2,560), A1(3,550), A3(4,540)]` |
| 4 | `A4 (2, 560)` idx 3 | none | `[A5(1,545), A2(1,570), A6(2,555), A4(2,560), A1(3,550), A3(4,540)]` |
| 5 | `A1 (3, 550)` idx 4 | none | `[A5(1,545), A2(1,570), A6(2,555), A4(2,560), A1(3,550), A3(4,540)]` |

### Quick Sort (median-of-three Lomuto, 8 swaps)

1. `partition(0..5)`, pivot `A1 (3, 550)` -> idx `4`: `[A6, A2, A4, A5, A1, A3]`
2. `partition(0..3)`, pivot `A2 (1, 570)` -> idx `1`: `[A5, A2, A4, A6, A1, A3]`
3. `partition(2..3)`, pivot `A4 (2, 560)` -> idx `3`: `[A5, A2, A6, A4, A1, A3]`

## Swaps vs Speed

Selection sort only did `1,988` swaps on 2,000 items (at most `n - 1`), while quick sort did `12,810`. Quick sort was still ~119x faster because it does far fewer comparisons (`O(n log n)` vs `O(n^2)`).

## Task 5 - DP vs Greedy

Unweighted count (`S1`–`S8`):
- **DP:** `5` -> `['S2', 'S4', 'S5', 'S6', 'S8']`
- **Greedy earliest start:** `3` -> `['S1', 'S6', 'S8']` (`S1` is too long and blocks 3 slots)
- **Greedy shortest duration:** `4` -> `['S3', 'S5', 'S6', 'S8']` (`S3` overlaps both `S2` and `S4`)
- **Greedy earliest finish:** `5` -> `['S2', 'S4', 'S5', 'S6', 'S8']` (ties DP when all slots have weight `1`)

Weighted by duration (`W1=60m`, `W2=180m`, `W3=60m`):
- **Greedy earliest finish:** `W1 + W3` = `120 min` (wrong)
- **DP:** `W2` = `180 min` (optimal)

DP with binary search stays `O(n log n)` and works for both cases.
