"""
Day 1 - Set 3: Hospital Appointment Desk
Mavericks Segue 2026 | Python Track (Standard Library Only)

Tasks:
1. Implement linear and binary search over 20,000 patient records keyed by
   patient ID; measure time for 1,000 look-ups and explain the result.
2. Sort appointments by (urgency_level, arrival_time) using selection sort and
   quick sort; compare number of swaps and running time (plus step trace).
3. Detect double-booked slots (same patient and slot) with a hash-based structure
   and benchmark against an O(n^2) list scan.
4. Model walk-in token line with a Queue and 'recent patients viewed' history
   with a Stack, each implemented from scratch.
5. Use Dynamic Programming to find the maximum number of non-overlapping
   appointments a doctor can attend in a shift given overlapping slots with
   different durations, and compare with greedy strategies (including a bonus
   weighted/total-duration variant showing why DP generalizes better).
"""

from __future__ import annotations

import bisect
import random
import sys
import time
from dataclasses import dataclass
from typing import Dict, List, Optional, Tuple


SEED = 42
PATIENT_COUNT = 20_000
LOOKUP_COUNT = 1_000
SORT_BENCH_COUNT = 2_000


@dataclass(frozen=True)
class Patient:
    patient_id: str
    name: str
    age: int


@dataclass(frozen=True)
class Appointment:
    appt_id: str
    patient_id: str
    urgency: int       # 1 = Critical, 2 = High, 3 = Medium, 4 = Routine
    arrival_min: int   # Minutes since midnight (e.g., 540 = 09:00)

    @property
    def sort_key(self) -> Tuple[int, int]:
        return (self.urgency, self.arrival_min)


@dataclass(frozen=True)
class Slot:
    name: str
    start_min: int
    end_min: int

    @property
    def duration(self) -> int:
        return self.end_min - self.start_min


# ---------------------------------------------------------------------------
# Task 1: Linear vs Binary Search over 20,000 Patient Records (1,000 lookups)
# ---------------------------------------------------------------------------
def linear_search_patient(patients: List[Patient], target_id: str) -> Tuple[Optional[Patient], int]:
    cmps = 0
    for p in patients:
        cmps += 1
        if p.patient_id == target_id:
            return p, cmps
    return None, cmps


def binary_search_patient(patients: List[Patient], target_id: str) -> Tuple[Optional[Patient], int]:
    lo, hi = 0, len(patients) - 1
    cmps = 0
    while lo <= hi:
        mid = (lo + hi) // 2
        cmps += 1
        mid_id = patients[mid].patient_id
        if mid_id == target_id:
            return patients[mid], cmps
        if mid_id < target_id:
            lo = mid + 1
        else:
            hi = mid - 1
    return None, cmps


def run_task_1() -> None:
    print("=" * 72)
    print("TASK 1: Linear vs Binary Search over 20,000 Patient Records")
    print("=" * 72)
    rng = random.Random(SEED)
    patients = [
        Patient(f"PAT-{i:06d}", f"Patient_{i}", rng.randint(1, 90))
        for i in range(1, PATIENT_COUNT + 1)
    ]
    queries = [f"PAT-{rng.randint(1, PATIENT_COUNT):06d}" for _ in range(LOOKUP_COUNT)]

    t0 = time.perf_counter()
    lin_cmps = 0
    lin_hits = 0
    for q in queries:
        found, c = linear_search_patient(patients, q)
        lin_cmps += c
        lin_hits += int(found is not None)
    lin_ms = (time.perf_counter() - t0) * 1000

    t0 = time.perf_counter()
    bin_cmps = 0
    bin_hits = 0
    for q in queries:
        found, c = binary_search_patient(patients, q)
        bin_cmps += c
        bin_hits += int(found is not None)
    bin_ms = (time.perf_counter() - t0) * 1000

    print(f"Records: {PATIENT_COUNT:,} | Lookups: {LOOKUP_COUNT:,}")
    print(f"  Linear Search : hits={lin_hits}, total_time={lin_ms:8.3f} ms, avg_cmp={lin_cmps / LOOKUP_COUNT:,.1f}")
    print(f"  Binary Search : hits={bin_hits}, total_time={bin_ms:8.3f} ms, avg_cmp={bin_cmps / LOOKUP_COUNT:.2f}")
    print(f"  Speedup       : Binary Search is {lin_ms / bin_ms:,.1f}x faster")


