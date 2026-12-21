"""
Day 1 - Set 1: Retail Order Desk
Mavericks Segue 2026 | Python Track (Standard Library Only)

Tasks:
1. Load orders.csv (50,000 rows; auto-generated deterministically in a temp file
   if orders.csv is not present in this directory). Implement linear search and
   binary search by orderId, benchmark both on all 50,000 records.
2. Implement one O(n^2) sort (Insertion Sort) and one O(n log n) sort (Merge Sort)
   to rank orders by amount (descending). Print first 3 passes on a small sample
   and benchmark both against Python's built-in sorted() on 10,000 records.
3. Detect duplicate orders (same customerId and amount within the same minute)
   using a hash-based structure.
4. Build custom Stack (undo last order edit) and custom Queue (dispatch line)
   from scratch, then compare against Python built-in list and collections.deque.
5. Compute minimum notes/coins for a refund using Greedy; show a denomination set
   where Greedy fails and solve it with Dynamic Programming.
"""

from __future__ import annotations

import csv
import random
import sys
import tempfile
import time
from collections import deque
from dataclasses import dataclass
from datetime import datetime, timedelta
from pathlib import Path
from typing import Dict, List, Optional, Tuple


SEED = 42
TOTAL_ORDERS = 50_000
BENCH_SORT_SIZE = 10_000
SCRIPT_DIR = Path(__file__).resolve().parent
LOCAL_ORDERS_CSV = SCRIPT_DIR / "orders.csv"
SAMPLE_CSV = SCRIPT_DIR / "orders_sample.csv"


@dataclass(frozen=True)
class Order:
    order_id: str
    customer_id: str
    amount: float
    created_at: str  # ISO-like format: YYYY-MM-DD HH:MM:SS


# ---------------------------------------------------------------------------
# Dataset generation and loading (Task 1 prerequisite)
# ---------------------------------------------------------------------------
def generate_orders_csv(path: Path, count: int = TOTAL_ORDERS, seed: int = SEED) -> None:
    """Write a deterministic orders.csv with realistic customer/amount duplicates."""
    rng = random.Random(seed)
    base_time = datetime(2026, 10, 14, 8, 0, 0)
    rows: List[Tuple[str, str, str, str]] = []

    for i in range(1, count + 1):
        order_id = f"ORD-{i:06d}"
        customer_id = f"CUST-{rng.randint(1, 12_000):05d}"
        amount = f"{rng.choice([199, 249, 499, 750, 999, 1250, 1499, 2499, 3999, 4999]) + rng.randint(0, 99) * 0.5:.2f}"
        ts = base_time + timedelta(seconds=rng.randint(0, 86_399))
        rows.append((order_id, customer_id, amount, ts.strftime("%Y-%m-%d %H:%M:%S")))

    # Inject 5 deliberate same-customer, same-amount, same-minute duplicate submissions
    injected_cases = [
        (49_991, "CUST-00101", "1499.00", "2026-10-14 09:15:12"),
        (49_992, "CUST-00101", "1499.00", "2026-10-14 09:15:48"),
        (49_993, "CUST-00202", "2500.50", "2026-10-14 11:42:05"),
        (49_994, "CUST-00202", "2500.50", "2026-10-14 11:42:51"),
        (49_995, "CUST-00303", "799.00", "2026-10-14 16:08:10"),
        (49_996, "CUST-00303", "799.00", "2026-10-14 16:08:44"),
        (49_997, "CUST-00404", "4999.00", "2026-10-14 19:22:01"),
        (49_998, "CUST-00404", "4999.00", "2026-10-14 19:22:39"),
        (49_999, "CUST-00505", "350.00", "2026-10-14 21:05:17"),
        (50_000, "CUST-00505", "350.00", "2026-10-14 21:05:59"),
    ]
    for idx, cid, amt, ts_str in injected_cases:
        if idx <= count:
            rows[idx - 1] = (f"ORD-{idx:06d}", cid, amt, ts_str)

    with path.open("w", newline="", encoding="utf-8") as fh:
        writer = csv.writer(fh)
        writer.writerow(["orderId", "customerId", "amount", "createdAt"])
        writer.writerows(rows)


