"""
Day 1 - Set 2: Retail Banking Transaction Review
Mavericks Segue 2026 | Python Track (Standard Library Only)

Tasks:
1. Search a sorted list of 100,000 transaction IDs using binary search; count
   comparisons for best, average, and worst cases and compare with linear search.
2. Sort a customer's statement by posting date using insertion sort and merge sort.
   Demonstrate stability when two transactions share the same timestamp.
3. Identify duplicate postings (same account, amount, and merchant within 60 seconds)
   using a hash map keyed by (account, amount, merchant).
4. Implement a FIFO Queue (manual-review backlog) and LIFO Stack (reverse last
   adjustment) from scratch without library collections.
5. Apply divide-and-conquer to find min and max transaction amount in a day's file,
   and compare comparisons and runtime against a brute-force linear scan.
"""

from __future__ import annotations

import random
import sys
import time
from dataclasses import dataclass
from datetime import datetime, timedelta
from typing import Dict, List, Optional, Tuple


SEED = 42
TXN_COUNT = 100_000


@dataclass(frozen=True)
class Transaction:
    txn_id: str
    account: str
    amount: float
    merchant: str
    posted_at: str  # YYYY-MM-DD HH:MM:SS
    seq_no: int = 0  # Original ledger sequence number for stability checks


# ---------------------------------------------------------------------------
# Task 1: Binary Search vs Linear Search on 100,000 Transaction IDs
# ---------------------------------------------------------------------------
def binary_search_ids(ids: List[str], target: str) -> Tuple[int, int]:
    """Return (index or -1, comparisons)."""
    low, high = 0, len(ids) - 1
    comparisons = 0
    while low <= high:
        mid = (low + high) // 2
        comparisons += 1
        val = ids[mid]
        if val == target:
            return mid, comparisons
        if val < target:
            low = mid + 1
        else:
            high = mid - 1
    return -1, comparisons


def linear_search_ids(ids: List[str], target: str) -> Tuple[int, int]:
    """Return (index or -1, comparisons)."""
    comparisons = 0
    for idx, val in enumerate(ids):
        comparisons += 1
        if val == target:
            return idx, comparisons
    return -1, comparisons


def run_task_1() -> None:
    print("=" * 72)
    print("TASK 1: Binary Search vs Linear Search on 100,000 Transaction IDs")
    print("=" * 72)
    txn_ids = [f"TXN-{i:07d}" for i in range(1, TXN_COUNT + 1)]
    mid_idx = (len(txn_ids) - 1) // 2

    cases = [
        ("Best case (binary hits root mid)", txn_ids[mid_idx]),
        ("First element (index 0)", txn_ids[0]),
        ("Worst case (not found)", "TXN-9999999"),
    ]
    for label, target in cases:
        t0 = time.perf_counter()
        b_idx, b_cmp = binary_search_ids(txn_ids, target)
        b_us = (time.perf_counter() - t0) * 1e6

        t0 = time.perf_counter()
        l_idx, l_cmp = linear_search_ids(txn_ids, target)
        l_us = (time.perf_counter() - t0) * 1e6

        print(f"\n[{label} -> target={target}]")
        print(f"  Binary Search: idx={b_idx}, comparisons={b_cmp:,}, time={b_us:,.2f} us")
        print(f"  Linear Search: idx={l_idx}, comparisons={l_cmp:,}, time={l_us:,.2f} us")

    # Average case over 1,000 random hits
    rng = random.Random(SEED)
    queries = [txn_ids[rng.randrange(TXN_COUNT)] for _ in range(1_000)]

    t0 = time.perf_counter()
    bin_cmps = sum(binary_search_ids(txn_ids, q)[1] for q in queries)
    bin_ms = (time.perf_counter() - t0) * 1000

    t0 = time.perf_counter()
    lin_cmps = sum(linear_search_ids(txn_ids, q)[1] for q in queries)
    lin_ms = (time.perf_counter() - t0) * 1000

    print(f"\n[Average Case: 1,000 random successful lookups across {TXN_COUNT:,} IDs]")
    print(f"  Binary Search: avg_comparisons={bin_cmps / 1000:.2f}, total_time={bin_ms:.3f} ms")
    print(f"  Linear Search: avg_comparisons={lin_cmps / 1000:,.1f}, total_time={lin_ms:.3f} ms")
    print(f"  Comparison ratio: Linear does {lin_cmps / bin_cmps:,.1f}x more comparisons")
    print(f"  Time speedup    : Binary is {lin_ms / bin_ms:,.1f}x faster")