# ---------------------------------------------------------------------------
# Task 2: Selection Sort vs Quick Sort by (urgency, arrival_time)
# ---------------------------------------------------------------------------
def selection_sort_appts(appts: List[Appointment], trace: bool = False) -> Tuple[List[Appointment], int]:
    arr = list(appts)
    n = len(arr)
    swaps = 0
    for i in range(n - 1):
        min_idx = i
        for j in range(i + 1, n):
            if arr[j].sort_key < arr[min_idx].sort_key:
                min_idx = j
        if min_idx != i:
            arr[i], arr[min_idx] = arr[min_idx], arr[i]
            swaps += 1
        if trace:
            print(f"  Selection Pass {i + 1}: {[(a.appt_id, a.sort_key) for a in arr]}")
    return arr, swaps


def quick_sort_appts(appts: List[Appointment], trace_lines: Optional[List[str]] = None) -> Tuple[List[Appointment], int]:
    arr = list(appts)
    swaps = 0

    def _median_of_three(lo: int, hi: int) -> int:
        mid = (lo + hi) // 2
        candidates = [(arr[lo].sort_key, lo), (arr[mid].sort_key, mid), (arr[hi].sort_key, hi)]
        candidates.sort(key=lambda x: x[0])
        return candidates[1][1]

    def _partition(lo: int, hi: int) -> int:
        nonlocal swaps
        p_idx = _median_of_three(lo, hi)
        if p_idx != hi:
            arr[p_idx], arr[hi] = arr[hi], arr[p_idx]
            swaps += 1
        pivot_key = arr[hi].sort_key
        i = lo
        for j in range(lo, hi):
            if arr[j].sort_key <= pivot_key:
                if i != j:
                    arr[i], arr[j] = arr[j], arr[i]
                    swaps += 1
                i += 1
        if i != hi:
            arr[i], arr[hi] = arr[hi], arr[i]
            swaps += 1
        if trace_lines is not None:
            trace_lines.append(
                f"partition({lo}..{hi}), pivot={pivot_key} -> pivot_idx={i}: "
                f"{[(a.appt_id, a.sort_key) for a in arr]}"
            )
        return i

    def _qs(lo: int, hi: int) -> None:
        if lo < hi:
            p = _partition(lo, hi)
            _qs(lo, p - 1)
            _qs(p + 1, hi)

    _qs(0, len(arr) - 1)
    return arr, swaps


def run_task_2() -> None:
    print("\n" + "=" * 72)
    print("TASK 2: Selection Sort vs Quick Sort by (urgency, arrival_time)")
    print("=" * 72)

    demo = [
        Appointment("A1", "PAT-01", 3, 550),
        Appointment("A2", "PAT-02", 1, 570),
        Appointment("A3", "PAT-03", 4, 540),
        Appointment("A4", "PAT-04", 2, 560),
        Appointment("A5", "PAT-05", 1, 545),
        Appointment("A6", "PAT-06", 2, 555),
    ]
    print("Sample appointments (id, (urgency, arrival_min)):")
    print(" ", [(a.appt_id, a.sort_key) for a in demo])

    print("\n[Selection Sort full pass trace]")
    s_demo, s_demo_swaps = selection_sort_appts(demo, trace=True)
    print(f"  Swaps: {s_demo_swaps}")

    print("\n[Quick Sort partition trace (median-of-three pivot)]")
    q_trace: List[str] = []
    q_demo, q_demo_swaps = quick_sort_appts(demo, trace_lines=q_trace)
    for line in q_trace:
        print(f"  {line}")
    print(f"  Swaps: {q_demo_swaps}")

    # Benchmark on 2,000 appointments
    rng = random.Random(SEED)
    bulk = [
        Appointment(f"A-{i:04d}", f"PAT-{rng.randint(1, 5000):05d}", rng.randint(1, 4), rng.randint(480, 1080))
        for i in range(SORT_BENCH_COUNT)
    ]

    t0 = time.perf_counter()
    res_sel, sel_swaps = selection_sort_appts(bulk)
    sel_ms = (time.perf_counter() - t0) * 1000

    t0 = time.perf_counter()
    res_qck, qck_swaps = quick_sort_appts(bulk)
    qck_ms = (time.perf_counter() - t0) * 1000

    keys_match = [a.sort_key for a in res_sel] == [a.sort_key for a in res_qck]
    print(f"\n[Benchmark on {SORT_BENCH_COUNT:,} appointments]")
    print(f"  Selection Sort : swaps={sel_swaps:6,d}, time={sel_ms:8.2f} ms")
    print(f"  Quick Sort     : swaps={qck_swaps:6,d}, time={qck_ms:8.2f} ms")
    print(f"  Sort keys match: {keys_match}")
    print("  Note: Selection Sort minimizes swaps (<= n-1), while Quick Sort")
    print("        performs far fewer comparisons (O(n log n) vs O(n^2)) and runs much faster.")


