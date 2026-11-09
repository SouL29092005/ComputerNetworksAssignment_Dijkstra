"""
Python Network Routing & Dijkstra Diagram Generator
Matches MATLAB canonical topology and generates publication-quality diagrams.
"""

import subprocess
import sys
import os

# Define canonical edges for the 10-node network
MST_EDGES = [
    (1, 3, 12),
    (1, 6, 5),
    (2, 8, 14),
    (4, 6, 2),
    (4, 9, 12),
    (5, 7, 8),
    (6, 7, 4),
    (7, 10, 16),
    (8, 10, 4)
]

EXTRA_15 = [
    (7, 9, 15),
    (3, 10, 7),
    (3, 6, 7),
    (2, 6, 14),
    (5, 10, 5)
]

EXTRA_20 = [
    (1, 4, 6),
    (6, 8, 15),
    (1, 8, 13),
    (2, 7, 9)
]

def dijkstra(n, edges, source=1, target=10):
    cost = {i: {} for i in range(1, n + 1)}
    for u, v, w in edges:
        cost[u][v] = w
        cost[v][u] = w

    dist = {i: float('inf') for i in range(1, n + 1)}
    dist[source] = 0
    visited = set()
    parent = {i: None for i in range(1, n + 1)}

    while len(visited) < n:
        candidates = [(dist[i], i) for i in range(1, n + 1) if i not in visited]
        min_d, u = min(candidates)
        if min_d == float('inf'):
            break
        visited.add(u)
        for v, w in cost[u].items():
            if v not in visited:
                if dist[u] + w < dist[v]:
                    dist[v] = dist[u] + w
                    parent[v] = u

    curr = target
    path = []
    while curr is not None:
        path.append(curr)
        curr = parent[curr]
    path.reverse()
    return dist[target], path

def generate_all_diagrams():
    script_dir = os.path.dirname(os.path.abspath(__file__))
    ps_script = os.path.join(script_dir, "render_diagrams.ps1")
    
    print("[INFO] Invoking diagram renderer...")
    try:
        res = subprocess.run(["powershell", "-ExecutionPolicy", "Bypass", "-File", ps_script],
                             cwd=script_dir, capture_output=True, text=True)
        print(res.stdout)
        if res.returncode == 0:
            print("[SUCCESS] All 3 PNG diagrams generated successfully.")
        else:
            print(f"[ERROR] Renderer failed: {res.stderr}")
    except Exception as e:
        print(f"[ERROR] Could not run PowerShell renderer: {e}")

if __name__ == "__main__":
    cost_10, path_10 = dijkstra(10, MST_EDGES, 1, 10)
    print(f"DF = 1.0 (MST)  : Shortest Path = {' -> '.join(map(str, path_10))} | Total Cost = {cost_10}")

    cost_15, path_15 = dijkstra(10, MST_EDGES + EXTRA_15, 1, 10)
    print(f"DF = 1.5 (Dense): Shortest Path = {' -> '.join(map(str, path_15))} | Total Cost = {cost_15}")

    cost_20, path_20 = dijkstra(10, MST_EDGES + EXTRA_15 + EXTRA_20, 1, 10)
    print(f"DF = 2.0 (Dense): Shortest Path = {' -> '.join(map(str, path_20))} | Total Cost = {cost_20}")

    generate_all_diagrams()
