"""
Day 2 - Set 1: E-Commerce Catalogue and Traffic Analysis
Mavericks Segue 2026 | Python Track (Standard Library Only)

Tasks:
1. Build a Binary Search Tree of product categories (insert, search) and print
   inorder, preorder, and postorder traversals for 15 sample categories.
2. Implement a small hash table with chaining for SKU look-up, demonstrate one
   collision, then solve SKU lookup for 100,000 SKUs with built-in dict and
   compare look-up time.
3. Model microservice deployment dependencies as a directed graph; produce a
   valid deployment order with BFS (Kahn's) and DFS topological sort, and detect
   a circular dependency.
4. Given requests-per-minute for 24 hours (1,440 mins), find the busiest
   continuous 3-hour (180-min) window using a sliding window.
5. Given a sorted list of order values, use two pointers to find all pairs that
   add up to a gift-card value.
"""

from __future__ import annotations

import random
import sys
import time
from collections import deque
from typing import Dict, List, Optional, Tuple


SEED = 42
SKU_COUNT = 100_000
SKU_LOOKUP_COUNT = 10_000


# ---------------------------------------------------------------------------
# Task 1: Binary Search Tree of Product Categories (15 samples)
# ---------------------------------------------------------------------------
class CategoryNode:
    __slots__ = ("key", "left", "right")

    def __init__(self, key: str) -> None:
        self.key = key
        self.left: Optional["CategoryNode"] = None
        self.right: Optional["CategoryNode"] = None


class CategoryBST:
    def __init__(self) -> None:
        self.root: Optional[CategoryNode] = None

    def insert(self, key: str) -> None:
        if self.root is None:
            self.root = CategoryNode(key)
            return
        cur = self.root
        while True:
            if key < cur.key:
                if cur.left is None:
                    cur.left = CategoryNode(key)
                    return
                cur = cur.left
            elif key > cur.key:
                if cur.right is None:
                    cur.right = CategoryNode(key)
                    return
                cur = cur.right
            else:
                return  # Ignore duplicate category

    def search(self, key: str) -> bool:
        cur = self.root
        while cur is not None:
            if key == cur.key:
                return True
            cur = cur.left if key < cur.key else cur.right
        return False

    def inorder(self) -> List[str]:
        out: List[str] = []

        def _dfs(node: Optional[CategoryNode]) -> None:
            if node is None:
                return
            _dfs(node.left)
            out.append(node.key)
            _dfs(node.right)

        _dfs(self.root)
        return out

    def preorder(self) -> List[str]:
        out: List[str] = []

        def _dfs(node: Optional[CategoryNode]) -> None:
            if node is None:
                return
            out.append(node.key)
            _dfs(node.left)
            _dfs(node.right)

        _dfs(self.root)
        return out

    def postorder(self) -> List[str]:
        out: List[str] = []

        def _dfs(node: Optional[CategoryNode]) -> None:
            if node is None:
                return
            _dfs(node.left)
            _dfs(node.right)
            out.append(node.key)

        _dfs(self.root)
        return out


def run_task_1() -> None:
    print("=" * 72)
    print("TASK 1: Category BST (Insert, Search, 3 Traversals on 15 Categories)")
    print("=" * 72)
    categories = [
        "Home", "Electronics", "Toys", "Books", "Fashion",
        "Sports", "Beauty", "Automotive", "Grocery", "Kitchen",
        "Furniture", "Footwear", "Pets", "Stationery", "Watches",
    ]
    bst = CategoryBST()
    for cat in categories:
        bst.insert(cat)

    print(f"Inserted {len(categories)} categories:")
    print(" ", categories)
    print("\nInorder   (sorted alphabetical):", bst.inorder())
    print("Preorder  (root-left-right)    :", bst.preorder())
    print("Postorder (left-right-root)    :", bst.postorder())
    print("\nSearch checks:")
    for query in ["Kitchen", "Watches", "Drones"]:
        print(f"  search('{query}') -> {bst.search(query)}")