def load_orders_csv(path: Path) -> List[Order]:
    orders: List[Order] = []
    with path.open("r", newline="", encoding="utf-8") as fh:
        reader = csv.DictReader(fh)
        for row in reader:
            orders.append(
                Order(
                    order_id=row["orderId"],
                    customer_id=row["customerId"],
                    amount=float(row["amount"]),
                    created_at=row["createdAt"],
                )
            )
    return orders


# ---------------------------------------------------------------------------
# Task 1: Linear Search vs Binary Search
# ---------------------------------------------------------------------------
def linear_search_order(orders: List[Order], target_id: str) -> Tuple[Optional[Order], int]:
    comparisons = 0
    for order in orders:
        comparisons += 1
        if order.order_id == target_id:
            return order, comparisons
    return None, comparisons


def binary_search_order(orders: List[Order], target_id: str) -> Tuple[Optional[Order], int]:
    low, high = 0, len(orders) - 1
    comparisons = 0
    while low <= high:
        mid = (low + high) // 2
        comparisons += 1
        mid_id = orders[mid].order_id
        if mid_id == target_id:
            return orders[mid], comparisons
        if mid_id < target_id:
            low = mid + 1
        else:
            high = mid - 1
    return None, comparisons


def run_task_1(orders: List[Order]) -> None:
    print("=" * 72)
    print("TASK 1: Linear Search vs Binary Search on 50,000 Orders")
    print("=" * 72)
    print(f"Loaded {len(orders):,} orders (sample first: {orders[0].order_id}, last: {orders[-1].order_id})")

    # Orders are already sorted by orderId (ORD-000001 .. ORD-050000)
    targets = {
        "Best-case (index 0 for linear / mid for binary)": ("ORD-000001", "ORD-025000"),
        "Typical hit (ORD-037421)": ("ORD-037421", "ORD-037421"),
        "Worst-case (last / missing ORD-999999)": ("ORD-999999", "ORD-999999"),
    }
    for label, (lin_t, bin_t) in targets.items():
        t0 = time.perf_counter()
        lin_res, lin_cmp = linear_search_order(orders, lin_t)
        lin_us = (time.perf_counter() - t0) * 1e6

        t0 = time.perf_counter()
        bin_res, bin_cmp = binary_search_order(orders, bin_t)
        bin_us = (time.perf_counter() - t0) * 1e6

        print(f"\n[{label}]")
        print(f"  Linear ({lin_t}): found={lin_res is not None}, comparisons={lin_cmp:,}, time={lin_us:,.2f} us")
        print(f"  Binary ({bin_t}): found={bin_res is not None}, comparisons={bin_cmp:,}, time={bin_us:,.2f} us")

    # Repeated random lookup benchmark (500 lookups)
    rng = random.Random(SEED)
    query_ids = [f"ORD-{rng.randint(1, len(orders)):06d}" for _ in range(500)]

    t0 = time.perf_counter()
    lin_total_cmp = sum(linear_search_order(orders, q)[1] for q in query_ids)
    lin_total_ms = (time.perf_counter() - t0) * 1e3

    t0 = time.perf_counter()
    bin_total_cmp = sum(binary_search_order(orders, q)[1] for q in query_ids)
    bin_total_ms = (time.perf_counter() - t0) * 1e3

    speedup = lin_total_ms / bin_total_ms if bin_total_ms > 0 else float("inf")
    print(f"\n[Benchmark: 500 random lookups over {len(orders):,} records]")
    print(f"  Linear Search : total={lin_total_ms:.3f} ms, avg_comparisons={lin_total_cmp / 500:,.1f}")
    print(f"  Binary Search : total={bin_total_ms:.3f} ms, avg_comparisons={bin_total_cmp / 500:,.1f}")
    print(f"  Speedup       : Binary Search is {speedup:,.1f}x faster")