# ---------------------------------------------------------------------------
# Task 3: Double-Booked Slot Detection (Hash Map vs O(n^2) List Scan)
# ---------------------------------------------------------------------------
def detect_double_bookings_hash(bookings: List[Tuple[str, str, str]]) -> List[Tuple[str, str, str, str]]:
    """bookings: (appt_id, patient_id, slot_str). O(n) average."""
    seen: Dict[Tuple[str, str], str] = {}
    conflicts: List[Tuple[str, str, str, str]] = []
    for appt_id, patient_id, slot_str in bookings:
        key = (patient_id, slot_str)
        if key in seen:
            conflicts.append((seen[key], appt_id, patient_id, slot_str))
        else:
            seen[key] = appt_id
    return conflicts


def detect_double_bookings_list_scan(bookings: List[Tuple[str, str, str]]) -> List[Tuple[str, str, str, str]]:
    """Naive O(n^2) nested list scan for benchmark comparison."""
    conflicts: List[Tuple[str, str, str, str]] = []
    seen_list: List[Tuple[str, str, str]] = []
    for appt_id, patient_id, slot_str in bookings:
        matched_id: Optional[str] = None
        for prev_id, prev_pat, prev_slot in seen_list:
            if prev_pat == patient_id and prev_slot == slot_str:
                matched_id = prev_id
                break
        if matched_id is not None:
            conflicts.append((matched_id, appt_id, patient_id, slot_str))
        else:
            seen_list.append((appt_id, patient_id, slot_str))
    return conflicts


def run_task_3() -> None:
    print("\n" + "=" * 72)
    print("TASK 3: Double-Booked Slot Detection (Hash Map vs List Scan)")
    print("=" * 72)
    rng = random.Random(SEED)
    slots = [f"2026-10-14 {h:02d}:{m:02d}" for h in range(9, 17) for m in (0, 15, 30, 45)]
    bookings: List[Tuple[str, str, str]] = [
        (f"BK-{i:05d}", f"PAT-{rng.randint(1, 5000):05d}", rng.choice(slots))
        for i in range(1, 4_996)
    ]
    # Inject 5 deterministic double-bookings
    bookings.extend([
        ("BK-04996", "PAT-00010", "2026-10-14 10:15"),
        ("BK-04997", "PAT-00010", "2026-10-14 10:15"),
        ("BK-04998", "PAT-00022", "2026-10-14 14:30"),
        ("BK-04999", "PAT-00022", "2026-10-14 14:30"),
        ("BK-05000", "PAT-00033", "2026-10-14 11:00"),
    ])

    t0 = time.perf_counter()
    hash_conflicts = detect_double_bookings_hash(bookings)
    hash_ms = (time.perf_counter() - t0) * 1000

    t0 = time.perf_counter()
    list_conflicts = detect_double_bookings_list_scan(bookings)
    list_ms = (time.perf_counter() - t0) * 1000

    print(f"Total bookings checked: {len(bookings):,}")
    print(f"  Hash Map O(n)    : conflicts={len(hash_conflicts)}, time={hash_ms:7.3f} ms")
    print(f"  List Scan O(n^2) : conflicts={len(list_conflicts)}, time={list_ms:7.3f} ms")
    print(f"  Speedup          : Hash Map is {list_ms / hash_ms:,.1f}x faster")
    print(f"  Results identical: {hash_conflicts == list_conflicts}")
    print("  Sample conflicts (up to 5):")
    for first_id, second_id, pat_id, slot in hash_conflicts[-5:]:
        print(f"    DOUBLE-BOOKED: {pat_id} at {slot} ({first_id} & {second_id})")


