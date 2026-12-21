import random
import time
from datetime import datetime, timedelta

SEED = 42
TXN_COUNT = 100000

def binary_search(ids, target):
    lo, hi, steps = 0, len(ids) - 1, 0
    while lo <= hi:
        mid = (lo + hi) // 2
        steps += 1
        if ids[mid] == target:
            return mid, steps
        if ids[mid] < target:
            lo = mid + 1
        else:
            hi = mid - 1
    return -1, steps

def linear_search(ids, target):
    for i, val in enumerate(ids):
        if val == target:
            return i, i + 1
    return -1, len(ids)

def task1_search():
    print("\n--- Task 1: Binary vs Linear Search (100,000 Sorted IDs) ---")
    ids = [f"TXN-{i:07d}" for i in range(1, TXN_COUNT + 1)]
    cases = [("Best (binary mid)", ids[(TXN_COUNT - 1) // 2]), ("First (index 0)", ids[0]), ("Worst (missing)", "TXN-9999999")]
    for label, target in cases:
        t0 = time.perf_counter(); bi, bc = binary_search(ids, target); bus = (time.perf_counter() - t0) * 1e6
        t0 = time.perf_counter(); li, lc = linear_search(ids, target); lus = (time.perf_counter() - t0) * 1e6
        print(f"{label} ({target}): Binary idx={bi} cmp={bc:,} {bus:,.1f} us | Linear idx={li} cmp={lc:,} {lus:,.1f} us")
    rng = random.Random(SEED)
    queries = [ids[rng.randrange(TXN_COUNT)] for _ in range(1000)]
    t0 = time.perf_counter(); b_cmp = sum(binary_search(ids, q)[1] for q in queries); b_ms = (time.perf_counter() - t0) * 1000
    t0 = time.perf_counter(); l_cmp = sum(linear_search(ids, q)[1] for q in queries); l_ms = (time.perf_counter() - t0) * 1000
    print(f"Average (1,000 lookups): Binary avg={b_cmp / 1000:.2f} cmp ({b_ms:.3f} ms) | Linear avg={l_cmp / 1000:,.1f} cmp ({l_ms:.3f} ms)")
    print(f"Ratio: Linear does {l_cmp / b_cmp:,.1f}x more cmp | Binary is {l_ms / b_ms:,.1f}x faster")

def insertion_sort(txns):
    arr = txns[:]
    for i in range(1, len(arr)):
        cur, j = arr[i], i - 1
        # Strict > keeps equal timestamps in original order
        while j >= 0 and arr[j]["posted_at"] > cur["posted_at"]:
            arr[j + 1] = arr[j]
            j -= 1
        arr[j + 1] = cur
    return arr

def merge_sort(txns):
    if len(txns) <= 1:
        return txns[:]
    mid = len(txns) // 2
    left, right = merge_sort(txns[:mid]), merge_sort(txns[mid:])
    merged, i, j = [], 0, 0
    while i < len(left) and j < len(right):
        # <= picks left item first on ties so sort stays stable
        if left[i]["posted_at"] <= right[j]["posted_at"]:
            merged.append(left[i]); i += 1
        else:
            merged.append(right[j]); j += 1
    merged.extend(left[i:]); merged.extend(right[j:])
    return merged

def task2_sort_stability():
    print("\n--- Task 2: Insertion Sort vs Merge Sort (Stability Check) ---")
    statement = [
        {"id": "TXN-101", "amt": 1200.0, "merchant": "FreshMart", "posted_at": "2026-10-14 14:30:00", "seq": 1},
        {"id": "TXN-102", "amt": 500.0, "merchant": "ATM-Cash", "posted_at": "2026-10-14 10:15:00", "seq": 2},
        {"id": "TXN-103", "amt": 25.0, "merchant": "ATM-Fee", "posted_at": "2026-10-14 10:15:00", "seq": 3},
        {"id": "TXN-104", "amt": 899.0, "merchant": "MetroRail", "posted_at": "2026-10-14 08:45:00", "seq": 4},
        {"id": "TXN-105", "amt": 10.0, "merchant": "SMS-AlertFee", "posted_at": "2026-10-14 10:15:00", "seq": 5},
        {"id": "TXN-106", "amt": 340.0, "merchant": "CafeBean", "posted_at": "2026-10-14 09:00:00", "seq": 6},
    ]
    print("Original (3 rows at 10:15:00):", [(t["id"], t["posted_at"], t["merchant"]) for t in statement])
    ins_out, mrg_out = insertion_sort(statement), merge_sort(statement)
    print("Insertion Sort:", [(t["id"], t["posted_at"], t["merchant"]) for t in ins_out])
    print("Merge Sort    :", [(t["id"], t["posted_at"], t["merchant"]) for t in mrg_out])
    expected = ["TXN-102", "TXN-103", "TXN-105"]
    ins_ties = [t["id"] for t in ins_out if t["posted_at"] == "2026-10-14 10:15:00"]
    mrg_ties = [t["id"] for t in mrg_out if t["posted_at"] == "2026-10-14 10:15:00"]
    print(f"Tie order ok -> Insertion: {ins_ties} ({ins_ties == expected}) | Merge: {mrg_ties} ({mrg_ties == expected})")

    rng = random.Random(SEED)
    base = datetime(2026, 10, 1, 0, 0, 0)
    bulk = [{"id": f"T-{i}", "posted_at": (base + timedelta(seconds=rng.randint(0, 86400 * 14))).strftime("%Y-%m-%d %H:%M:%S")} for i in range(5000)]
    t0 = time.perf_counter(); r1 = insertion_sort(bulk); ins_ms = (time.perf_counter() - t0) * 1000
    t0 = time.perf_counter(); r2 = merge_sort(bulk); mrg_ms = (time.perf_counter() - t0) * 1000
    print(f"Benchmark (5,000 rows): Insertion={ins_ms:.2f} ms | Merge={mrg_ms:.2f} ms | Speedup={ins_ms / mrg_ms:.1f}x | Match={r1 == r2}")

def find_duplicate_postings(txns, window=60):
    ordered = sorted(txns, key=lambda t: t["posted_at"])
    last_seen, alerts = {}, []
    for t in ordered:
        ts = datetime.strptime(t["posted_at"], "%Y-%m-%d %H:%M:%S")
        key = (t["account"], round(t["amt"], 2), t["merchant"].strip().upper())
        if key in last_seen:
            prev_ts, prev_t = last_seen[key]
            gap = int((ts - prev_ts).total_seconds())
            if 0 <= gap <= window:
                alerts.append((prev_t, t, gap))
        last_seen[key] = (ts, t)
    return alerts

def task3_duplicates():
    print("\n--- Task 3: Duplicate Postings (Within 60 Seconds) ---")
    sample = [
        {"id": "TXN-201", "account": "ACC-9001", "amt": 1499.0, "merchant": "Amazon", "posted_at": "2026-10-14 10:00:50"},
        {"id": "TXN-202", "account": "ACC-9001", "amt": 1499.0, "merchant": "Amazon", "posted_at": "2026-10-14 10:01:20"},
        {"id": "TXN-203", "account": "ACC-9002", "amt": 450.0, "merchant": "Swiggy", "posted_at": "2026-10-14 12:10:00"},
        {"id": "TXN-204", "account": "ACC-9002", "amt": 450.0, "merchant": "Swiggy", "posted_at": "2026-10-14 12:11:01"},
        {"id": "TXN-205", "account": "ACC-9003", "amt": 2200.0, "merchant": "Flipkart", "posted_at": "2026-10-14 15:00:00"},
        {"id": "TXN-206", "account": "ACC-9003", "amt": 2200.0, "merchant": "FLIPKART", "posted_at": "2026-10-14 15:00:45"},
        {"id": "TXN-207", "account": "ACC-9004", "amt": 750.0, "merchant": "Uber", "posted_at": "2026-10-14 18:05:10"},
        {"id": "TXN-208", "account": "ACC-9004", "amt": 750.0, "merchant": "Uber", "posted_at": "2026-10-14 18:06:10"},
    ]
    alerts = find_duplicate_postings(sample)
    print(f"Checked {len(sample)} txns | Flagged: {len(alerts)}")
    for orig, dup, gap in alerts:
        print(f"  {dup['id']} mirrors {orig['id']} | {dup['account']} | {dup['merchant']} | {dup['amt']:.2f} | gap={gap}s ({orig['posted_at']} -> {dup['posted_at']})")

class Node:
    def __init__(self, data, next_node=None):
        self.data, self.next = data, next_node

class Queue:
    def __init__(self):
        self.front = self.rear = None
        self.count = 0
    def enqueue(self, item):
        node = Node(item)
        if self.rear is None:
            self.front = self.rear = node
        else:
            self.rear.next = node; self.rear = node
        self.count += 1
    def dequeue(self):
        if self.front is None:
            raise IndexError("queue is empty")
        val, self.front = self.front.data, self.front.next
        if self.front is None:
            self.rear = None
        self.count -= 1
        return val
    def is_empty(self):
        return self.count == 0

class Stack:
    def __init__(self):
        self.top, self.count = None, 0
    def push(self, item):
        self.top = Node(item, self.top); self.count += 1
    def pop(self):
        if self.top is None:
            raise IndexError("stack is empty")
        val, self.top = self.top.data, self.top.next
        self.count -= 1
        return val
    def peek(self):
        if self.top is None:
            raise IndexError("stack is empty")
        return self.top.data

def task4_queue_stack():
    print("\n--- Task 4: Manual-Review Queue & Adjustment Stack ---")
    backlog = Queue()
    for item in ["TXN-202 (Duplicate Alert)", "TXN-206 (Case Mismatch)", "TXN-208 (60s Gap)"]:
        backlog.enqueue(item)
    print("Review Backlog (FIFO):")
    while not backlog.is_empty():
        print(f"  Reviewing -> {backlog.dequeue()}")
    adj_stack = Stack()
    for adj in ["Credit +50.00 fee waiver (ACC-9001)", "Debit -1499.00 duplicate reversal (ACC-9001)", "Credit +15.00 interest correction (ACC-9002)"]:
        adj_stack.push(adj)
    print(f"Adjustment Stack (LIFO) -> peek='{adj_stack.peek()}' | revert1='{adj_stack.pop()}' | revert2='{adj_stack.pop()}' | left={adj_stack.count}")

def min_max_dc(values, lo, hi):
    if lo == hi:
        return values[lo], values[lo], 0
    if hi == lo + 1:
        return (values[lo], values[hi], 1) if values[lo] <= values[hi] else (values[hi], values[lo], 1)
    mid = (lo + hi) // 2
    lmin, lmax, lcmp = min_max_dc(values, lo, mid)
    rmin, rmax, rcmp = min_max_dc(values, mid + 1, hi)
    return (lmin if lmin <= rmin else rmin), (lmax if lmax >= rmax else rmax), lcmp + rcmp + 2

def min_max_brute(values):
    mn = mx = values[0]
    steps = 0
    for val in values[1:]:
        steps += 2
        if val < mn:
            mn = val
        if val > mx:
            mx = val
    return mn, mx, steps

def task5_minmax():
    print("\n--- Task 5: Min/Max (Divide-and-Conquer vs Brute Force) ---")
    rng = random.Random(SEED)
    amounts = [round(rng.uniform(5.0, 250000.0), 2) for _ in range(TXN_COUNT)]
    t0 = time.perf_counter(); dc_min, dc_max, dc_cmp = min_max_dc(amounts, 0, len(amounts) - 1); dc_ms = (time.perf_counter() - t0) * 1000
    t0 = time.perf_counter(); bf_min, bf_max, bf_cmp = min_max_brute(amounts); bf_ms = (time.perf_counter() - t0) * 1000
    saved = bf_cmp - dc_cmp
    print(f"Dataset: {len(amounts):,} amounts | Match={(dc_min, dc_max) == (bf_min, bf_max)}")
    print(f"  Divide-and-Conquer: min={dc_min:.2f}, max={dc_max:.2f}, cmp={dc_cmp:,}, time={dc_ms:.2f} ms")
    print(f"  Brute Force       : min={bf_min:.2f}, max={bf_max:.2f}, cmp={bf_cmp:,}, time={bf_ms:.2f} ms")
    print(f"  Comparisons saved : {saved:,} ({saved / bf_cmp * 100:.1f}%)")

print("Day 1 - Set 2: Retail Banking Transaction Review")
task1_search()
task2_sort_stability()
task3_duplicates()
task4_queue_stack()
task5_minmax()
