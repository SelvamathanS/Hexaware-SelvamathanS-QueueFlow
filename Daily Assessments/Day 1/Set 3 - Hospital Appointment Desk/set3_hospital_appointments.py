import random
import time

SEED = 42
PATIENT_COUNT = 20000
LOOKUP_COUNT = 1000
SORT_SIZE = 2000

def linear_search(patients, target):
    for steps, p in enumerate(patients, 1):
        if p["id"] == target:
            return p, steps
    return None, len(patients)

def binary_search(patients, target):
    lo, hi, steps = 0, len(patients) - 1, 0
    while lo <= hi:
        mid = (lo + hi) // 2
        steps += 1
        mid_id = patients[mid]["id"]
        if mid_id == target:
            return patients[mid], steps
        if mid_id < target:
            lo = mid + 1
        else:
            hi = mid - 1
    return None, steps

def task1_search():
    print("\n--- Task 1: Linear vs Binary Search (20,000 Patients) ---")
    rng = random.Random(SEED)
    patients = [{"id": f"PAT-{i:06d}", "name": f"Patient_{i}", "age": rng.randint(1, 90)} for i in range(1, PATIENT_COUNT + 1)]
    queries = [f"PAT-{rng.randint(1, PATIENT_COUNT):06d}" for _ in range(LOOKUP_COUNT)]
    t0 = time.perf_counter(); l_cmp = sum(linear_search(patients, q)[1] for q in queries); l_ms = (time.perf_counter() - t0) * 1000
    t0 = time.perf_counter(); b_cmp = sum(binary_search(patients, q)[1] for q in queries); b_ms = (time.perf_counter() - t0) * 1000
    print(f"Records: {PATIENT_COUNT:,} | Lookups: {LOOKUP_COUNT:,}")
    print(f"  Linear: {l_ms:8.3f} ms, avg cmp={l_cmp / LOOKUP_COUNT:,.1f}")
    print(f"  Binary: {b_ms:8.3f} ms, avg cmp={b_cmp / LOOKUP_COUNT:.2f}")
    print(f"  Speed : Binary is {l_ms / b_ms:,.1f}x faster")

def appt_key(a):
    return (a["urgency"], a["arrival"])

def selection_sort(appts, trace=False):
    arr, swaps = appts[:], 0
    for i in range(len(arr) - 1):
        min_idx = i
        for j in range(i + 1, len(arr)):
            if appt_key(arr[j]) < appt_key(arr[min_idx]):
                min_idx = j
        if min_idx != i:
            arr[i], arr[min_idx] = arr[min_idx], arr[i]; swaps += 1
        if trace:
            print(f"  Pass {i + 1}: {[(a['id'], appt_key(a)) for a in arr]}")
    return arr, swaps

def quick_sort(appts, trace=None):
    arr, swaps = appts[:], 0
    def median_of_three(lo, hi):
        mid = (lo + hi) // 2
        cands = sorted([(appt_key(arr[lo]), lo), (appt_key(arr[mid]), mid), (appt_key(arr[hi]), hi)])
        return cands[1][1]
    def partition(lo, hi):
        nonlocal swaps
        p_idx = median_of_three(lo, hi)
        if p_idx != hi:
            arr[p_idx], arr[hi] = arr[hi], arr[p_idx]; swaps += 1
        pivot, i = appt_key(arr[hi]), lo
        for j in range(lo, hi):
            if appt_key(arr[j]) <= pivot:
                if i != j:
                    arr[i], arr[j] = arr[j], arr[i]; swaps += 1
                i += 1
        if i != hi:
            arr[i], arr[hi] = arr[hi], arr[i]; swaps += 1
        if trace is not None:
            trace.append(f"partition({lo}..{hi}), pivot={pivot} -> {i}: {[(a['id'], appt_key(a)) for a in arr]}")
        return i
    def qs(lo, hi):
        if lo < hi:
            p = partition(lo, hi)
            qs(lo, p - 1); qs(p + 1, hi)
    qs(0, len(arr) - 1)
    return arr, swaps