# ---------------------------------------------------------------------------
# Task 2: Chaining Hash Table vs Built-in dict (100,000 SKUs)
# ---------------------------------------------------------------------------
class ChainingHashTable:
    """Simple educational hash table using separate chaining."""

    def __init__(self, capacity: int = 8) -> None:
        self.capacity = capacity
        self.buckets: List[List[Tuple[str, float]]] = [[] for _ in range(capacity)]
        self.size = 0
        self.collisions = 0

    def _hash(self, key: str) -> int:
        # Deterministic polynomial rolling hash so collisions are reproducible
        h = 0
        for ch in key:
            h = (h * 31 + ord(ch)) % self.capacity
        return h

    def put(self, key: str, value: float) -> int:
        idx = self._hash(key)
        bucket = self.buckets[idx]
        for pos, (k, _) in enumerate(bucket):
            if k == key:
                bucket[pos] = (key, value)
                return idx
        if bucket:
            self.collisions += 1
        bucket.append((key, value))
        self.size += 1
        return idx

    def get(self, key: str) -> Optional[float]:
        idx = self._hash(key)
        for k, v in self.buckets[idx]:
            if k == key:
                return v
        return None


def run_task_2() -> None:
    print("\n" + "=" * 72)
    print("TASK 2: Chaining Hash Table (Collision Demo) vs Built-in dict (100k SKUs)")
    print("=" * 72)

    # Small table to demonstrate collision clearly
    small_ht = ChainingHashTable(capacity=5)
    demo_skus = [
        ("SKU-101", 499.0),
        ("SKU-106", 799.0),  # Collides with SKU-101 mod 5 (same trailing digit mod 5)
        ("SKU-202", 1299.0),
        ("SKU-303", 249.0),
        ("SKU-404", 1999.0),
    ]
    print("Small ChainingHashTable (capacity=5) insertions:")
    for sku, price in demo_skus:
        bucket_idx = small_ht.put(sku, price)
        print(f"  put('{sku}', {price}) -> bucket[{bucket_idx}]")
    print(f"Total collisions observed: {small_ht.collisions}")
    print("Bucket contents:")
    for i, bucket in enumerate(small_ht.buckets):
        if bucket:
            print(f"  bucket[{i}] -> {bucket}")
    print(f"Lookup colliding key 'SKU-106' -> {small_ht.get('SKU-106')}")

    # 100,000 SKUs benchmark
    rng = random.Random(SEED)
    skus = [(f"SKU-{i:06d}", round(rng.uniform(49.0, 9999.0), 2)) for i in range(SKU_COUNT)]
    queries = [f"SKU-{rng.randrange(SKU_COUNT):06d}" for _ in range(SKU_LOOKUP_COUNT)]

    # Built-in dict
    builtin_map: Dict[str, float] = {}
    t0 = time.perf_counter()
    for k, v in skus:
        builtin_map[k] = v
    dict_build_ms = (time.perf_counter() - t0) * 1000

    t0 = time.perf_counter()
    dict_hits = sum(1 for q in queries if builtin_map.get(q) is not None)
    dict_lookup_ms = (time.perf_counter() - t0) * 1000

    # Properly sized chaining hash table (capacity ~1.3x n)
    custom_ht = ChainingHashTable(capacity=131_071)
    t0 = time.perf_counter()
    for k, v in skus:
        custom_ht.put(k, v)
    custom_build_ms = (time.perf_counter() - t0) * 1000

    t0 = time.perf_counter()
    custom_hits = sum(1 for q in queries if custom_ht.get(q) is not None)
    custom_lookup_ms = (time.perf_counter() - t0) * 1000

    print(f"\n[Benchmark: {SKU_COUNT:,} SKUs, {SKU_LOOKUP_COUNT:,} random lookups]")
    print(f"  ChainingHashTable (cap=131,071): build={custom_build_ms:7.2f} ms | lookup={custom_lookup_ms:6.2f} ms | hits={custom_hits} | collisions={custom_ht.collisions:,}")
    print(f"  Built-in dict (C open-addr)    : build={dict_build_ms:7.2f} ms | lookup={dict_lookup_ms:6.2f} ms | hits={dict_hits}")
    print(f"  Lookup speedup                 : dict is {custom_lookup_ms / dict_lookup_ms:,.1f}x faster")