# ---------------------------------------------------------------------------
# Task 2: O(n^2) Insertion Sort vs O(n log n) Merge Sort vs Built-in sorted()
# ---------------------------------------------------------------------------
def insertion_sort_desc(orders: List[Order], trace_passes: int = 0) -> List[Order]:
    arr = list(orders)
    n = len(arr)
    for i in range(1, n):
        key_item = arr[i]
        j = i - 1
        while j >= 0 and arr[j].amount < key_item.amount:
            arr[j + 1] = arr[j]
            j -= 1
        arr[j + 1] = key_item
        if trace_passes and i <= trace_passes:
            snapshot = [f"{o.order_id}:{o.amount:.0f}" for o in arr]
            print(f"  Insertion Pass {i}: {snapshot}")
    return arr


def merge_sort_desc(orders: List[Order], trace_events: Optional[List[str]] = None, depth: int = 0) -> List[Order]:
    if len(orders) <= 1:
        return list(orders)
    mid = len(orders) // 2
    left = merge_sort_desc(orders[:mid], trace_events, depth + 1)
    right = merge_sort_desc(orders[mid:], trace_events, depth + 1)

    merged: List[Order] = []
    i = j = 0
    while i < len(left) and j < len(right):
        if left[i].amount >= right[j].amount:  # >= preserves stability
            merged.append(left[i])
            i += 1
        else:
            merged.append(right[j])
            j += 1
    merged.extend(left[i:])
    merged.extend(right[j:])

    if trace_events is not None:
        left_vals = [f"{o.amount:.0f}" for o in left]
        right_vals = [f"{o.amount:.0f}" for o in right]
        merged_vals = [f"{o.amount:.0f}" for o in merged]
        trace_events.append(f"depth={depth}: merge {left_vals} + {right_vals} -> {merged_vals}")
    return merged


def run_task_2(orders: List[Order]) -> None:
    print("\n" + "=" * 72)
    print("TASK 2: Insertion Sort O(n^2) vs Merge Sort O(n log n) vs Built-in Sort")
    print("=" * 72)

    # First 3 passes trace on an 8-order sample
    sample = [
        Order("O1", "C1", 450.0, "2026-10-14 09:00:00"),
        Order("O2", "C2", 1200.0, "2026-10-14 09:01:00"),
        Order("O3", "C3", 300.0, "2026-10-14 09:02:00"),
        Order("O4", "C4", 950.0, "2026-10-14 09:03:00"),
        Order("O5", "C5", 1500.0, "2026-10-14 09:04:00"),
        Order("O6", "C6", 700.0, "2026-10-14 09:05:00"),
        Order("O7", "C7", 1200.0, "2026-10-14 09:06:00"),
        Order("O8", "C8", 200.0, "2026-10-14 09:07:00"),
    ]
    print("Sample input (order_id:amount):", [f"{o.order_id}:{o.amount:.0f}" for o in sample])
    print("\n[Insertion Sort - first 3 passes (descending by amount)]")
    ins_sample = insertion_sort_desc(sample, trace_passes=3)
    print("  Final sorted   :", [f"{o.order_id}:{o.amount:.0f}" for o in ins_sample])

    print("\n[Merge Sort - first 3 merge steps (bottom-up order, descending by amount)]")
    events: List[str] = []
    mrg_sample = merge_sort_desc(sample, trace_events=events)
    for idx, ev in enumerate(events[:3], start=1):
        print(f"  Merge Step {idx}: {ev}")
    print("  Final sorted :", [f"{o.order_id}:{o.amount:.0f}" for o in mrg_sample])

    # Benchmark on 10,000 orders
    subset = orders[:BENCH_SORT_SIZE]

    t0 = time.perf_counter()
    res_ins = insertion_sort_desc(subset)
    ins_s = time.perf_counter() - t0

    t0 = time.perf_counter()
    res_mrg = merge_sort_desc(subset)
    mrg_s = time.perf_counter() - t0

    t0 = time.perf_counter()
    res_tim = sorted(subset, key=lambda o: o.amount, reverse=True)
    tim_s = time.perf_counter() - t0

    amounts_match = (
        [o.amount for o in res_ins] == [o.amount for o in res_mrg] == [o.amount for o in res_tim]
    )
    print(f"\n[Benchmark on {BENCH_SORT_SIZE:,} orders (descending by amount)]")
    print(f"  Insertion Sort (O(n^2))     : {ins_s * 1000:9.2f} ms")
    print(f"  Merge Sort (O(n log n))     : {mrg_s * 1000:9.2f} ms")
    print(f"  Built-in sorted() (Timsort) : {tim_s * 1000:9.2f} ms")
    print(f"  All outputs identical       : {amounts_match}")
    print(f"  Top 3 highest orders        : {[(o.order_id, o.amount) for o in res_tim[:3]]}")