# ---------------------------------------------------------------------------
# Task 4: From-Scratch Walk-in Token Queue & Recent Patients Stack
# ---------------------------------------------------------------------------
class _Node:
    __slots__ = ("value", "next")

    def __init__(self, value: str, next_node: Optional["_Node"] = None) -> None:
        self.value = value
        self.next = next_node


class TokenQueue:
    """FIFO linked-list queue for walk-in tokens."""

    def __init__(self) -> None:
        self._head: Optional[_Node] = None
        self._tail: Optional[_Node] = None
        self._size = 0

    def enqueue(self, token: str) -> None:
        node = _Node(token)
        if self._tail is None:
            self._head = self._tail = node
        else:
            self._tail.next = node
            self._tail = node
        self._size += 1

    def dequeue(self) -> str:
        if self._head is None:
            raise IndexError("No tokens waiting in queue")
        val = self._head.value
        self._head = self._head.next
        if self._head is None:
            self._tail = None
        self._size -= 1
        return val

    def __len__(self) -> int:
        return self._size


class RecentPatientsStack:
    """LIFO linked-list stack for 'recent patients viewed' history."""

    def __init__(self) -> None:
        self._top: Optional[_Node] = None
        self._size = 0

    def push(self, patient_info: str) -> None:
        self._top = _Node(patient_info, self._top)
        self._size += 1

    def pop(self) -> str:
        if self._top is None:
            raise IndexError("No patient history available")
        val = self._top.value
        self._top = self._top.next
        self._size -= 1
        return val

    def peek(self) -> str:
        if self._top is None:
            raise IndexError("No patient history available")
        return self._top.value

    def __len__(self) -> int:
        return self._size


def run_task_4() -> None:
    print("\n" + "=" * 72)
    print("TASK 4: Walk-In Token Queue & Recent Patients Viewed Stack")
    print("=" * 72)

    tq = TokenQueue()
    for token in ["T-01 (PAT-00101)", "T-02 (PAT-00205)", "T-03 (PAT-00319)"]:
        tq.enqueue(token)
    print("Walk-in Token Line (FIFO):")
    print(f"  Serving #1 : {tq.dequeue()}")
    print(f"  Serving #2 : {tq.dequeue()}")
    print(f"  Waiting    : {len(tq)}")

    history = RecentPatientsStack()
    for p in ["PAT-00101 - Meera K.", "PAT-00205 - Arjun R.", "PAT-00319 - Priya N."]:
        history.push(p)
    print("\nRecent Patients Viewed History (LIFO):")
    print(f"  Most recent (peek) : {history.peek()}")
    print(f"  Back #1 (pop)      : {history.pop()}")
    print(f"  Back #2 (pop)      : {history.pop()}")
    print(f"  Remaining          : {len(history)}")


# ---------------------------------------------------------------------------
# Task 5: Interval Scheduling (DP vs Greedy)
# ---------------------------------------------------------------------------
def dp_max_appointments(slots: List[Slot], weighted_by_duration: bool = False) -> Tuple[int, List[Slot]]:
    """
    DP interval scheduling in O(n log n):
      - weighted_by_duration=False: maximizes appointment COUNT.
      - weighted_by_duration=True : maximizes total attended MINUTES.
    """
    if not slots:
        return 0, []
    ordered = sorted(slots, key=lambda s: (s.end_min, s.start_min))
    ends = [s.end_min for s in ordered]
    n = len(ordered)

    dp = [0] * (n + 1)
    take = [False] * n
    prev_idx = [0] * n

    for i in range(1, n + 1):
        s = ordered[i - 1]
        # Latest compatible slot index (1-based in dp) where end_min <= s.start_min
        p = bisect.bisect_right(ends, s.start_min, 0, i - 1)
        prev_idx[i - 1] = p
        val = s.duration if weighted_by_duration else 1
        if dp[p] + val > dp[i - 1]:
            dp[i] = dp[p] + val
            take[i - 1] = True
        else:
            dp[i] = dp[i - 1]

    # Reconstruct chosen schedule
    chosen: List[Slot] = []
    i = n
    while i > 0:
        if take[i - 1]:
            chosen.append(ordered[i - 1])
            i = prev_idx[i - 1]
        else:
            i -= 1
    chosen.reverse()
    return dp[n], chosen