def task2_sorting():
    print("\n--- Task 2: Selection Sort vs Quick Sort (Urgency, Arrival) ---")
    demo = [
        {"id": "A1", "urgency": 3, "arrival": 550}, {"id": "A2", "urgency": 1, "arrival": 570},
        {"id": "A3", "urgency": 4, "arrival": 540}, {"id": "A4", "urgency": 2, "arrival": 560},
        {"id": "A5", "urgency": 1, "arrival": 545}, {"id": "A6", "urgency": 2, "arrival": 555},
    ]
    print("Sample:", [(a["id"], appt_key(a)) for a in demo])
    print("Selection Sort trace:")
    _, s_swaps = selection_sort(demo, trace=True)
    print(f"  Swaps: {s_swaps}")
    q_trace = []
    _, q_swaps = quick_sort(demo, trace=q_trace)
    print("Quick Sort trace:")
    for line in q_trace:
        print(f"  {line}")
    print(f"  Swaps: {q_swaps}")

    rng = random.Random(SEED)
    bulk = [{"id": f"A-{i:04d}", "urgency": rng.randint(1, 4), "arrival": rng.randint(480, 1080)} for i in range(SORT_SIZE)]
    t0 = time.perf_counter(); r_sel, sel_swaps = selection_sort(bulk); sel_ms = (time.perf_counter() - t0) * 1000
    t0 = time.perf_counter(); r_qck, qck_swaps = quick_sort(bulk); qck_ms = (time.perf_counter() - t0) * 1000
    same = [appt_key(a) for a in r_sel] == [appt_key(a) for a in r_qck]
    print(f"Benchmark ({SORT_SIZE:,} appts): Selection swaps={sel_swaps:,} ({sel_ms:.2f} ms) | Quick swaps={qck_swaps:,} ({qck_ms:.2f} ms) | Speedup={sel_ms / qck_ms:.1f}x | Match={same}")

def find_conflicts_hash(bookings):
    seen, conflicts = {}, []
    for bid, pid, slot in bookings:
        key = (pid, slot)
        if key in seen:
            conflicts.append((seen[key], bid, pid, slot))
        else:
            seen[key] = bid
    return conflicts

def find_conflicts_list(bookings):
    seen, conflicts = [], []
    for bid, pid, slot in bookings:
        matched = next((pb for pb, pp, ps in seen if pp == pid and ps == slot), None)
        if matched is not None:
            conflicts.append((matched, bid, pid, slot))
        else:
            seen.append((bid, pid, slot))
    return conflicts

def task3_double_bookings():
    print("\n--- Task 3: Double-Booked Slots (Hash Dict vs List Scan) ---")
    rng = random.Random(SEED)
    slots = [f"2026-10-14 {h:02d}:{m:02d}" for h in range(9, 17) for m in (0, 15, 30, 45)]
    bookings = [(f"BK-{i:05d}", f"PAT-{rng.randint(1, 5000):05d}", rng.choice(slots)) for i in range(1, 4996)]
    bookings += [
        ("BK-04996", "PAT-00010", "2026-10-14 10:15"), ("BK-04997", "PAT-00010", "2026-10-14 10:15"),
        ("BK-04998", "PAT-00022", "2026-10-14 14:30"), ("BK-04999", "PAT-00022", "2026-10-14 14:30"),
        ("BK-05000", "PAT-00033", "2026-10-14 11:00"),
    ]
    t0 = time.perf_counter(); h_res = find_conflicts_hash(bookings); h_ms = (time.perf_counter() - t0) * 1000
    t0 = time.perf_counter(); l_res = find_conflicts_list(bookings); l_ms = (time.perf_counter() - t0) * 1000
    print(f"Checked {len(bookings):,} bookings -> Hash: {len(h_res)} conflicts ({h_ms:.3f} ms) | List: {len(l_res)} ({l_ms:.3f} ms) | Speedup={l_ms / h_ms:,.1f}x | Match={h_res == l_res}")
    for first_id, second_id, pid, slot in h_res[-5:]:
        print(f"  {pid} at {slot} ({first_id} & {second_id})")

class Node:
    def __init__(self, value, next_node=None):
        self.value, self.next = value, next_node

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