# ---------------------------------------------------------------------------
# Task 3: Duplicate Order Detection (same customerId, amount, same minute)
# ---------------------------------------------------------------------------
def detect_duplicate_orders(orders: List[Order]) -> List[Tuple[Order, Order]]:
    seen: Dict[Tuple[str, float, str], Order] = {}
    duplicates: List[Tuple[Order, Order]] = []

    for order in orders:
        minute_bucket = order.created_at[:16]  # YYYY-MM-DD HH:MM
        key = (order.customer_id, order.amount, minute_bucket)
        if key in seen:
            duplicates.append((seen[key], order))
        else:
            seen[key] = order
    return duplicates


def run_task_3(orders: List[Order]) -> None:
    print("\n" + "=" * 72)
    print("TASK 3: Duplicate Order Detection (Hash-Based, Same Minute)")
    print("=" * 72)
    t0 = time.perf_counter()
    dups = detect_duplicate_orders(orders)
    elapsed_ms = (time.perf_counter() - t0) * 1000

    print(f"Scanned {len(orders):,} orders in {elapsed_ms:.2f} ms")
    print(f"Duplicate pairs detected: {len(dups)}")
    for orig, dup in dups[:10]:
        print(
            f"  FLAGGED: {dup.order_id} duplicates {orig.order_id} | "
            f"{dup.customer_id} | amount={dup.amount:.2f} | "
            f"{orig.created_at} vs {dup.created_at}"
        )


# ---------------------------------------------------------------------------
# Task 4: Custom Stack & Queue vs Built-in list & collections.deque
# ---------------------------------------------------------------------------
class _Node:
    __slots__ = ("value", "next")

    def __init__(self, value: str, next_node: Optional["_Node"] = None) -> None:
        self.value = value
        self.next = next_node


class CustomStack:
    """Linked-list LIFO stack for 'undo last order edit'."""

    def __init__(self) -> None:
        self._top: Optional[_Node] = None
        self._size = 0

    def push(self, item: str) -> None:
        self._top = _Node(item, self._top)
        self._size += 1

    def pop(self) -> str:
        if self._top is None:
            raise IndexError("pop from empty stack")
        value = self._top.value
        self._top = self._top.next
        self._size -= 1
        return value

    def peek(self) -> str:
        if self._top is None:
            raise IndexError("peek from empty stack")
        return self._top.value

    def __len__(self) -> int:
        return self._size