# ---------------------------------------------------------------------------
# Task 3: Microservice Deployment Dependencies (Topological Sort & Cycle Check)
# ---------------------------------------------------------------------------
def build_deploy_graph(services: List[str], deps: List[Tuple[str, str]]) -> Dict[str, List[str]]:
    """
    Edge direction: (service, depends_on) means 'depends_on -> service'
    (depends_on MUST be deployed before service).
    """
    adj: Dict[str, List[str]] = {s: [] for s in services}
    for svc, req in deps:
        adj[req].append(svc)
    for s in adj:
        adj[s].sort()
    return adj


def topo_sort_bfs_kahn(adj: Dict[str, List[str]]) -> Tuple[Optional[List[str]], bool]:
    """Return (valid_order or None, has_cycle)."""
    indegree = {u: 0 for u in adj}
    for u in adj:
        for v in adj[u]:
            indegree[v] += 1

    queue = deque(sorted(u for u, d in indegree.items() if d == 0))
    order: List[str] = []
    while queue:
        u = queue.popleft()
        order.append(u)
        for v in adj[u]:
            indegree[v] -= 1
            if indegree[v] == 0:
                queue.append(v)

    if len(order) != len(adj):
        return None, True
    return order, False


def topo_sort_dfs_and_cycle(adj: Dict[str, List[str]]) -> Tuple[Optional[List[str]], Optional[List[str]]]:
    """3-color DFS: returns (topological_order, cycle_path)."""
    color: Dict[str, int] = {u: 0 for u in adj}  # 0=unvisited, 1=visiting, 2=done
    postorder: List[str] = []
    stack_path: List[str] = []

    def _dfs(u: str) -> Optional[List[str]]:
        color[u] = 1
        stack_path.append(u)
        for v in adj[u]:
            if color[v] == 1:
                idx = stack_path.index(v)
                return stack_path[idx:] + [v]
            if color[v] == 0:
                cyc = _dfs(v)
                if cyc is not None:
                    return cyc
        stack_path.pop()
        color[u] = 2
        postorder.append(u)
        return None

    for node in sorted(adj):
        if color[node] == 0:
            cyc = _dfs(node)
            if cyc is not None:
                return None, cyc

    postorder.reverse()
    return postorder, None


def run_task_3() -> None:
    print("\n" + "=" * 72)
    print("TASK 3: Microservice Deployment Order (BFS/DFS) & Circular Dependency")
    print("=" * 72)

    services = ["inventory", "pricing", "cart", "auth", "payment", "fraud_check", "checkout", "notification"]
    # (service, depends_on) e.g. cart depends on pricing, pricing depends on inventory
    dependencies = [
        ("cart", "pricing"),
        ("pricing", "inventory"),
        ("cart", "auth"),
        ("payment", "fraud_check"),
        ("checkout", "cart"),
        ("checkout", "payment"),
        ("notification", "checkout"),
    ]
    dag = build_deploy_graph(services, dependencies)
    print("DAG dependency edges (deploy-before -> dependent):")
    for u in sorted(dag):
        print(f"  {u:12s} -> {dag[u]}")

    bfs_order, bfs_cyc = topo_sort_bfs_kahn(dag)
    dfs_order, dfs_cyc = topo_sort_dfs_and_cycle(dag)
    print(f"\nValid deployment order (BFS Kahn's) : {bfs_order} | cycle={bfs_cyc}")
    print(f"Valid deployment order (DFS)        : {dfs_order} | cycle={dfs_cyc is not None}")

    # Cyclic graph test: inventory depends on cart (cart -> pricing -> inventory -> cart)
    cyclic_deps = dependencies + [("inventory", "cart")]
    cyc_graph = build_deploy_graph(services, cyclic_deps)
    _, has_cyc_bfs = topo_sort_bfs_kahn(cyc_graph)
    _, found_cycle = topo_sort_dfs_and_cycle(cyc_graph)
    print(f"\nCyclic graph check (added inventory depends on cart):")
    print(f"  BFS Kahn's detected cycle : {has_cyc_bfs}")
    print(f"  DFS detected cycle path   : {' -> '.join(found_cycle) if found_cycle else None}")