# ---------------------------------------------------------------------------
# Task 2: Stable Sorting (Insertion Sort & Merge Sort) on Customer Statement
# ---------------------------------------------------------------------------
def insertion_sort_by_date(txns: List[Transaction]) -> List[Transaction]:
    arr = list(txns)
    for i in range(1, len(arr)):
        current = arr[i]
        j = i - 1
        # Strict '>' keeps equal timestamps in original relative order (STABLE)
        while j >= 0 and arr[j].posted_at > current.posted_at:
            arr[j + 1] = arr[j]
            j -= 1
        arr[j + 1] = current
    return arr


def merge_sort_by_date(txns: List[Transaction]) -> List[Transaction]:
    if len(txns) <= 1:
        return list(txns)
    mid = len(txns) // 2
    left = merge_sort_by_date(txns[:mid])
    right = merge_sort_by_date(txns[mid:])

    merged: List[Transaction] = []
    i = j = 0
    while i < len(left) and j < len(right):
        # '<=' takes left element on tie, guaranteeing stability
        if left[i].posted_at <= right[j].posted_at:
            merged.append(left[i])
            i += 1
        else:
            merged.append(right[j])
            j += 1
    merged.extend(left[i:])
    merged.extend(right[j:])
    return merged


def run_task_2() -> None:
    print("\n" + "=" * 72)
    print("TASK 2: Statement Sorting (Insertion Sort & Merge Sort) + Stability")
    print("=" * 72)

    statement = [
        Transaction("TXN-101", "ACC-01", 1200.00, "FreshMart", "2026-10-14 14:30:00", 1),
        Transaction("TXN-102", "ACC-01", 500.00, "ATM-Cash", "2026-10-14 10:15:00", 2),
        Transaction("TXN-103", "ACC-01", 25.00, "ATM-Fee", "2026-10-14 10:15:00", 3),
        Transaction("TXN-104", "ACC-01", 899.00, "MetroRail", "2026-10-14 08:45:00", 4),
        Transaction("TXN-105", "ACC-01", 10.00, "SMS-AlertFee", "2026-10-14 10:15:00", 5),
        Transaction("TXN-106", "ACC-01", 340.00, "CafeBean", "2026-10-14 09:00:00", 6),
    ]

    print("Original ledger order (note 3 rows share timestamp 2026-10-14 10:15:00):")
    for t in statement:
        print(f"  seq={t.seq_no} | {t.txn_id} | {t.posted_at} | {t.merchant:12s} | {t.amount:7.2f}")

    ins_sorted = insertion_sort_by_date(statement)
    mrg_sorted = merge_sort_by_date(statement)

    print("\nSorted by posting date (Insertion Sort - STABLE):")
    for t in ins_sorted:
        print(f"  seq={t.seq_no} | {t.txn_id} | {t.posted_at} | {t.merchant:12s} | {t.amount:7.2f}")

    print("\nSorted by posting date (Merge Sort - STABLE):")
    for t in mrg_sorted:
        print(f"  seq={t.seq_no} | {t.txn_id} | {t.posted_at} | {t.merchant:12s} | {t.amount:7.2f}")

    tie_order_ins = [t.txn_id for t in ins_sorted if t.posted_at == "2026-10-14 10:15:00"]
    tie_order_mrg = [t.txn_id for t in mrg_sorted if t.posted_at == "2026-10-14 10:15:00"]
    print(f"\nTie-group order preserved (expected ['TXN-102', 'TXN-103', 'TXN-105']):")
    print(f"  Insertion Sort: {tie_order_ins} | match={tie_order_ins == ['TXN-102', 'TXN-103', 'TXN-105']}")
    print(f"  Merge Sort    : {tie_order_mrg} | match={tie_order_mrg == ['TXN-102', 'TXN-103', 'TXN-105']}")

    # Quick benchmark on 5,000 synthetic statement lines
    rng = random.Random(SEED)
    base = datetime(2026, 10, 1, 0, 0, 0)
    bulk = [
        Transaction(
            f"T-{i}",
            "ACC-01",
            round(rng.uniform(10, 5000), 2),
            "Shop",
            (base + timedelta(seconds=rng.randint(0, 86400 * 14))).strftime("%Y-%m-%d %H:%M:%S"),
            i,
        )
        for i in range(5_000)
    ]
    t0 = time.perf_counter()
    r1 = insertion_sort_by_date(bulk)
    ins_ms = (time.perf_counter() - t0) * 1000

    t0 = time.perf_counter()
    r2 = merge_sort_by_date(bulk)
    mrg_ms = (time.perf_counter() - t0) * 1000

    print(f"\n[Benchmark on 5,000 statement records]")
    print(f"  Insertion Sort : {ins_ms:8.2f} ms")
    print(f"  Merge Sort     : {mrg_ms:8.2f} ms")
    print(f"  Exact match (incl. stability): {r1 == r2}")


