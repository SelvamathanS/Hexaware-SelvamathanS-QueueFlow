"""
Day 2 - Set 2: Insurance Claims Processing
Mavericks Segue 2026 | Python Track (Standard Library Only)

Tasks:
1. Create a BST of claim IDs with insert and search; show inorder, preorder,
   and postorder traversals and explain which gives sorted order.
2. Use hashing to detect duplicate or near-duplicate claims (same policy number
   and incident date, differing only in letter case or spacing).
3. Model claim approval stages as a directed graph; find shortest path between
   two stages using BFS, and detect loops using DFS.
4. Find the longest run of consecutive days on which claims exceeded 100 using
   a sliding window.
5. Using two pointers, merge two sorted claim lists (from two regional offices)
   into a single sorted list without extra sorting.
"""

from __future__ import annotations

import re
import sys
from collections import deque
from dataclasses import dataclass
from typing import Dict, List, Optional, Tuple


# ---------------------------------------------------------------------------
# Task 1: BST of Claim IDs (Insert, Search, Traversals)
# ---------------------------------------------------------------------------
class ClaimNode:
    __slots__ = ("claim_id", "left", "right")

    def __init__(self, claim_id: str) -> None:
        self.claim_id = claim_id
        self.left: Optional["ClaimNode"] = None
        self.right: Optional["ClaimNode"] = None


class ClaimBST:
    def __init__(self) -> None:
        self.root: Optional[ClaimNode] = None

    def insert(self, claim_id: str) -> None:
        if self.root is None:
            self.root = ClaimNode(claim_id)
            return
        cur = self.root
        while True:
            if claim_id < cur.claim_id:
                if cur.left is None:
                    cur.left = ClaimNode(claim_id)
                    return
                cur = cur.left
            elif claim_id > cur.claim_id:
                if cur.right is None:
                    cur.right = ClaimNode(claim_id)
                    return
                cur = cur.right
            else:
                return  # Duplicate ignored

    def search(self, claim_id: str) -> bool:
        cur = self.root
        while cur is not None:
            if claim_id == cur.claim_id:
                return True
            cur = cur.left if claim_id < cur.claim_id else cur.right
        return False

    def inorder(self) -> List[str]:
        res: List[str] = []

        def _walk(n: Optional[ClaimNode]) -> None:
            if n:
                _walk(n.left)
                res.append(n.claim_id)
                _walk(n.right)

        _walk(self.root)
        return res

    def preorder(self) -> List[str]:
        res: List[str] = []

        def _walk(n: Optional[ClaimNode]) -> None:
            if n:
                res.append(n.claim_id)
                _walk(n.left)
                _walk(n.right)

        _walk(self.root)
        return res

    def postorder(self) -> List[str]:
        res: List[str] = []

        def _walk(n: Optional[ClaimNode]) -> None:
            if n:
                _walk(n.left)
                _walk(n.right)
                res.append(n.claim_id)

        _walk(self.root)
        return res


def run_task_1() -> None:
    print("=" * 72)
    print("TASK 1: BST of Claim IDs (Insert, Search, 3 Traversals)")
    print("=" * 72)

    # Edge case: empty BST
    empty_bst = ClaimBST()
    assert empty_bst.inorder() == [] and not empty_bst.search("CLM-000")
    print("Empty BST test passed: inorder=[], search('CLM-000')=False")

    claim_ids = ["CLM-500", "CLM-250", "CLM-750", "CLM-120", "CLM-380", "CLM-620", "CLM-890", "CLM-250"]
    bst = ClaimBST()
    for cid in claim_ids:
        bst.insert(cid)

    print(f"Inserted (includes duplicate CLM-250): {claim_ids}")
    print("  Inorder   (SORTED ascending) :", bst.inorder())
    print("  Preorder  (root-left-right)  :", bst.preorder())
    print("  Postorder (left-right-root)  :", bst.postorder())
    for q in ["CLM-380", "CLM-890", "CLM-999"]:
        print(f"  search('{q}') -> {bst.search(q)}")


# ---------------------------------------------------------------------------
# Task 2: Duplicate & Near-Duplicate Claim Detection via Hashing
# ---------------------------------------------------------------------------
@dataclass(frozen=True)
class ClaimRecord:
    claim_id: str
    policy_no: str
    incident_date: str
    amount: float


def normalize_claim_key(policy_no: str, incident_date: str) -> Tuple[str, str]:
    """
    Canonicalize policy number & date so case/spacing differences collapse:
      '  pol - 1001 ' -> 'POL-1001'
      '2026 - 10 - 05' -> '2026-10-05'
    """
    norm_policy = re.sub(r"\s+", "", policy_no).upper()
    norm_date = re.sub(r"\s+", "", incident_date).upper()
    return (norm_policy, norm_date)


