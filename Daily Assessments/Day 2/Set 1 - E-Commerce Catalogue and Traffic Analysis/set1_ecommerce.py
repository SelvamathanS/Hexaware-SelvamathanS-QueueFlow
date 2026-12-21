import random
import time
from collections import deque

SEED = 42
SKU_COUNT = 100000
LOOKUP_COUNT = 10000


class Node:
    def __init__(self, key):
        self.key = key
        self.left = None
        self.right = None


class BST:
    def __init__(self):
        self.root = None

    def insert(self, key):
        if self.root is None:
            self.root = Node(key)
            return
        cur = self.root
        while cur.key != key:
            if key < cur.key:
                if cur.left is None:
                    cur.left = Node(key)
                    return
                cur = cur.left
            else:
                if cur.right is None:
                    cur.right = Node(key)
                    return
                cur = cur.right

    def search(self, key):
        cur = self.root
        while cur is not None:
            if key == cur.key:
                return True
            cur = cur.left if key < cur.key else cur.right
        return False

    def traverse(self, mode):
        out = []

        def walk(node):
            if node is None:
                return
            if mode == "pre":
                out.append(node.key)
            walk(node.left)
            if mode == "in":
                out.append(node.key)
            walk(node.right)
            if mode == "post":
                out.append(node.key)

        walk(self.root)
        return out


class HashTable:
    def __init__(self, size=8):
        self.size = size
        self.buckets = [[] for _ in range(size)]
        self.collisions = 0

    def _hash(self, key):
        total = 0
        for ch in key:
            total = (total * 31 + ord(ch)) % self.size
        return total

    def put(self, key, value):
        idx = self._hash(key)
        bucket = self.buckets[idx]
        for i, (k, _) in enumerate(bucket):
            if k == key:
                bucket[i] = (key, value)
                return idx
        if bucket:
            self.collisions += 1
        bucket.append((key, value))
        return idx

    def get(self, key):
        for k, v in self.buckets[self._hash(key)]:
            if k == key:
                return v
        return None


def task1_categories():
    categories = [
        "Home", "Electronics", "Toys", "Books", "Fashion",
        "Sports", "Beauty", "Automotive", "Grocery", "Kitchen",
        "Furniture", "Footwear", "Pets", "Stationery", "Watches",
    ]
    tree = BST()
    for name in categories:
        tree.insert(name)
    print(f"Categories ({len(categories)}): {categories}")
    print(f"Inorder   : {tree.traverse('in')}")
    print(f"Preorder  : {tree.traverse('pre')}")
    print(f"Postorder : {tree.traverse('post')}")
    for item in ["Kitchen", "Watches", "Drones"]:
        print(f"Search '{item}': {tree.search(item)}")


def task2_sku_lookup():
    small = HashTable(size=5)
    demo = [("SKU-101", 499.0), ("SKU-106", 799.0), ("SKU-202", 1299.0), ("SKU-303", 249.0), ("SKU-404", 1999.0)]
    print("Small hash table (size=5, SKU-101 and SKU-106 collide):")
    for sku, price in demo:
        print(f"  {sku} ({price}) -> bucket[{small.put(sku, price)}]")
    print(f"Collisions: {small.collisions} | Lookup 'SKU-106': {small.get('SKU-106')}")
    for i, b in enumerate(small.buckets):
        if b:
            print(f"  bucket[{i}] = {b}")

    rng = random.Random(SEED)
    skus = [(f"SKU-{i:06d}", round(rng.uniform(49.0, 9999.0), 2)) for i in range(SKU_COUNT)]
    queries = [f"SKU-{rng.randrange(SKU_COUNT):06d}" for _ in range(LOOKUP_COUNT)]

    sku_dict = {}
    t0 = time.perf_counter()
    for k, v in skus:
        sku_dict[k] = v
    dict_build = (time.perf_counter() - t0) * 1000
    t0 = time.perf_counter()
    dict_hits = sum(1 for q in queries if sku_dict.get(q) is not None)
    dict_lookup = (time.perf_counter() - t0) * 1000

    table = HashTable(size=131071)
    t0 = time.perf_counter()
    for k, v in skus:
        table.put(k, v)
    ht_build = (time.perf_counter() - t0) * 1000
    t0 = time.perf_counter()
    ht_hits = sum(1 for q in queries if table.get(q) is not None)
    ht_lookup = (time.perf_counter() - t0) * 1000

    print(f"\nBenchmark ({SKU_COUNT:,} SKUs, {LOOKUP_COUNT:,} lookups):")
    print(f"  HashTable : build={ht_build:.2f} ms, lookup={ht_lookup:.2f} ms, hits={ht_hits}, collisions={table.collisions:,}")
    print(f"  dict      : build={dict_build:.2f} ms, lookup={dict_lookup:.2f} ms, hits={dict_hits}")
    print(f"  Speedup   : dict is {ht_lookup / dict_lookup:.1f}x faster")


