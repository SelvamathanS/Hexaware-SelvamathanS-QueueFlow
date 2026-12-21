import csv
import os
import random
import time
from collections import deque
from datetime import datetime, timedelta

SEED = 42
TOTAL_ORDERS = 50000
SORT_SIZE = 10000

def generate_orders_csv(path, count=TOTAL_ORDERS):
    rng = random.Random(SEED)
    base = datetime(2026, 10, 14, 8, 0, 0)
    prices = [199, 249, 499, 750, 999, 1250, 1499, 2499, 3999, 4999]
    rows = []
    for i in range(1, count + 1):
        amt = f"{rng.choice(prices) + rng.randint(0, 99) * 0.5:.2f}"
        ts = (base + timedelta(seconds=rng.randint(0, 86399))).strftime("%Y-%m-%d %H:%M:%S")
        rows.append((f"ORD-{i:06d}", f"CUST-{rng.randint(1, 12000):05d}", amt, ts))
    # Inject 5 duplicate pairs (same customer, amount, and minute)
    dups = [
        (49991, "CUST-00101", "1499.00", "2026-10-14 09:15:12"), (49992, "CUST-00101", "1499.00", "2026-10-14 09:15:48"),
        (49993, "CUST-00202", "2500.50", "2026-10-14 11:42:05"), (49994, "CUST-00202", "2500.50", "2026-10-14 11:42:51"),
        (49995, "CUST-00303", "799.00", "2026-10-14 16:08:10"), (49996, "CUST-00303", "799.00", "2026-10-14 16:08:44"),
        (49997, "CUST-00404", "4999.00", "2026-10-14 19:22:01"), (49998, "CUST-00404", "4999.00", "2026-10-14 19:22:39"),
        (49999, "CUST-00505", "350.00", "2026-10-14 21:05:17"), (50000, "CUST-00505", "350.00", "2026-10-14 21:05:59"),
    ]
    for idx, cid, amt, ts in dups:
        if idx <= count:
            rows[idx - 1] = (f"ORD-{idx:06d}", cid, amt, ts)
    with open(path, "w", newline="", encoding="utf-8") as f:
        writer = csv.writer(f)
        writer.writerow(["orderId", "customerId", "amount", "createdAt"])
        writer.writerows(rows)

def load_orders(path):
    with open(path, "r", newline="", encoding="utf-8") as f:
        return [{"order_id": r["orderId"], "customer_id": r["customerId"], "amount": float(r["amount"]), "created_at": r["createdAt"]} for r in csv.DictReader(f)]

def linear_search(orders, target):
    for steps, o in enumerate(orders, 1):
        if o["order_id"] == target:
            return o, steps
    return None, len(orders)

def binary_search(orders, target):
    lo, hi, steps = 0, len(orders) - 1, 0
    while lo <= hi:
        mid = (lo + hi) // 2
        steps += 1
        mid_id = orders[mid]["order_id"]
        if mid_id == target:
            return orders[mid], steps
        if mid_id < target:
            lo = mid + 1
        else:
            hi = mid - 1
    return None, steps

def task1_search(orders):
    print("\n--- Task 1: Linear vs Binary Search (50,000 Orders) ---")
    print(f"Loaded {len(orders):,} orders ({orders[0]['order_id']} to {orders[-1]['order_id']})")
    for label, lt, bt in [("Best case", "ORD-000001", "ORD-025000"), ("Typical hit", "ORD-037421", "ORD-037421"), ("Not found", "ORD-999999", "ORD-999999")]:
        t0 = time.perf_counter(); lr, lc = linear_search(orders, lt); lus = (time.perf_counter() - t0) * 1e6
        t0 = time.perf_counter(); br, bc = binary_search(orders, bt); bus = (time.perf_counter() - t0) * 1e6
        print(f"{label}: Linear({lt}) found={lr is not None} cmp={lc:,} {lus:,.1f} us | Binary({bt}) found={br is not None} cmp={bc:,} {bus:,.1f} us")
    rng = random.Random(SEED)
    queries = [f"ORD-{rng.randint(1, len(orders)):06d}" for _ in range(500)]
    t0 = time.perf_counter(); l_cmp = sum(linear_search(orders, q)[1] for q in queries); l_ms = (time.perf_counter() - t0) * 1000
    t0 = time.perf_counter(); b_cmp = sum(binary_search(orders, q)[1] for q in queries); b_ms = (time.perf_counter() - t0) * 1000
    print(f"500 random lookups -> Linear: {l_ms:.3f} ms (avg {l_cmp / 500:,.1f} cmp) | Binary: {b_ms:.3f} ms (avg {b_cmp / 500:,.1f} cmp) | Speedup: {l_ms / b_ms:,.1f}x")