# ---------------------------------------------------------------------------
# Task 3: Duplicate Posting Detection (same account, amount, merchant within 60s)
# ---------------------------------------------------------------------------
def detect_duplicate_postings(txns: List[Transaction], window_seconds: int = 60) -> List[Tuple[Transaction, Transaction, int]]:
    """
    Sort chronologically first (O(n log n)) or assume stream order, then track
    the most recent posting per (account, amount, merchant) in a hash map.
    Handles cross-minute boundaries accurately (e.g. 10:00:50 vs 10:01:20 = 30s).
    """
    ordered = sorted(txns, key=lambda t: t.posted_at)
    last_seen: Dict[Tuple[str, float, str], Tuple[datetime, Transaction]] = {}
    flagged: List[Tuple[Transaction, Transaction, int]] = []

    for txn in ordered:
        ts = datetime.strptime(txn.posted_at, "%Y-%m-%d %H:%M:%S")
        key = (txn.account, round(txn.amount, 2), txn.merchant.strip().upper())
        if key in last_seen:
            prev_ts, prev_txn = last_seen[key]
            delta = int((ts - prev_ts).total_seconds())
            if 0 <= delta <= window_seconds:
                flagged.append((prev_txn, txn, delta))
        last_seen[key] = (ts, txn)
    return flagged


def run_task_3() -> None:
    print("\n" + "=" * 72)
    print("TASK 3: Duplicate Posting Detection (Within Exact 60-Second Window)")
    print("=" * 72)

    sample = [
        Transaction("TXN-201", "ACC-9001", 1499.00, "Amazon", "2026-10-14 10:00:50"),
        Transaction("TXN-202", "ACC-9001", 1499.00, "Amazon", "2026-10-14 10:01:20"),  # 30s apart, crosses minute!
        Transaction("TXN-203", "ACC-9002", 450.00, "Swiggy", "2026-10-14 12:10:00"),
        Transaction("TXN-204", "ACC-9002", 450.00, "Swiggy", "2026-10-14 12:11:01"),   # 61s apart -> OK
        Transaction("TXN-205", "ACC-9003", 2200.00, "Flipkart", "2026-10-14 15:00:00"),
        Transaction("TXN-206", "ACC-9003", 2200.00, "FLIPKART", "2026-10-14 15:00:45"), # 45s apart, case diff!
        Transaction("TXN-207", "ACC-9004", 750.00, "Uber", "2026-10-14 18:05:10"),
        Transaction("TXN-208", "ACC-9004", 750.00, "Uber", "2026-10-14 18:06:10"),     # exactly 60s -> FLAGGED
    ]

    flagged = detect_duplicate_postings(sample, window_seconds=60)
    print(f"Checked {len(sample)} transactions | Flagged duplicates: {len(flagged)}")
    for orig, dup, delta in flagged:
        print(
            f"  ALERT: {dup.txn_id} mirrors {orig.txn_id} | {dup.account} | "
            f"{dup.merchant} | amount={dup.amount:.2f} | gap={delta}s "
            f"({orig.posted_at} -> {dup.posted_at})"
        )


# ---------------------------------------------------------------------------
# Task 4: From-Scratch Queue & Stack (No library collections)
# ---------------------------------------------------------------------------
class _LinkNode:
    __slots__ = ("data", "next")

    def __init__(self, data: str, next_node: Optional["_LinkNode"] = None) -> None:
        self.data = data
        self.next = next_node


class ReviewQueue:
    """FIFO Queue for manual-review backlog (linked list, O(1) ops)."""

    def __init__(self) -> None:
        self._front: Optional[_LinkNode] = None
        self._rear: Optional[_LinkNode] = None
        self._count = 0

    def enqueue(self, item: str) -> None:
        node = _LinkNode(item)
        if self._rear is None:
            self._front = self._rear = node
        else:
            self._rear.next = node
            self._rear = node
        self._count += 1

    def dequeue(self) -> str:
        if self._front is None:
            raise IndexError("Cannot dequeue from empty ReviewQueue")
        val = self._front.data
        self._front = self._front.next
        if self._front is None:
            self._rear = None
        self._count -= 1
        return val

    def is_empty(self) -> bool:
        return self._count == 0

    def __len__(self) -> int:
        return self._count


class AdjustmentStack:
    """LIFO Stack for reversing the last adjustment (linked list, O(1) ops)."""

    def __init__(self) -> None:
        self._top: Optional[_LinkNode] = None
        self._count = 0

    def push(self, item: str) -> None:
        self._top = _LinkNode(item, self._top)
        self._count += 1

    def pop(self) -> str:
        if self._top is None:
            raise IndexError("Cannot pop from empty AdjustmentStack")
        val = self._top.data
        self._top = self._top.next
        self._count -= 1
        return val

    def peek(self) -> str:
        if self._top is None:
            raise IndexError("Cannot peek empty AdjustmentStack")
        return self._top.data

    def is_empty(self) -> bool:
        return self._count == 0

    def __len__(self) -> int:
        return self._count


