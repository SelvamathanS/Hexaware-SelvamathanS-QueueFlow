"""
Day 2 - Set 3: Logistics Network and Delivery Windows
Mavericks Segue 2026 | Python Track (Standard Library Only)

Tasks:
1. Store hub codes in a BST (insert, search); compute tree height for a given
   insertion order and demonstrate the effect of sorted input (skewed tree).
2. Build a parcel tracking number lookup with a hash map; detect and report
   parcels scanned twice (or more) at the same hub.
3. Represent 10 hubs and direct routes as an adjacency list; find fewest-hop
   route between two hubs (BFS) and list all hubs reachable from the central
   depot (DFS).
4. Given hourly parcel counts (24 hours), find the 4-hour window with the
   highest average using a sliding window.
5. Use two pointers to check whether a delivery route description is a
   palindrome of hub codes, ignoring case and separators.
"""

from __future__ import annotations

import re
import sys
from collections import deque
from dataclasses import dataclass
from typing import Dict, List, Optional, Tuple


# ---------------------------------------------------------------------------
# Task 1: Hub Code BST + Height Analysis (Normal vs Sorted Input)
# ---------------------------------------------------------------------------
class HubNode:
    __slots__ = ("code", "left", "right")

    def __init__(self, code: str) -> None:
        self.code = code
        self.left: Optional["HubNode"] = None
        self.right: Optional["HubNode"] = None


class HubBST:
    def __init__(self) -> None:
        self.root: Optional[HubNode] = None

    def insert(self, code: str) -> None:
        code = code.strip().upper()
        if self.root is None:
            self.root = HubNode(code)
            return
        cur = self.root
        while True:
            if code < cur.code:
                if cur.left is None:
                    cur.left = HubNode(code)
                    return
                cur = cur.left
            elif code > cur.code:
                if cur.right is None:
                    cur.right = HubNode(code)
                    return
                cur = cur.right
            else:
                return

    def search(self, code: str) -> Tuple[bool, int]:
        """Return (found, nodes_visited)."""
        code = code.strip().upper()
        cur = self.root
        steps = 0
        while cur is not None:
            steps += 1
            if code == cur.code:
                return True, steps
            cur = cur.left if code < cur.code else cur.right
        return False, steps

    def height(self) -> int:
        """Edge-based height: empty = -1, single node = 0."""
        def _h(node: Optional[HubNode]) -> int:
            if node is None:
                return -1
            return 1 + max(_h(node.left), _h(node.right))

        return _h(self.root)


def run_task_1() -> None:
    print("=" * 72)
    print("TASK 1: Hub Code BST (Insert, Search, Height & Sorted-Input Skew)")
    print("=" * 72)

    balanced_order = ["HYD", "CCU", "AMD", "DEL", "BOM", "BLR", "MAA", "PNQ", "JAI", "LKO"]
    sorted_order = sorted(balanced_order)

    bst_bal = HubBST()
    for code in balanced_order:
        bst_bal.insert(code)

    bst_skew = HubBST()
    for code in sorted_order:
        bst_skew.insert(code)

    print(f"Balanced insertion order : {balanced_order}")
    print(f"  Tree height (edges)    : {bst_bal.height()} (node-count height = {bst_bal.height() + 1})")
    print(f"  search('PNQ')          : {bst_bal.search('PNQ')} (found, steps)")
    print(f"  search('COK')          : {bst_bal.search('COK')} (found, steps)")

    print(f"\nSorted insertion order   : {sorted_order}")
    print(f"  Tree height (edges)    : {bst_skew.height()} (degenerate chain, n - 1 = {len(sorted_order) - 1})")
    print(f"  search('PNQ')          : {bst_skew.search('PNQ')} (found, steps)")
    print(f"  search('COK')          : {bst_skew.search('COK')} (found, steps)")


# ---------------------------------------------------------------------------
# Task 2: Parcel Tracking Hash Map & Duplicate Same-Hub Scan Check
# ---------------------------------------------------------------------------
@dataclass(frozen=True)
class ScanEvent:
    tracking_no: str
    hub: str
    timestamp: str