def detect_duplicate_claims(claims: List[ClaimRecord]) -> List[Tuple[ClaimRecord, ClaimRecord, str]]:
    """
    Hash map keyed by canonical (policy_no, incident_date).
    Returns list of (original_claim, duplicate_claim, match_type).
    """
    seen: Dict[Tuple[str, str], ClaimRecord] = {}
    duplicates: List[Tuple[ClaimRecord, ClaimRecord, str]] = []
    for claim in claims:
        key = normalize_claim_key(claim.policy_no, claim.incident_date)
        if key in seen:
            orig = seen[key]
            exact = (orig.policy_no == claim.policy_no and orig.incident_date == claim.incident_date)
            kind = "EXACT DUPLICATE" if exact else "NEAR-DUPLICATE (case/spacing)"
            duplicates.append((orig, claim, kind))
        else:
            seen[key] = claim
    return duplicates


def run_task_2() -> None:
    print("\n" + "=" * 72)
    print("TASK 2: Duplicate / Near-Duplicate Claim Detection (Hashing)")
    print("=" * 72)

    # Edge case 1: empty input
    assert detect_duplicate_claims([]) == []
    print("Test 1 (empty input)      : passed (0 duplicates)")

    # Edge case 2: single claim
    assert detect_duplicate_claims([ClaimRecord("C1", "POL-1", "2026-10-01", 5000)]) == []
    print("Test 2 (single claim)     : passed (0 duplicates)")

    # Mixed exact + near-duplicates + unique claims
    claims = [
        ClaimRecord("CLM-01", "POL-1001", "2026-10-05", 15000.0),
        ClaimRecord("CLM-02", "POL-1001", "2026-10-05", 15000.0),       # exact duplicate
        ClaimRecord("CLM-03", "  pol-1001  ", "2026-10-05", 15200.0),   # near-dup (case & leading/trailing spaces)
        ClaimRecord("CLM-04", "POL - 1002", "2026-10-08", 8000.0),
        ClaimRecord("CLM-05", "pol-1002", "2026 - 10 - 08", 8000.0),    # near-dup (internal spacing + case)
        ClaimRecord("CLM-06", "POL-1001", "2026-10-09", 4000.0),        # same policy, different date -> OK
        ClaimRecord("CLM-07", "POL-1003", "2026-10-05", 12000.0),       # different policy, same date -> OK
    ]
    dups = detect_duplicate_claims(claims)
    print(f"Test 3 (mixed {len(claims)} claims)  : flagged {len(dups)} duplicate(s)")
    for orig, dup, kind in dups:
        print(
            f"  [{kind}] {dup.claim_id} ('{dup.policy_no}', '{dup.incident_date}') "
            f"matches {orig.claim_id} ('{orig.policy_no}', '{orig.incident_date}')"
        )


# ---------------------------------------------------------------------------
# Task 3: Claim Approval Stage Graph (BFS Shortest Path & DFS Cycle Detection)
# ---------------------------------------------------------------------------
def bfs_shortest_path(graph: Dict[str, List[str]], start: str, goal: str) -> Optional[List[str]]:
    if start not in graph or goal not in graph:
        return None
    if start == goal:
        return [start]
    visited = {start}
    parent: Dict[str, str] = {}
    queue = deque([start])

    while queue:
        u = queue.popleft()
        for v in graph.get(u, []):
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


def dfs_find_cycle(graph: Dict[str, List[str]]) -> Optional[List[str]]:
    """3-color DFS returns the first directed cycle found, or None if acyclic."""
    color: Dict[str, int] = {node: 0 for node in graph}
    path_stack: List[str] = []

    def _dfs(u: str) -> Optional[List[str]]:
        color[u] = 1
        path_stack.append(u)
        for v in graph.get(u, []):
            if color.get(v, 0) == 1:
                idx = path_stack.index(v)
                return path_stack[idx:] + [v]
            if color.get(v, 0) == 0:
                res = _dfs(v)
                if res is not None:
                    return res
        path_stack.pop()
        color[u] = 2
        return None

    for node in graph:
        if color[node] == 0:
            cyc = _dfs(node)
            if cyc is not None:
                return cyc
    return None