def greedy_schedule(slots: List[Slot], mode: str) -> List[Slot]:
    if mode == "earliest_start":
        ordered = sorted(slots, key=lambda s: (s.start_min, s.end_min))
    elif mode == "shortest_duration":
        ordered = sorted(slots, key=lambda s: (s.duration, s.end_min))
    elif mode == "earliest_finish":
        ordered = sorted(slots, key=lambda s: (s.end_min, s.start_min))
    else:
        raise ValueError(f"Unknown mode: {mode}")

    chosen: List[Slot] = []
    for s in ordered:
        # Conflict check against already chosen intervals (needed for shortest_duration)
        if all(s.end_min <= c.start_min or s.start_min >= c.end_min for c in chosen):
            chosen.append(s)
    return sorted(chosen, key=lambda s: s.start_min)


def _fmt_time(m: int) -> str:
    return f"{m // 60:02d}:{m % 60:02d}"


def run_task_5() -> None:
    print("\n" + "=" * 72)
    print("TASK 5: Max Appointments in a Shift (Dynamic Programming vs Greedy)")
    print("=" * 72)

    # Shift slots designed to expose failures of earliest-start and shortest-duration greedy
    shift_slots = [
        Slot("S1", 540, 720),  # 09:00-12:00 (180m) - long early slot blocks 3 shorter ones
        Slot("S2", 555, 600),  # 09:15-10:00 (45m)
        Slot("S3", 590, 620),  # 09:50-10:20 (30m) - shortest bridges S2 and S4!
        Slot("S4", 615, 675),  # 10:15-11:15 (60m)
        Slot("S5", 675, 720),  # 11:15-12:00 (45m)
        Slot("S6", 720, 780),  # 12:00-13:00 (60m)
        Slot("S7", 750, 810),  # 12:30-13:30 (60m)
        Slot("S8", 780, 840),  # 13:00-14:00 (60m)
    ]
    print("Available shift slots:")
    for s in shift_slots:
        print(f"  {s.name}: {_fmt_time(s.start_min)}-{_fmt_time(s.end_min)} ({s.duration} min)")

    dp_cnt, dp_sched = dp_max_appointments(shift_slots, weighted_by_duration=False)
    g_start = greedy_schedule(shift_slots, "earliest_start")
    g_short = greedy_schedule(shift_slots, "shortest_duration")
    g_finish = greedy_schedule(shift_slots, "earliest_finish")

    print("\n[Objective A: Maximize NUMBER of appointments]")
    print(f"  DP (optimal)               : {dp_cnt} -> {[s.name for s in dp_sched]}")
    print(f"  Greedy (earliest start)    : {len(g_start)} -> {[s.name for s in g_start]}")
    print(f"  Greedy (shortest duration) : {len(g_short)} -> {[s.name for s in g_short]}")
    print(f"  Greedy (earliest finish)   : {len(g_finish)} -> {[s.name for s in g_finish]}")

    # Bonus comparison: Maximize total consultation minutes (even earliest-finish greedy fails!)
    weighted_slots = [
        Slot("W1", 540, 600),  # 09:00-10:00 (60m)
        Slot("W2", 570, 750),  # 09:30-12:30 (180m)
        Slot("W3", 615, 675),  # 10:15-11:15 (60m)
    ]
    dp_mins, dp_w_sched = dp_max_appointments(weighted_slots, weighted_by_duration=True)
    gf_w = greedy_schedule(weighted_slots, "earliest_finish")
    gf_mins = sum(s.duration for s in gf_w)
    print("\n[Objective B (Weighted / Different Durations): Maximize TOTAL minutes]")
    print(f"  DP (optimal)             : {dp_mins} min -> {[s.name for s in dp_w_sched]}")
    print(f"  Greedy (earliest finish) : {gf_mins} min -> {[s.name for s in gf_w]}  (SUBOPTIMAL)")


def main() -> None:
    print("DAY 1 - SET 3: HOSPITAL APPOINTMENT DESK")
    print(f"Python {sys.version.split()[0]} | Seed={SEED}\n")
    run_task_1()
    run_task_2()
    run_task_3()
    run_task_4()
    run_task_5()


if __name__ == "__main__":
    main()