def insertion_sort_desc(orders, passes=0):
    arr = orders[:]
    for i in range(1, len(arr)):
        cur, j = arr[i], i - 1
        while j >= 0 and arr[j]["amount"] < cur["amount"]:
            arr[j + 1] = arr[j]
            j -= 1
        arr[j + 1] = cur
        if passes and i <= passes:
            snap = [f"{o['order_id']}:{o['amount']:.0f}" for o in arr]
            print(f"  Pass {i}: {snap}")
    return arr

def merge_sort_desc(orders, trace=None, depth=0):
    if len(orders) <= 1:
        return orders[:]
    mid = len(orders) // 2
    left = merge_sort_desc(orders[:mid], trace, depth + 1)
    right = merge_sort_desc(orders[mid:], trace, depth + 1)
    merged, i, j = [], 0, 0
    while i < len(left) and j < len(right):
        if left[i]["amount"] >= right[j]["amount"]:
            merged.append(left[i]); i += 1
        else:
            merged.append(right[j]); j += 1
    merged.extend(left[i:]); merged.extend(right[j:])
    if trace is not None:
        trace.append(f"depth={depth}: {[int(o['amount']) for o in left]} + {[int(o['amount']) for o in right]} -> {[int(o['amount']) for o in merged]}")
    return merged

def task2_sorting(orders):
    print("\n--- Task 2: Insertion Sort vs Merge Sort vs sorted() (Desc by Amount) ---")
    sample = [{"order_id": f"O{i}", "amount": float(a)} for i, a in enumerate([450, 1200, 300, 950, 1500, 700, 1200, 200], 1)]
    print("Sample:", [f"{o['order_id']}:{o['amount']:.0f}" for o in sample])
    print("Insertion Sort (first 3 passes):")
    ins_demo = insertion_sort_desc(sample, passes=3)
    print("  Final:", [f"{o['order_id']}:{o['amount']:.0f}" for o in ins_demo])
    steps = []
    mrg_demo = merge_sort_desc(sample, trace=steps)
    print("Merge Sort (first 3 merges):")
    for idx, line in enumerate(steps[:3], 1):
        print(f"  Step {idx}: {line}")
    print("  Final:", [f"{o['order_id']}:{o['amount']:.0f}" for o in mrg_demo])

    subset = orders[:SORT_SIZE]
    t0 = time.perf_counter(); r_ins = insertion_sort_desc(subset); ins_ms = (time.perf_counter() - t0) * 1000
    t0 = time.perf_counter(); r_mrg = merge_sort_desc(subset); mrg_ms = (time.perf_counter() - t0) * 1000
    t0 = time.perf_counter(); r_py = sorted(subset, key=lambda o: o["amount"], reverse=True); py_ms = (time.perf_counter() - t0) * 1000
    same = [o["amount"] for o in r_ins] == [o["amount"] for o in r_mrg] == [o["amount"] for o in r_py]
    print(f"Benchmark ({SORT_SIZE:,} orders): Insertion={ins_ms:.2f} ms | Merge={mrg_ms:.2f} ms | sorted()={py_ms:.2f} ms | Match={same}")
    print(f"Top 3: {[(o['order_id'], o['amount']) for o in r_py[:3]]}")

def find_duplicates(orders):
    seen, dups = {}, []
    for o in orders:
        key = (o["customer_id"], o["amount"], o["created_at"][:16])
        if key in seen:
            dups.append((seen[key], o))
        else:
            seen[key] = o
    return dups

def task3_duplicates(orders):
    print("\n--- Task 3: Duplicate Orders (Same Customer, Amount, Minute) ---")
    t0 = time.perf_counter()
    dups = find_duplicates(orders)
    ms = (time.perf_counter() - t0) * 1000
    print(f"Checked {len(orders):,} orders in {ms:.2f} ms | Duplicate pairs: {len(dups)}")
    for first, dup in dups[:10]:
        print(f"  {dup['order_id']} duplicates {first['order_id']} | {dup['customer_id']} | {dup['amount']:.2f} | {first['created_at']} vs {dup['created_at']}")

class Node:
    def __init__(self, value, next_node=None):
        self.value, self.next = value, next_node

