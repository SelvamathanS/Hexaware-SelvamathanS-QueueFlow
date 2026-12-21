import re
from collections import deque


class Node:
    def __init__(self, claim_id):
        self.claim_id = claim_id
        self.left = None
        self.right = None


class BST:
    def __init__(self):
        self.root = None

    def insert(self, claim_id):
        if self.root is None:
            self.root = Node(claim_id)
            return
        cur = self.root
        while cur.claim_id != claim_id:
            if claim_id < cur.claim_id:
                if cur.left is None:
                    cur.left = Node(claim_id)
                    return
                cur = cur.left
            else:
                if cur.right is None:
                    cur.right = Node(claim_id)
                    return
                cur = cur.right

    def search(self, claim_id):
        cur = self.root
        while cur is not None:
            if claim_id == cur.claim_id:
                return True
            cur = cur.left if claim_id < cur.claim_id else cur.right
        return False

    def traverse(self, mode):
        out = []

        def walk(node):
            if node is None:
                return
            if mode == "pre":
                out.append(node.claim_id)
            walk(node.left)
            if mode == "in":
                out.append(node.claim_id)
            walk(node.right)
            if mode == "post":
                out.append(node.claim_id)

        walk(self.root)
        return out


def task1_claim_bst():
    empty = BST()
    print(f"Empty BST -> inorder={empty.traverse('in')}, search('CLM-000')={empty.search('CLM-000')}")
    claim_ids = ["CLM-500", "CLM-250", "CLM-750", "CLM-120", "CLM-380", "CLM-620", "CLM-890", "CLM-250"]
    tree = BST()
    for cid in claim_ids:
        tree.insert(cid)
    in_list = tree.traverse("in")
    print(f"Inserted  : {claim_ids}")
    print(f"Inorder   : {in_list} (sorted={in_list == sorted(set(claim_ids))})")
    print(f"Preorder  : {tree.traverse('pre')}")
    print(f"Postorder : {tree.traverse('post')}")
    for target in ["CLM-380", "CLM-890", "CLM-999"]:
        print(f"Search '{target}': {tree.search(target)}")


def normalize_key(policy_no, incident_date):
    return (re.sub(r"\s+", "", policy_no).upper(), re.sub(r"\s+", "", incident_date).upper())


def find_duplicates(claims):
    seen, duplicates = {}, []
    for claim in claims:
        key = normalize_key(claim[1], claim[2])
        if key in seen:
            orig = seen[key]
            kind = "EXACT" if orig[1] == claim[1] and orig[2] == claim[2] else "NEAR-DUPLICATE"
            duplicates.append((orig, claim, kind))
        else:
            seen[key] = claim
    return duplicates


def task2_duplicates():
    print(f"Empty input  : {len(find_duplicates([]))} duplicates")
    print(f"Single claim : {len(find_duplicates([('C1', 'POL-1', '2026-10-01', 5000)]))} duplicates")
    # tuple format: (claim_id, policy_no, incident_date, amount)
    claims = [
        ("CLM-01", "POL-1001", "2026-10-05", 15000),
        ("CLM-02", "POL-1001", "2026-10-05", 15000),
        ("CLM-03", "  pol-1001  ", "2026-10-05", 15200),
        ("CLM-04", "POL - 1002", "2026-10-08", 8000),
        ("CLM-05", "pol-1002", "2026 - 10 - 08", 8000),
        ("CLM-06", "POL-1001", "2026-10-09", 4000),
        ("CLM-07", "POL-1003", "2026-10-05", 12000),
    ]
    dups = find_duplicates(claims)
    print(f"Mixed batch ({len(claims)} claims): {len(dups)} duplicate(s) found")
    for orig, dup, kind in dups:
        print(f"  [{kind}] {dup[0]} ({dup[1]!r}, {dup[2]!r}) matches {orig[0]} ({orig[1]!r}, {orig[2]!r})")


