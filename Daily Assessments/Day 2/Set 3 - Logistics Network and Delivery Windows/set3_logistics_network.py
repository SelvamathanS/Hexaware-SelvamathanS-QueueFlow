import re
from collections import deque


class Node:
    def __init__(self, code):
        self.code = code
        self.left = None
        self.right = None


class BST:
    def __init__(self):
        self.root = None

    def insert(self, code):
        code = code.strip().upper()
        if self.root is None:
            self.root = Node(code)
            return
        cur = self.root
        while cur.code != code:
            if code < cur.code:
                if cur.left is None:
                    cur.left = Node(code)
                    return
                cur = cur.left
            else:
                if cur.right is None:
                    cur.right = Node(code)
                    return
                cur = cur.right

    def search(self, code):
        code = code.strip().upper()
        cur, steps = self.root, 0
        while cur is not None:
            steps += 1
            if code == cur.code:
                return True, steps
            cur = cur.left if code < cur.code else cur.right
        return False, steps

    def height(self, node="root"):
        # edge count: empty = -1, single node = 0
        if node == "root":
            node = self.root
        if node is None:
            return -1
        return 1 + max(self.height(node.left), self.height(node.right))


def task1_hub_bst():
    normal_order = ["HYD", "CCU", "AMD", "DEL", "BOM", "BLR", "MAA", "PNQ", "JAI", "LKO"]
    sorted_order = sorted(normal_order)
    for label, order in [("Normal", normal_order), ("Sorted", sorted_order)]:
        tree = BST()
        for code in order:
            tree.insert(code)
        h = tree.height()
        print(f"{label} order : {order}")
        print(f"  height={h} edges ({h + 1} nodes) | search('PNQ')={tree.search('PNQ')}, search('COK')={tree.search('COK')}")


def task2_tracking_lookup():
    # tuple format: (tracking_no, hub, timestamp)
    scans = [
        ("PKT-9001", "DEL", "2026-10-14 08:00"),
        ("PKT-9001", "JAI", "2026-10-14 11:30"),
        ("PKT-9001", "BOM", "2026-10-14 18:15"),
        ("PKT-9002", "BLR", "2026-10-14 09:10"),
        ("PKT-9002", "BLR", "2026-10-14 09:14"),
        ("PKT-9003", "HYD", "2026-10-14 10:00"),
        ("PKT-9003", "MAA", "2026-10-14 14:40"),
        ("PKT-9003", "MAA", "2026-10-14 14:45"),
        ("PKT-9004", "CCU", "2026-10-14 07:20"),
    ]
    tracking_map, hub_scans = {}, {}
    for trk, hub, ts in scans:
        tracking_map.setdefault(trk, []).append((hub, ts))
        hub_scans.setdefault((trk, hub.upper()), []).append(ts)
    print("Lookup 'PKT-9001':")
    for hub, ts in tracking_map["PKT-9001"]:
        print(f"  {ts} | {hub}")
    print("Duplicate same-hub scans:")
    for (trk, hub), times in hub_scans.items():
        if len(times) >= 2:
            print(f"  {trk} scanned {len(times)}x at {hub}: {times}")


def build_network():
    edges = [
        ("DEL", "JAI"), ("DEL", "LKO"), ("DEL", "AMD"), ("DEL", "CCU"),
        ("JAI", "AMD"), ("JAI", "BOM"), ("LKO", "CCU"), ("LKO", "HYD"),
        ("AMD", "BOM"), ("AMD", "PNQ"), ("BOM", "PNQ"), ("BOM", "HYD"),
        ("BOM", "BLR"), ("PNQ", "HYD"), ("PNQ", "BLR"), ("CCU", "HYD"),
        ("CCU", "MAA"), ("HYD", "MAA"), ("HYD", "BLR"), ("BLR", "MAA"),
    ]
    graph = {}
    for u, v in edges:
        graph.setdefault(u, []).append(v)
        graph.setdefault(v, []).append(u)
    for hub in graph:
        graph[hub].sort()
    return graph


def bfs_route(graph, start, goal):
    visited, parent, queue = {start}, {}, deque([start])
    while queue:
        cur = queue.popleft()
        if cur == goal:
            path = [goal]
            while path[-1] != start:
                path.append(parent[path[-1]])
            return path[::-1]
        for nxt in graph.get(cur, []):
            if nxt not in visited:
                visited.add(nxt)
                parent[nxt] = cur
                queue.append(nxt)
    return None


def dfs_reachable(graph, depot):
    visited, order = set(), []

    def dfs(u):
        visited.add(u)
        order.append(u)
        for v in graph.get(u, []):
            if v not in visited:
                dfs(v)

    dfs(depot)
    return order


def task3_hub_network():
    graph = build_network()
    print(f"Adjacency list ({len(graph)} hubs):")
    for hub in sorted(graph):
        print(f"  {hub} -> {graph[hub]}")
    print("\nBFS fewest-hop routes:")
    for start, goal in [("DEL", "MAA"), ("AMD", "CCU"), ("JAI", "MAA")]:
        path = bfs_route(graph, start, goal)
        print(f"  {start} -> {goal}: {' -> '.join(path)} ({len(path) - 1} hops)")
    reachable = dfs_reachable(graph, "DEL")
    print(f"\nDFS reachable from DEL ({len(reachable)}/{len(graph)} hubs):\n  {' -> '.join(reachable)}")


def task4_parcel_window():
    counts = [420, 310, 260, 240, 380, 520, 690, 810, 920, 870, 760, 740, 790, 850, 980, 1120, 1290, 1340, 1180, 960, 780, 650, 540, 470]
    win = 4
    cur_sum = best_sum = sum(counts[:win])
    best_start = 0
    for i in range(win, len(counts)):
        cur_sum += counts[i] - counts[i - win]
        if cur_sum > best_sum:
            best_sum, best_start = cur_sum, i - win + 1
    end = best_start + win
    print(f"Hourly counts : {counts}")
    print(f"Peak window   : {best_start:02d}:00 to {end:02d}:00 -> {counts[best_start:end]}")
    print(f"Total parcels : {best_sum:,} | Average: {best_sum / win:,.2f}/hr")


def is_route_palindrome(route):
    tokens = [tok.upper() for tok in re.findall(r"[A-Za-z0-9]+", route)]
    left, right = 0, len(tokens) - 1
    while left < right:
        if tokens[left] != tokens[right]:
            return False, tokens
        left += 1
        right -= 1
    return True, tokens


def task5_route_palindrome():
    routes = ["DEL -> BOM -> HYD -> BOM -> DEL", "del / bom - hyD | BOM, del", "DEL -> BOM -> MAA -> DEL", "BLR -> MAA -> BLR", "DEL", ""]
    for route in routes:
        ok, tokens = is_route_palindrome(route)
        print(f"  {route!r:35s} -> {tokens} | palindrome={ok}")


print("Day 2 - Set 3: Logistics Network and Delivery Windows")
print("\n--- Task 1: Hub Code BST & Height ---")
task1_hub_bst()
print("\n--- Task 2: Parcel Tracking & Duplicate Scans ---")
task2_tracking_lookup()
print("\n--- Task 3: 10-Hub Network (BFS & DFS) ---")
task3_hub_network()
print("\n--- Task 4: Peak 4-Hour Parcel Window ---")
task4_parcel_window()
print("\n--- Task 5: Delivery Route Palindrome ---")
task5_route_palindrome()