def run_task_4() -> None:
    print("\n" + "=" * 72)
    print("TASK 4: From-Scratch Manual-Review Queue & Adjustment-Reversal Stack")
    print("=" * 72)

    q = ReviewQueue()
    for item in ["TXN-202 (Duplicate Alert)", "TXN-206 (Case Mismatch)", "TXN-208 (60s Gap)"]:
        q.enqueue(item)
    print("Manual-Review Backlog (FIFO):")
    while not q.is_empty():
        print(f"  Reviewing -> {q.dequeue()}")

    stk = AdjustmentStack()
    for adj in [
        "Credit +50.00 fee waiver (ACC-9001)",
        "Debit -1499.00 duplicate reversal (ACC-9001)",
        "Credit +15.00 interest correction (ACC-9002)",
    ]:
        stk.push(adj)
    print("\nAdjustment Reversal Stack (LIFO):")
    print(f"  Last adjustment (peek) : {stk.peek()}")
    print(f"  Reverted #1            : {stk.pop()}")
    print(f"  Reverted #2            : {stk.pop()}")
    print(f"  Remaining on stack     : {len(stk)}")


# ---------------------------------------------------------------------------
# Task 5: Divide-and-Conquer Min & Max vs Brute-Force Scan
# ---------------------------------------------------------------------------
def min_max_divide_and_conquer(values: List[float], lo: int, hi: int) -> Tuple[float, float, int]:
    """Return (min_val, max_val, comparisons). ~3n/2 - 2 comparisons."""
    if lo == hi:
        return values[lo], values[lo], 0
    if hi == lo + 1:
        if values[lo] <= values[hi]:
            return values[lo], values[hi], 1
        return values[hi], values[lo], 1

    mid = (lo + hi) // 2
    l_min, l_max, l_cmp = min_max_divide_and_conquer(values, lo, mid)
    r_min, r_max, r_cmp = min_max_divide_and_conquer(values, mid + 1, hi)

    mn = l_min if l_min <= r_min else r_min
    mx = l_max if l_max >= r_max else r_max
    return mn, mx, l_cmp + r_cmp + 2


def min_max_brute_force(values: List[float]) -> Tuple[float, float, int]:
    """Return (min_val, max_val, comparisons). Exactly 2(n - 1) comparisons."""
    mn = mx = values[0]
    comparisons = 0
    for val in values[1:]:
        comparisons += 1
        if val < mn:
            mn = val
        comparisons += 1
        if val > mx:
            mx = val
    return mn, mx, comparisons


def run_task_5() -> None:
    print("\n" + "=" * 72)
    print("TASK 5: Divide-and-Conquer Min/Max vs Brute-Force Linear Scan")
    print("=" * 72)

    rng = random.Random(SEED)
    amounts = [round(rng.uniform(5.0, 250_000.0), 2) for _ in range(TXN_COUNT)]

    t0 = time.perf_counter()
    dc_min, dc_max, dc_cmp = min_max_divide_and_conquer(amounts, 0, len(amounts) - 1)
    dc_ms = (time.perf_counter() - t0) * 1000

    t0 = time.perf_counter()
    bf_min, bf_max, bf_cmp = min_max_brute_force(amounts)
    bf_ms = (time.perf_counter() - t0) * 1000

    print(f"Dataset size: {len(amounts):,} daily transaction amounts")
    print(f"  Divide-and-Conquer : min={dc_min:.2f}, max={dc_max:.2f}, comparisons={dc_cmp:,}, time={dc_ms:.2f} ms")
    print(f"  Brute-Force Scan   : min={bf_min:.2f}, max={bf_max:.2f}, comparisons={bf_cmp:,}, time={bf_ms:.2f} ms")
    print(f"  Theoretical D&C    : ~{int(1.5 * len(amounts) - 2):,} comparisons")
    print(f"  Theoretical BF     : {2 * (len(amounts) - 1):,} comparisons")
    print(f"  Comparisons saved  : {bf_cmp - dc_cmp:,} ({(bf_cmp - dc_cmp) / bf_cmp * 100:.1f}%)")
    print(f"  Exact min/max match: {(dc_min, dc_max) == (bf_min, bf_max)}")


def main() -> None:
    print("DAY 1 - SET 2: RETAIL BANKING TRANSACTION REVIEW")
    print(f"Python {sys.version.split()[0]} | Seed={SEED}\n")
    run_task_1()
    run_task_2()
    run_task_3()
    run_task_4()
    run_task_5()


if __name__ == "__main__":
    main()