def task4_queue_stack():
    print("\n--- Task 4: Walk-In Token Queue & Recent Patients Stack ---")
    tokens = Queue()
    for t in ["T-01 (PAT-00101)", "T-02 (PAT-00205)", "T-03 (PAT-00319)"]:
        tokens.enqueue(t)
    print(f"Walk-in Queue (FIFO) -> serve1='{tokens.dequeue()}', serve2='{tokens.dequeue()}', waiting={tokens.size}")
    recent = Stack()
    for p in ["PAT-00101 - Meera K.", "PAT-00205 - Arjun R.", "PAT-00319 - Priya N."]:
        recent.push(p)
    print(f"Recent Stack (LIFO) -> peek='{recent.peek()}', back1='{recent.pop()}', back2='{recent.pop()}', left={recent.size}")

def latest_non_overlapping(ends, start, limit):
    lo, hi = 0, limit
    while lo < hi:
        mid = (lo + hi) // 2
        if ends[mid] <= start:
            lo = mid + 1
        else:
            hi = mid
    return lo

def dp_schedule(slots, by_duration=False):
    ordered = sorted(slots, key=lambda s: (s["end"], s["start"]))
    ends, n = [s["end"] for s in ordered], len(ordered)
    dp, take, prev = [0] * (n + 1), [False] * n, [0] * n
    for i in range(1, n + 1):
        s = ordered[i - 1]
        p = latest_non_overlapping(ends, s["start"], i - 1)
        prev[i - 1] = p
        val = (s["end"] - s["start"]) if by_duration else 1
        if dp[p] + val > dp[i - 1]:
            dp[i], take[i - 1] = dp[p] + val, True
        else:
            dp[i] = dp[i - 1]
    picked, i = [], n
    while i > 0:
        if take[i - 1]:
            picked.append(ordered[i - 1]); i = prev[i - 1]
        else:
            i -= 1
    return dp[n], picked[::-1]

def greedy_schedule(slots, mode):
    key_fn = (lambda s: (s["start"], s["end"])) if mode == "start" else (lambda s: (s["end"] - s["start"], s["end"])) if mode == "duration" else (lambda s: (s["end"], s["start"]))
    picked = []
    for s in sorted(slots, key=key_fn):
        if all(s["end"] <= c["start"] or s["start"] >= c["end"] for c in picked):
            picked.append(s)
    return sorted(picked, key=lambda s: s["start"])

def fmt_time(m):
    return f"{m // 60:02d}:{m % 60:02d}"

def task5_scheduling():
    print("\n--- Task 5: Shift Scheduling (DP vs Greedy) ---")
    shift = [
        {"name": "S1", "start": 540, "end": 720}, {"name": "S2", "start": 555, "end": 600},
        {"name": "S3", "start": 590, "end": 620}, {"name": "S4", "start": 615, "end": 675},
        {"name": "S5", "start": 675, "end": 720}, {"name": "S6", "start": 720, "end": 780},
        {"name": "S7", "start": 750, "end": 810}, {"name": "S8", "start": 780, "end": 840},
    ]
    print("Slots:", [f"{s['name']}({fmt_time(s['start'])}-{fmt_time(s['end'])})" for s in shift])
    dp_cnt, dp_pick = dp_schedule(shift)
    gs, gd, ge = greedy_schedule(shift, "start"), greedy_schedule(shift, "duration"), greedy_schedule(shift, "end")
    print(f"Max count -> DP: {dp_cnt} {[s['name'] for s in dp_pick]} | EarliestStart: {len(gs)} {[s['name'] for s in gs]} | Shortest: {len(gd)} {[s['name'] for s in gd]} | EarliestFinish: {len(ge)} {[s['name'] for s in ge]}")
    weighted = [{"name": "W1", "start": 540, "end": 600}, {"name": "W2", "start": 570, "end": 750}, {"name": "W3", "start": 615, "end": 675}]
    dp_min, dp_w = dp_schedule(weighted, by_duration=True)
    gf_w = greedy_schedule(weighted, "end")
    print(f"Max minutes (weighted) -> DP: {dp_min} min {[s['name'] for s in dp_w]} | Greedy EarliestFinish: {sum(s['end'] - s['start'] for s in gf_w)} min {[s['name'] for s in gf_w]} (suboptimal)")

print("Day 1 - Set 3: Hospital Appointment Desk")
task1_search()
task2_sorting()
task3_double_bookings()
task4_queue_stack()
task5_scheduling()