def build_tracking_index_and_check_dups(events: List[ScanEvent]) -> Tuple[Dict[str, List[ScanEvent]], List[Tuple[str, str, List[str]]]]:
    """
    Returns:
      - tracking_map: tracking_no -> ordered list of ScanEvents (O(1) parcel lookup)
      - duplicate_scans: list of (tracking_no, hub, timestamps) where count >= 2
    """
    tracking_map: Dict[str, List[ScanEvent]] = {}
    hub_scans: Dict[Tuple[str, str], List[str]] = {}

    for ev in events:
        tracking_map.setdefault(ev.tracking_no, []).append(ev)
        key = (ev.tracking_no, ev.hub.upper())
        hub_scans.setdefault(key, []).append(ev.timestamp)

    duplicates = [
        (trk, hub, times)
        for (trk, hub), times in hub_scans.items()
        if len(times) >= 2
    ]
    return tracking_map, duplicates


def run_task_2() -> None:
    print("\n" + "=" * 72)
    print("TASK 2: Parcel Tracking Lookup & Duplicate Same-Hub Scan Detection")
    print("=" * 72)

    scans = [
        ScanEvent("PKT-9001", "DEL", "2026-10-14 08:00"),
        ScanEvent("PKT-9001", "JAI", "2026-10-14 11:30"),
        ScanEvent("PKT-9001", "BOM", "2026-10-14 18:15"),  # Normal transit -> OK
        ScanEvent("PKT-9002", "BLR", "2026-10-14 09:10"),
        ScanEvent("PKT-9002", "BLR", "2026-10-14 09:14"),  # Duplicate at BLR!
        ScanEvent("PKT-9003", "HYD", "2026-10-14 10:00"),
        ScanEvent("PKT-9003", "MAA", "2026-10-14 14:40"),
        ScanEvent("PKT-9003", "MAA", "2026-10-14 14:45"),  # Duplicate at MAA!
        ScanEvent("PKT-9004", "CCU", "2026-10-14 07:20"),
    ]
    tmap, dups = build_tracking_index_and_check_dups(scans)

    print("Sample O(1) tracking lookup for 'PKT-9001':")
    for ev in tmap["PKT-9001"]:
        print(f"  {ev.timestamp} | Hub={ev.hub}")

    print(f"\nDuplicate same-hub scans detected: {len(dups)}")
    for trk, hub, times in dups:
        print(f"  ALERT: {trk} scanned {len(times)}x at hub {hub} -> {times}")


# ---------------------------------------------------------------------------
# Task 3: 10-Hub Network Adjacency List (BFS Fewest Hops & DFS Reachability)
# ---------------------------------------------------------------------------
def build_hub_network() -> Dict[str, List[str]]:
    """Undirected network of 10 Indian courier hubs represented as adjacency list."""
    edges = [
        ("DEL", "JAI"), ("DEL", "LKO"), ("DEL", "AMD"), ("DEL", "CCU"),
        ("JAI", "AMD"), ("JAI", "BOM"),
        ("LKO", "CCU"), ("LKO", "HYD"),
        ("AMD", "BOM"), ("AMD", "PNQ"),
        ("BOM", "PNQ"), ("BOM", "HYD"), ("BOM", "BLR"),
        ("PNQ", "HYD"), ("PNQ", "BLR"),
        ("CCU", "HYD"), ("CCU", "MAA"),
        ("HYD", "MAA"), ("HYD", "BLR"),
        ("BLR", "MAA"),
    ]
    adj: Dict[str, List[str]] = {}
    for u, v in edges:
        adj.setdefault(u, []).append(v)
        adj.setdefault(v, []).append(u)
    for hub in adj:
        adj[hub].sort()
    return adj


def bfs_fewest_hops(adj: Dict[str, List[str]], start: str, goal: str) -> Optional[List[str]]:
    if start not in adj or goal not in adj:
        return None
    if start == goal:
        return [start]
    visited = {start}
    parent: Dict[str, str] = {}
    queue = deque([start])

    while queue:
        u = queue.popleft()
        for v in adj[u]:
            if v not in visited:
                visited.add(v)
                parent[v] = u
                if v == goal:
                    path = [goal]
                    while path[-1] != start:
                        path.append(parent[path[-1]])
                    path.reverse()
                    return path
                queue.append(v)
    return None


def dfs_reachable(adj: Dict[str, List[str]], depot: str) -> List[str]:
    visited = set()
    order: List[str] = []

    def _dfs(u: str) -> None:
        visited.add(u)
        order.append(u)
        for v in adj.get(u, []):
            if v not in visited:
                _dfs(v)

    if depot in adj:
        _dfs(depot)
    return order


