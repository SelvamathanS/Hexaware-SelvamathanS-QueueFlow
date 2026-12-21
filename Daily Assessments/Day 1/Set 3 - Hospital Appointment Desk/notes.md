# Day 1 – Set 3: Hospital Appointment Desk (Trace, Complexity & DP vs Greedy)

**Source:** [set3_hospital_appointments.py](set3_hospital_appointments.py) | **Output:** [output.txt](output.txt)

## Complexity & Data-Structure Summary

| Task | Algorithm / Data Structure | Time (Avg / Worst) | Space | Measured Result | Choice Rationale |
| --- | --- | --- | --- | --- | --- |
| **1. Patient Lookup** | Linear vs Binary Search (20,000 records, 1,000 lookups) | Linear: `O(n)` / Binary: `O(log n)` | `O(1)` | `1,251.056 ms` (avg `9,779.0` cmp) vs `5.371 ms` (avg `13.34` cmp) | **232.9x speedup** with binary search since patient IDs are sorted. |
| **2. Urgency Roster Sort** | Selection Sort by `(urgency, arrival_min)` | `O(n^2)` / `O(n^2)` | `O(1)` | `1,988` swaps, `1,076.66 ms` (2,000 rows) | At most `n - 1` swaps (good only if writes are very expensive), but always performs `n(n-1)/2` comparisons. |
| **2. Urgency Roster Sort** | Quick Sort (median-of-three pivot) | `O(n log n)` / `O(n^2)` | `O(log n)` avg | `10,554` swaps, `9.47 ms` (2,000 rows) | **113.7x faster** than selection sort despite doing more swaps; median-of-three pivot prevents degenerate splits on sorted rosters. *(Note: both are unstable; tie-breaking explicitly by `arrival_min` ensures deterministic ordering.)* |
| **3. Double-Booking Check** | Hash Map `(patient_id, slot) -> appt_id` vs List Scan | Hash: `O(n)` / List: `O(n^2)` | `O(n)` | `2.509 ms` vs `960.701 ms` (5,000 bookings, 97 conflicts) | **382.9x faster**. A nested list scan does ~12.5M comparisons at 5k bookings and would exceed billions at hospital-network scale (50k+ bookings). |
| **4. Walk-In & History** | From-scratch linked-list Queue & Stack | `O(1)` per op | `O(n)` | FIFO token queue & LIFO viewed-patient stack | Avoids `list.pop(0)`'s `O(n)` shift; enforces strict token fairness (FIFO) and instant "back to previous patient" navigation (LIFO). |
| **5. Shift Scheduling** | DP (`bisect_right`) vs Greedy | DP: `O(n log n)` / Greedy: `O(n log n)` | `O(n)` | Count: DP=`5`, Earliest-Start=`3`, Shortest=`4`, Earliest-Finish=`5`; Weighted min: DP=`180`, EF=`120` | DP handles both maximum-count **and** maximum-duration/priority objectives optimally without relying on fragile greedy assumptions. |

## Typed Sort Trace – Task 2

**Input:** `[('A1', (3, 550)), ('A2', (1, 570)), ('A3', (4, 540)), ('A4', (2, 560)), ('A5', (1, 545)), ('A6', (2, 555))]`  
*(Urgency: `1` = Critical, `2` = High, `3` = Medium, `4` = Routine; ties broken by `arrival_min`.)*

### Selection Sort (full 5 passes, total swaps = 2)

| Pass | Selected Min | Swap Performed | Array After Pass |
| --- | --- | --- | --- |
| **1** | `A5 (1, 545)` at idx 4 | swap idx `0 ↔ 4` (`A1 ↔ A5`) | `[A5(1,545), A2(1,570), A3(4,540), A4(2,560), A1(3,550), A6(2,555)]` |
| **2** | `A2 (1, 570)` at idx 1 | none (already in place) | `[A5(1,545), A2(1,570), A3(4,540), A4(2,560), A1(3,550), A6(2,555)]` |
| **3** | `A6 (2, 555)` at idx 5 | swap idx `2 ↔ 5` (`A3 ↔ A6`) | `[A5(1,545), A2(1,570), A6(2,555), A4(2,560), A1(3,550), A3(4,540)]` |
| **4** | `A4 (2, 560)` at idx 3 | none | `[A5(1,545), A2(1,570), A6(2,555), A4(2,560), A1(3,550), A3(4,540)]` |
| **5** | `A1 (3, 550)` at idx 4 | none | `[A5(1,545), A2(1,570), A6(2,555), A4(2,560), A1(3,550), A3(4,540)]` |

### Quick Sort (median-of-three Lomuto partition, total swaps = 8)

1. `partition(0..5)`, pivot = `A1 (3, 550)` → placed at index `4`: `[A6, A2, A4, A5, A1, A3]`
2. `partition(0..3)`, pivot = `A2 (1, 570)` → placed at index `1`: `[A5, A2, A4, A6, A1, A3]`
3. `partition(2..3)`, pivot = `A4 (2, 560)` → placed at index `3`: `[A5, A2, A6, A4, A1, A3]`

## Swap vs Runtime Trade-off

- **Selection Sort** performs at most `n - 1` swaps (`1,988` on 2,000 items), minimizing memory writes.
- **Quick Sort** swaps far more (`10,554` swaps), yet runs **~114x faster** because comparisons drop from ~2,000,000 (`O(n^2)`) to ~22,000 (`O(n log n)`).

## Task 5 – Dynamic Programming vs Greedy Comparison

For **unweighted maximum count** on the 8 shift slots (`S1`–`S8`):
- **DP (optimal):** `5` appointments → `['S2', 'S4', 'S5', 'S6', 'S8']`
- **Greedy (earliest start):** `3` appointments → `['S1', 'S6', 'S8']` *(fails because `S1` is 3 hours long and blocks three shorter slots)*
- **Greedy (shortest duration):** `4` appointments → `['S3', 'S5', 'S6', 'S8']` *(fails because `S3` straddles `S2` and `S4`)*
- **Greedy (earliest finish):** `5` appointments → `['S2', 'S4', 'S5', 'S6', 'S8']` *(matches DP only when every appointment has equal weight `1`)*

When appointments have **different durations/weights** (Objective B: maximize total consultation minutes with `W1=09:00-10:00 (60m)`, `W2=09:30-12:30 (180m)`, `W3=10:15-11:15 (60m)`):
- **Greedy (earliest finish):** picks `W1 + W3` = **`120 min`** (suboptimal).
- **DP:** picks `W2` = **`180 min`** (optimal).

Using DP with `bisect_right` to compute `p[i]` runs in `O(n log n)` and remains optimal whether slots are unweighted or weighted by duration/urgency.