class CustomQueue:
    """Linked-list FIFO queue for order dispatch line."""

    def __init__(self) -> None:
        self._head: Optional[_Node] = None
        self._tail: Optional[_Node] = None
        self._size = 0

    def enqueue(self, item: str) -> None:
        node = _Node(item)
        if self._tail is None:
            self._head = self._tail = node
        else:
            self._tail.next = node
            self._tail = node
        self._size += 1

    def dequeue(self) -> str:
        if self._head is None:
            raise IndexError("dequeue from empty queue")
        value = self._head.value
        self._head = self._head.next
        if self._head is None:
            self._tail = None
        self._size -= 1
        return value

    def __len__(self) -> int:
        return self._size


def run_task_4() -> None:
    print("\n" + "=" * 72)
    print("TASK 4: Custom Stack & Queue vs Built-in list & collections.deque")
    print("=" * 72)

    # Functional demo - Stack (Undo order edits)
    edit_stack = CustomStack()
    for action in [
        "Change address to Bengaluru",
        "Apply coupon SAVE10",
        "Update qty from 1 to 3",
    ]:
        edit_stack.push(action)
    print("Custom Stack (Undo Order Edit):")
    print(f"  Peek top edit : {edit_stack.peek()}")
    print(f"  Undo 1        : {edit_stack.pop()}")
    print(f"  Undo 2        : {edit_stack.pop()}")
    print(f"  Remaining     : {len(edit_stack)}")

    # Functional demo - Queue (Dispatch line)
    dispatch_q = CustomQueue()
    for oid in ["ORD-000101", "ORD-000102", "ORD-000103"]:
        dispatch_q.enqueue(oid)
    print("\nCustom Queue (Dispatch Line):")
    print(f"  Dispatch 1    : {dispatch_q.dequeue()}")
    print(f"  Dispatch 2    : {dispatch_q.dequeue()}")
    print(f"  Waiting       : {len(dispatch_q)}")

    # Performance comparison (50,000 push/pop and enqueue/dequeue ops)
    ops = 50_000

    t0 = time.perf_counter()
    cs = CustomStack()
    for i in range(ops):
        cs.push(f"edit-{i}")
    for _ in range(ops):
        cs.pop()
    cs_ms = (time.perf_counter() - t0) * 1000

    t0 = time.perf_counter()
    bs: List[str] = []
    for i in range(ops):
        bs.append(f"edit-{i}")
    for _ in range(ops):
        bs.pop()
    bs_ms = (time.perf_counter() - t0) * 1000

    t0 = time.perf_counter()
    cq = CustomQueue()
    for i in range(ops):
        cq.enqueue(f"ORD-{i}")
    for _ in range(ops):
        cq.dequeue()
    cq_ms = (time.perf_counter() - t0) * 1000

    t0 = time.perf_counter()
    bq: deque[str] = deque()
    for i in range(ops):
        bq.append(f"ORD-{i}")
    for _ in range(ops):
        bq.popleft()
    bq_ms = (time.perf_counter() - t0) * 1000

    print(f"\n[Benchmark: {ops:,} push/pop or enqueue/dequeue operations]")
    print(f"  CustomStack (linked list)   : {cs_ms:7.2f} ms")
    print(f"  Built-in list (stack)       : {bs_ms:7.2f} ms")
    print(f"  CustomQueue (linked list)   : {cq_ms:7.2f} ms")
    print(f"  Built-in collections.deque  : {bq_ms:7.2f} ms")


# ---------------------------------------------------------------------------
# Task 5: Minimum Coins/Notes for Refund (Greedy vs Dynamic Programming)
# ---------------------------------------------------------------------------
def coin_change_greedy(amount: int, denominations: List[int]) -> Tuple[int, List[int]]:
    remaining = amount
    chosen: List[int] = []
    for coin in sorted(denominations, reverse=True):
        while remaining >= coin:
            remaining -= coin
            chosen.append(coin)
    if remaining != 0:
        return -1, []
    return len(chosen), chosen