# ---------------------------------------------------------------------------
# Task 4: Busiest Continuous 3-Hour Window (Sliding Window over 1,440 minutes)
# ---------------------------------------------------------------------------
def busiest_window_sliding(rpm: List[int], window_size: int = 180) -> Tuple[int, int, int]:
    """Return (start_minute, end_minute_exclusive, max_requests) in O(n)."""
    if window_size <= 0 or window_size > len(rpm):
        raise ValueError("Invalid window size")
    cur_sum = sum(rpm[:window_size])
    best_sum = cur_sum
    best_start = 0
    for right in range(window_size, len(rpm)):
        cur_sum += rpm[right] - rpm[right - window_size]
        if cur_sum > best_sum:
            best_sum = cur_sum
            best_start = right - window_size + 1
    return best_start, best_start + window_size, best_sum


def _fmt_hhmm(minute: int) -> str:
    return f"{minute // 60:02d}:{minute % 60:02d}"


def run_task_4() -> None:
    print("\n" + "=" * 72)
    print("TASK 4: Busiest 3-Hour Traffic Window (Sliding Window over 24 Hours)")
    print("=" * 72)
    rng = random.Random(SEED)
    rpm: List[int] = []
    for m in range(1_440):
        hour = m // 60
        base = 120
        if 18 <= hour < 21:      # Evening flash-sale peak: 18:00-21:00
            base = 650
        elif 10 <= hour < 14:    # Midday bump
            base = 380
        elif 0 <= hour < 6:      # Quiet overnight
            base = 45
        rpm.append(base + rng.randint(-20, 40))

    start, end, total_req = busiest_window_sliding(rpm, window_size=180)
    # Cross-verify against brute-force
    bf_max = max(sum(rpm[i : i + 180]) for i in range(len(rpm) - 180 + 1))

    print(f"Total minutes analyzed : {len(rpm):,} (24 hours)")
    print(f"Window size            : 180 minutes (3 hours)")
    print(f"Busiest window         : {_fmt_hhmm(start)} to {_fmt_hhmm(end)} (indices {start}..{end - 1})")
    print(f"Total requests         : {total_req:,}")
    print(f"Average RPM            : {total_req / 180:.2f}")
    print(f"Matches brute-force    : {total_req == bf_max}")


# ---------------------------------------------------------------------------
# Task 5: Two-Pointer Pair Sum for Gift-Card Value
# ---------------------------------------------------------------------------
def find_pairs_two_pointer(sorted_vals: List[int], target: int) -> List[Tuple[int, int]]:
    """Find all unique value pairs (a, b) with a + b == target in O(n)."""
    left, right = 0, len(sorted_vals) - 1
    pairs: List[Tuple[int, int]] = []
    while left < right:
        s = sorted_vals[left] + sorted_vals[right]
        if s == target:
            pairs.append((sorted_vals[left], sorted_vals[right]))
            lv, rv = sorted_vals[left], sorted_vals[right]
            while left < right and sorted_vals[left] == lv:
                left += 1
            while left < right and sorted_vals[right] == rv:
                right -= 1
        elif s < target:
            left += 1
        else:
            right -= 1
    return pairs


def run_task_5() -> None:
    print("\n" + "=" * 72)
    print("TASK 5: Two-Pointer Pair Sum Matching Gift-Card Value")
    print("=" * 72)
    order_values = [150, 200, 200, 300, 400, 500, 600, 700, 800, 800, 950, 1000]
    gift_card = 1000
    pairs = find_pairs_two_pointer(order_values, gift_card)

    # Brute-force verification
    bf_pairs = sorted({
        (order_values[i], order_values[j])
        for i in range(len(order_values))
        for j in range(i + 1, len(order_values))
        if order_values[i] + order_values[j] == gift_card
    })
    print(f"Sorted order values : {order_values}")
    print(f"Gift-card target    : {gift_card}")
    print(f"Unique pairs found  : {pairs}")
    print(f"Matches brute-force : {pairs == bf_pairs}")


def main() -> None:
    print("DAY 2 - SET 1: E-COMMERCE CATALOGUE AND TRAFFIC ANALYSIS")
    print(f"Python {sys.version.split()[0]} | Seed={SEED}\n")
    run_task_1()
    run_task_2()
    run_task_3()
    run_task_4()
    run_task_5()


if __name__ == "__main__":
    main()