def build_graph(services, deps):
    # edge points from dependency -> dependent service
    graph = {s: [] for s in services}
    for svc, needed in deps:
        graph[needed].append(svc)
    for s in graph:
        graph[s].sort()
    return graph


def topo_bfs(graph):
    indegree = {n: 0 for n in graph}
    for n in graph:
        for nxt in graph[n]:
            indegree[nxt] += 1
    queue = deque(sorted(n for n, d in indegree.items() if d == 0))
    order = []
    while queue:
        cur = queue.popleft()
        order.append(cur)
        for nxt in graph[cur]:
            indegree[nxt] -= 1
            if indegree[nxt] == 0:
                queue.append(nxt)
    return (order, False) if len(order) == len(graph) else (None, True)


def topo_dfs(graph):
    state = {n: 0 for n in graph}  # 0=new, 1=visiting, 2=done
    post, path = [], []

    def dfs(u):
        state[u] = 1
        path.append(u)
        for v in graph[u]:
            if state[v] == 1:
                return path[path.index(v):] + [v]
            if state[v] == 0:
                cyc = dfs(v)
                if cyc:
                    return cyc
        path.pop()
        state[u] = 2
        post.append(u)
        return None

    for node in sorted(graph):
        if state[node] == 0:
            cyc = dfs(node)
            if cyc:
                return None, cyc
    return post[::-1], None


def task3_microservices():
    services = ["inventory", "pricing", "cart", "auth", "payment", "fraud_check", "checkout", "notification"]
    deps = [("cart", "pricing"), ("pricing", "inventory"), ("cart", "auth"), ("payment", "fraud_check"), ("checkout", "cart"), ("checkout", "payment"), ("notification", "checkout")]
    graph = build_graph(services, deps)
    print("Dependency graph (deploy first -> dependent):")
    for node in sorted(graph):
        print(f"  {node:12s} -> {graph[node]}")
    bfs_order, bfs_cyc = topo_bfs(graph)
    dfs_order, dfs_cyc = topo_dfs(graph)
    print(f"BFS order: {bfs_order} (cycle={bfs_cyc})")
    print(f"DFS order: {dfs_order} (cycle={dfs_cyc is not None})")

    cyclic = build_graph(services, deps + [("inventory", "cart")])
    print(f"With ('inventory', 'cart') -> BFS cycle={topo_bfs(cyclic)[1]}, DFS path={' -> '.join(topo_dfs(cyclic)[1])}")


def task4_traffic_window():
    rng = random.Random(SEED)
    rpm = [(650 if 18 <= m // 60 < 21 else 380 if 10 <= m // 60 < 14 else 45 if m // 60 < 6 else 120) + rng.randint(-20, 40) for m in range(1440)]
    win = 180
    cur_sum = best_sum = sum(rpm[:win])
    best_start = 0
    for i in range(win, len(rpm)):
        cur_sum += rpm[i] - rpm[i - win]
        if cur_sum > best_sum:
            best_sum, best_start = cur_sum, i - win + 1
    end = best_start + win
    brute = max(sum(rpm[i:i + win]) for i in range(len(rpm) - win + 1))
    print(f"Minutes analyzed : {len(rpm):,} (window={win} min / 3 hrs)")
    print(f"Busiest window   : {best_start // 60:02d}:{best_start % 60:02d} to {end // 60:02d}:{end % 60:02d} (indices {best_start}..{end - 1})")
    print(f"Total requests   : {best_sum:,} (avg {best_sum / win:.2f} RPM) | matches brute={best_sum == brute}")


def task5_gift_card_pairs():
    orders = [150, 200, 200, 300, 400, 500, 600, 700, 800, 800, 950, 1000]
    target, left, right, pairs = 1000, 0, len(orders) - 1, []
    while left < right:
        s = orders[left] + orders[right]
        if s == target:
            a, b = orders[left], orders[right]
            pairs.append((a, b))
            while left < right and orders[left] == a:
                left += 1
            while left < right and orders[right] == b:
                right -= 1
        elif s < target:
            left += 1
        else:
            right -= 1
    print(f"Sorted orders : {orders}\nTarget        : {target}\nPairs found   : {pairs}")


print("Day 2 - Set 1: E-Commerce Catalogue and Traffic Analysis")
print("\n--- Task 1: Category BST ---")
task1_categories()
print("\n--- Task 2: Chaining Hash Table vs dict ---")
task2_sku_lookup()
print("\n--- Task 3: Microservice Deploy Order & Cycle Check ---")
task3_microservices()
print("\n--- Task 4: Busiest 3-Hour Traffic Window ---")
task4_traffic_window()
print("\n--- Task 5: Gift-Card Pair Sum ---")
task5_gift_card_pairs()