def coin_change_dp(amount: int, denominations: List[int]) -> Tuple[int, List[int]]:
    inf = amount + 1
    dp = [inf] * (amount + 1)
    prev_coin = [-1] * (amount + 1)
    dp[0] = 0

    for a in range(1, amount + 1):
        for coin in denominations:
            if coin <= a and dp[a - coin] + 1 < dp[a]:
                dp[a] = dp[a - coin] + 1
                prev_coin[a] = coin

    if dp[amount] == inf:
        return -1, []

    chosen: List[int] = []
    cur = amount
    while cur > 0:
        c = prev_coin[cur]
        chosen.append(c)
        cur -= c
    return dp[amount], chosen


def run_task_5() -> None:
    print("\n" + "=" * 72)
    print("TASK 5: Minimum Refund Notes/Coins (Greedy vs Dynamic Programming)")
    print("=" * 72)

    inr_denoms = [2000, 500, 200, 100, 50, 20, 10, 5, 2, 1]
    refund = 2893
    g_cnt, g_coins = coin_change_greedy(refund, inr_denoms)
    d_cnt, d_coins = coin_change_dp(refund, inr_denoms)
    print(f"Canonical INR set {inr_denoms}, refund = {refund}:")
    print(f"  Greedy : {g_cnt} notes/coins -> {g_coins}")
    print(f"  DP     : {d_cnt} notes/coins -> {d_coins}")

    # Non-canonical denomination set where Greedy FAILS
    bad_denoms = [1, 3, 4]
    amount = 6
    g_cnt, g_coins = coin_change_greedy(amount, bad_denoms)
    d_cnt, d_coins = coin_change_dp(amount, bad_denoms)
    print(f"\nCounterexample set {bad_denoms}, refund = {amount}:")
    print(f"  Greedy : {g_cnt} coins -> {g_coins}  (SUBOPTIMAL)")
    print(f"  DP     : {d_cnt} coins -> {d_coins}  (OPTIMAL)")

    bad_denoms_2 = [1, 5, 6, 9]
    amount_2 = 11
    g_cnt2, g_coins2 = coin_change_greedy(amount_2, bad_denoms_2)
    d_cnt2, d_coins2 = coin_change_dp(amount_2, bad_denoms_2)
    print(f"\nCounterexample set {bad_denoms_2}, refund = {amount_2}:")
    print(f"  Greedy : {g_cnt2} coins -> {g_coins2}  (SUBOPTIMAL)")
    print(f"  DP     : {d_cnt2} coins -> {d_coins2}  (OPTIMAL)")


def main() -> None:
    print("DAY 1 - SET 1: RETAIL ORDER DESK")
    print(f"Python {sys.version.split()[0]} | Seed={SEED}\n")

    write_local = "--write-csv" in sys.argv
    temp_path: Optional[Path] = None
    try:
        if LOCAL_ORDERS_CSV.exists():
            csv_path = LOCAL_ORDERS_CSV
            source_note = f"Loaded existing {LOCAL_ORDERS_CSV.name}"
        elif write_local:
            generate_orders_csv(LOCAL_ORDERS_CSV, TOTAL_ORDERS, SEED)
            csv_path = LOCAL_ORDERS_CSV
            source_note = f"Generated {LOCAL_ORDERS_CSV.name} ({TOTAL_ORDERS:,} rows)"
        else:
            temp_path = Path(tempfile.gettempdir()) / "day1_set1_orders_50k.csv"
            generate_orders_csv(temp_path, TOTAL_ORDERS, SEED)
            csv_path = temp_path
            source_note = (
                f"Auto-generated deterministic 50,000-row orders.csv in temp storage "
                f"(use --write-csv to persist locally)"
            )

        print(f"Data source: {source_note}\n")
        orders = load_orders_csv(csv_path)

        run_task_1(orders)
        run_task_2(orders)
        run_task_3(orders)
        run_task_4()
        run_task_5()
    finally:
        if temp_path is not None and temp_path.exists():
            temp_path.unlink(missing_ok=True)


if __name__ == "__main__":
    main()