def bfs_shortest_path(graph, start, goal):
    if start not in graph or goal not in graph:
        return None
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


def dfs_find_cycle(graph):
    state, path = {n: 0 for n in graph}, []  # 0=new, 1=visiting, 2=done

    def dfs(u):
        state[u] = 1
        path.append(u)
        for v in graph.get(u, []):
            if state.get(v, 0) == 1:
                return path[path.index(v):] + [v]
            if state.get(v, 0) == 0:
                cyc = dfs(v)
                if cyc:
                    return cyc
        path.pop()
        state[u] = 2
        return None

    for node in graph:
        if state[node] == 0:
            cyc = dfs(node)
            if cyc:
                return cyc
    return None


def task3_workflow_graph():
    graph = {
        "registration": ["assessment", "fast_track"],
        "fast_track": ["settlement"],
        "assessment": ["surveyor", "fraud_review"],
        "surveyor": ["settlement"],
        "fraud_review": ["manual_audit", "surveyor"],
        "manual_audit": ["settlement"],
        "settlement": [],
    }
    print("Approval workflow graph:")
    for stage, nxt in graph.items():
        print(f"  {stage:13s} -> {nxt}")
    for start, goal in [("registration", "settlement"), ("assessment", "settlement"), ("settlement", "registration")]:
        path = bfs_shortest_path(graph, start, goal)
        print(f"BFS {start} -> {goal}: {path} (hops={len(path) - 1 if path else 'unreachable'})")
    print(f"DFS loop check (original): {dfs_find_cycle(graph)}")
    cyclic = {k: list(v) for k, v in graph.items()}
    cyclic["surveyor"].append("assessment")
    print(f"DFS loop check (with surveyor -> assessment): {' -> '.join(dfs_find_cycle(cyclic))}")


def longest_spike(daily_claims, threshold=100):
    left = best_len = 0
    best_start = best_end = -1
    for right, count in enumerate(daily_claims):
        if count <= threshold:
            left = right + 1
        elif right - left + 1 > best_len:
            best_len, best_start, best_end = right - left + 1, left, right
    return best_len, best_start, best_end


def task4_claim_spikes():
    cases = [
        ("Post-storm data", [80, 110, 145, 100, 120, 160, 210, 180, 95, 130, 140]),
        ("Empty input", []),
        ("Boundary 100 only", [40, 100, 99, 100, 12]),
        ("All above 100", [101, 150, 200, 125]),
    ]
    for label, data in cases:
        length, s, e = longest_spike(data, 100)
        print(f"  {label:18s}: len={length}, range=({s}..{e}), window={data[s:e + 1] if length else []}")


def merge_claims(north, south):
    i = j = 0
    merged = []
    while i < len(north) and j < len(south):
        if north[i] <= south[j]:
            merged.append(north[i])
            i += 1
        else:
            merged.append(south[j])
            j += 1
    return merged + north[i:] + south[j:]


def task5_merge_lists():
    cases = [
        ("With duplicate", ["CLM-101", "CLM-105", "CLM-108", "CLM-120"], ["CLM-102", "CLM-105", "CLM-115", "CLM-130"]),
        ("One empty", [], ["CLM-201", "CLM-204"]),
        ("Both empty", [], []),
    ]
    for label, north, south in cases:
        res = merge_claims(north, south)
        print(f"  {label:15s}: {res} (matches sorted={res == sorted(north + south)})")


print("Day 2 - Set 2: Insurance Claims Processing")
print("\n--- Task 1: Claim ID BST ---")
task1_claim_bst()
print("\n--- Task 2: Duplicate & Near-Duplicate Claims ---")
task2_duplicates()
print("\n--- Task 3: Approval Stages Graph (BFS & DFS) ---")
task3_workflow_graph()
print("\n--- Task 4: Longest Run of Days with Claims > 100 ---")
task4_claim_spikes()
print("\n--- Task 5: Merge Two Sorted Claim Lists ---")
task5_merge_lists()