class Stack:
    def __init__(self):
        self.top, self.size = None, 0
    def push(self, item):
        self.top = Node(item, self.top); self.size += 1
    def pop(self):
        if self.top is None:
            raise IndexError("stack is empty")
        val, self.top = self.top.value, self.top.next
        self.size -= 1
        return val
    def peek(self):
        if self.top is None:
            raise IndexError("stack is empty")
        return self.top.value

class Queue:
    def __init__(self):
        self.head = self.tail = None
        self.size = 0
    def enqueue(self, item):
        node = Node(item)
        if self.tail is None:
            self.head = self.tail = node
        else:
            self.tail.next = node; self.tail = node
        self.size += 1
    def dequeue(self):
        if self.head is None:
            raise IndexError("queue is empty")
        val, self.head = self.head.value, self.head.next
        if self.head is None:
            self.tail = None
        self.size -= 1
        return val

def task4_stack_queue():
    print("\n--- Task 4: Custom Stack & Queue vs list & deque ---")
    edits = Stack()
    for act in ["Change address to Bengaluru", "Apply coupon SAVE10", "Update qty from 1 to 3"]:
        edits.push(act)
    print(f"Undo Stack -> peek='{edits.peek()}', undo1='{edits.pop()}', undo2='{edits.pop()}', left={edits.size}")
    line = Queue()
    for oid in ["ORD-000101", "ORD-000102", "ORD-000103"]:
        line.enqueue(oid)
    print(f"Dispatch Queue -> next1={line.dequeue()}, next2={line.dequeue()}, left={line.size}")
    ops = 50000
    t0 = time.perf_counter(); s = Stack()
    for i in range(ops): s.push(i)
    for _ in range(ops): s.pop()
    s_ms = (time.perf_counter() - t0) * 1000
    t0 = time.perf_counter(); ls = []
    for i in range(ops): ls.append(i)
    for _ in range(ops): ls.pop()
    ls_ms = (time.perf_counter() - t0) * 1000
    t0 = time.perf_counter(); q = Queue()
    for i in range(ops): q.enqueue(i)
    for _ in range(ops): q.dequeue()
    q_ms = (time.perf_counter() - t0) * 1000
    t0 = time.perf_counter(); dq = deque()
    for i in range(ops): dq.append(i)
    for _ in range(ops): dq.popleft()
    dq_ms = (time.perf_counter() - t0) * 1000
    print(f"Benchmark ({ops:,} ops): CustomStack={s_ms:.2f} ms vs list={ls_ms:.2f} ms | CustomQueue={q_ms:.2f} ms vs deque={dq_ms:.2f} ms")

def greedy_change(amount, coins):
    left, used = amount, []
    for c in sorted(coins, reverse=True):
        while left >= c:
            left -= c; used.append(c)
    return (len(used), used) if left == 0 else (-1, [])

def dp_change(amount, coins):
    big = amount + 1
    dp, pick = [big] * (amount + 1), [-1] * (amount + 1)
    dp[0] = 0
    for a in range(1, amount + 1):
        for c in coins:
            if c <= a and dp[a - c] + 1 < dp[a]:
                dp[a], pick[a] = dp[a - c] + 1, c
    if dp[amount] == big:
        return -1, []
    used, cur = [], amount
    while cur > 0:
        used.append(pick[cur]); cur -= pick[cur]
    return dp[amount], used

def task5_refund_change():
    print("\n--- Task 5: Refund Notes/Coins (Greedy vs DP) ---")
    for label, coins, amt in [("INR", [2000, 500, 200, 100, 50, 20, 10, 5, 2, 1], 2893), ("Counterexample 1", [1, 3, 4], 6), ("Counterexample 2", [1, 5, 6, 9], 11)]:
        gc, gu = greedy_change(amt, coins)
        dc, du = dp_change(amt, coins)
        note = "same" if gc == dc else "greedy suboptimal"
        print(f"{label} {coins}, amount={amt} ({note}): Greedy={gc} {gu} | DP={dc} {du}")

print("Day 1 - Set 1: Retail Order Desk")
csv_path = os.path.join(os.path.dirname(os.path.abspath(__file__)), "orders.csv")
created_csv = False
try:
    if not os.path.exists(csv_path):
        generate_orders_csv(csv_path, TOTAL_ORDERS)
        created_csv = True
        print("Generated temporary orders.csv (50,000 rows, seed=42)")
    else:
        print("Loaded existing orders.csv")
    all_orders = load_orders(csv_path)
    task1_search(all_orders)
    task2_sorting(all_orders)
    task3_duplicates(all_orders)
    task4_stack_queue()
    task5_refund_change()
finally:
    if created_csv and os.path.exists(csv_path):
        os.remove(csv_path)