def run_task_3() -> None:
    print("\n" + "=" * 72)
    print("TASK 3: 10-Hub Network (Adjacency List, BFS Fewest Hops, DFS Reachable)")
    print("=" * 72)
    adj = build_hub_network()
    print(f"Adjacency list ({len(adj)} hubs):")
    for hub in sorted(adj):
        print(f"  {hub} -> {adj[hub]}")

    route_queries = [("DEL", "MAA"), ("AMD", "CCU"), ("JAI", "MAA")]
    print("\nBFS fewest-hop routes:")
    for src, dst in route_queries:
        path = bfs_fewest_hops(adj, src, dst)
        hops = len(path) - 1 if path else -1
        print(f"  {src} -> {dst}: {' -> '.join(path)} ({hops} hops)")

    depot = "DEL"
    reachable = dfs_reachable(adj, depot)
    print(f"\nDFS traversal order from central depot '{depot}' ({len(reachable)}/{len(adj)} hubs reachable):")
    print(f"  {' -> '.join(reachable)}")


# ---------------------------------------------------------------------------
# Task 4: 4-Hour Window with Highest Average Parcel Count (Sliding Window)
# ---------------------------------------------------------------------------
def best_4hr_window(hourly_counts: List[int], k: int = 4) -> Tuple[int, int, int, float]:
    """Return (start_hour, end_hour_exclusive, max_sum, max_avg)."""
    cur_sum = sum(hourly_counts[:k])
    best_sum = cur_sum
    best_start = 0
    for r in range(k, len(hourly_counts)):
        cur_sum += hourly_counts[r] - hourly_counts[r - k]
        if cur_sum > best_sum:
            best_sum = cur_sum
            best_start = r - k + 1
    return best_start, best_start + k, best_sum, best_sum / k


def run_task_4() -> None:
    print("\n" + "=" * 72)
    print("TASK 4: Peak 4-Hour Parcel Sorting Window (Sliding Window)")
    print("=" * 72)
    hourly_parcels = [
        420, 310, 260, 240, 380, 520,   # 00-05
        690, 810, 920, 870, 760, 740,   # 06-11
        790, 850, 980, 1120, 1290, 1340,# 12-17
        1180, 960, 780, 650, 540, 470,  # 18-23
    ]
    s, e, total, avg = best_4hr_window(hourly_parcels, k=4)
    bf_max = max(sum(hourly_parcels[i : i + 4]) for i in range(len(hourly_parcels) - 3))
    print(f"Hourly parcel counts (24h): {hourly_parcels}")
    print(f"Peak 4-hour window        : {s:02d}:00 to {e:02d}:00")
    print(f"Counts in window          : {hourly_parcels[s:e]}")
    print(f"Total parcels             : {total:,}")
    print(f"Highest 4-hr average      : {avg:,.2f} parcels/hour")
    print(f"Matches brute-force       : {total == bf_max}")


# ---------------------------------------------------------------------------
# Task 5: Two-Pointer Route Palindrome Check (Hub Codes, Case & Sep Insensitive)
# ---------------------------------------------------------------------------
def is_route_palindrome(route_desc: str) -> Tuple[bool, List[str]]:
    """
    Tokenize hub codes (ignoring separators like ->, /, -, |, commas, spaces)
    and normalize case; compare symmetrically with two pointers in O(n).
    """
    tokens = [tok.upper() for tok in re.findall(r"[A-Za-z0-9]+", route_desc)]
    left, right = 0, len(tokens) - 1
    while left < right:
        if tokens[left] != tokens[right]:
            return False, tokens
        left += 1
        right -= 1
    return True, tokens


def run_task_5() -> None:
    print("\n" + "=" * 72)
    print("TASK 5: Two-Pointer Delivery Route Palindrome Check (Hub Codes)")
    print("=" * 72)
    test_routes = [
        "DEL -> BOM -> HYD -> BOM -> DEL",
        "del / bom - hyD | BOM, del",
        "DEL -> BOM -> MAA -> DEL",
        "BLR -> MAA -> BLR",
        "DEL",
        "",
    ]
    for route in test_routes:
        is_pal, tokens = is_route_palindrome(route)
        print(f"  {route!r:35s} -> tokens={tokens} | palindrome={is_pal}")


def main() -> None:
    print("DAY 2 - SET 3: LOGISTICS NETWORK AND DELIVERY WINDOWS")
    print(f"Python {sys.version.split()[0]}\n")
    run_task_1()
    run_task_2()
    run_task_3()
    run_task_4()
    run_task_5()


if __name__ == "__main__":
    main()