def run_task_3() -> None:
    print("\n" + "=" * 72)
    print("TASK 3: Claim Approval Stages (BFS Shortest Path & DFS Loop Detection)")
    print("=" * 72)

    dag = {
        "registration": ["assessment", "fast_track"],
        "fast_track": ["settlement"],
        "assessment": ["surveyor", "fraud_review"],
        "surveyor": ["settlement"],
        "fraud_review": ["manual_audit", "surveyor"],
        "manual_audit": ["settlement"],
        "settlement": [],
    }
    print("Acyclic Approval Workflow Graph:")
    for k, v in dag.items():
        print(f"  {k:13s} -> {v}")

    for src, dst in [("registration", "settlement"), ("assessment", "settlement"), ("settlement", "registration")]:
        sp = bfs_shortest_path(dag, src, dst)
        print(f"  BFS shortest({src} -> {dst}): {sp} (hops={len(sp) - 1 if sp else 'unreachable'})")
    print(f"  DFS cycle check on DAG: {dfs_find_cycle(dag)}")

    # Graph with a rework loop: surveyor sends claim back to assessment
    cyclic_graph = {k: list(v) for k, v in dag.items()}
    cyclic_graph["surveyor"].append("assessment")
    cyc = dfs_find_cycle(cyclic_graph)
    print(f"\nCyclic Workflow Check (added surveyor -> assessment):")
    print(f"  DFS detected loop: {' -> '.join(cyc) if cyc else None}")


# ---------------------------------------------------------------------------
# Task 4: Longest Consecutive Days with Claims > 100 (Sliding Window)
# ---------------------------------------------------------------------------
def longest_spike_streak(daily_claims: List[int], threshold: int = 100) -> Tuple[int, int, int]:
    """
    Return (max_length, start_index, end_index_inclusive).
    If no day exceeds threshold, return (0, -1, -1).
    """
    left = 0
    best_len = 0
    best_range = (-1, -1)

    for right, count in enumerate(daily_claims):
        if count <= threshold:
            left = right + 1
            continue
        cur_len = right - left + 1
        if cur_len > best_len:
            best_len = cur_len
            best_range = (left, right)
    return best_len, best_range[0], best_range[1]


def run_task_4() -> None:
    print("\n" + "=" * 72)
    print("TASK 4: Longest Consecutive Run of Days with Claims > 100 (Sliding Window)")
    print("=" * 72)

    test_cases = [
        ("Normal post-storm data", [80, 110, 145, 100, 120, 160, 210, 180, 95, 130, 140]),
        ("Empty input", []),
        ("None exceed 100 (incl. 100 boundary)", [40, 100, 99, 100, 12]),
        ("All exceed 100", [101, 150, 200, 125]),
    ]
    for label, data in test_cases:
        length, s, e = longest_spike_streak(data, threshold=100)
        window = data[s : e + 1] if length > 0 else []
        print(f"  [{label}]")
        print(f"    data={data}")
        print(f"    longest_run={length}, day_indices=({s}..{e}), values={window}")


# ---------------------------------------------------------------------------
# Task 5: Two-Pointer Merge of Two Sorted Claim Lists
# ---------------------------------------------------------------------------
def merge_sorted_claims(north: List[str], south: List[str]) -> List[str]:
    """Merge two ascending claim ID lists in O(n + m) using two pointers."""
    i = j = 0
    merged: List[str] = []
    while i < len(north) and j < len(south):
        if north[i] <= south[j]:
            merged.append(north[i])
            i += 1
        else:
            merged.append(south[j])
            j += 1
    merged.extend(north[i:])
    merged.extend(south[j:])
    return merged


def run_task_5() -> None:
    print("\n" + "=" * 72)
    print("TASK 5: Two-Pointer Merge of Two Sorted Regional Claim Lists")
    print("=" * 72)

    cases = [
        ("Normal interleaved + duplicate", ["CLM-101", "CLM-105", "CLM-108", "CLM-120"], ["CLM-102", "CLM-105", "CLM-115", "CLM-130"]),
        ("One empty list", [], ["CLM-201", "CLM-204"]),
        ("Both empty lists", [], []),
    ]
    for label, a, b in cases:
        res = merge_sorted_claims(a, b)
        assert res == sorted(a + b)
        print(f"  [{label}]")
        print(f"    North  : {a}")
        print(f"    South  : {b}")
        print(f"    Merged : {res}")


def main() -> None:
    print("DAY 2 - SET 2: INSURANCE CLAIMS PROCESSING")
    print(f"Python {sys.version.split()[0]}\n")
    run_task_1()
    run_task_2()
    run_task_3()
    run_task_4()
    run_task_5()


if __name__ == "__main__":
    main()
