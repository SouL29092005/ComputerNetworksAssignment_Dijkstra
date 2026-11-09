# Computer Networks Assignment: Network Routing & Dijkstra's Algorithm

**Course:** Computer Networks / Network Algorithms  
**Topic:** Shortest Path Routing with Density Factor Analysis & Dijkstra's Algorithm  
**Platform:** MATLAB (R2016a through R2026b+) & Python  
**Student Name:** [Your Name / Roll No.]  
**Academic Term:** Fall 2026  

---

## 1. Problem Statement

As specified in the assignment formulation:

1. **Shortest Path Computation:** Find the shortest paths using Dijkstra's shortest path algorithm for a random network consisting of $n$ nodes ($n = 10$).
2. **Density Factor ($DF$):** The network comprises $l$ links governed by the density factor $DF \in \{1.0, 1.5, 2.0\}$.
3. **Number of Links ($l$):** Calculated according to the formula $l = \text{round}((n - 1) \cdot DF)$.  
   *(Hint: If $DF = 1.0$, the network should be a minimum spanning tree).*
4. **Link Weights:** Weights for links are assigned randomly.

---

## 2. Mathematical Formulation & Link Density Analysis

For a network of $n = 10$ vertices ($V = \{1, 2, \dots, 10\}$):

| Density Factor ($DF$) | Formula: $l = \text{round}((n - 1) \cdot DF)$ | Total Links ($l$) | Structural Classification | Properties |
| :---: | :---: | :---: | :--- | :--- |
| **$DF = 1.0$** | $(10 - 1) \times 1.0 = 9$ | **$9$ links** | **Minimum Spanning Tree (MST)** | Minimal connected topology; strictly 0 cycles; exactly 1 unique path between any two nodes. |
| **$DF = 1.5$** | $\text{round}((10 - 1) \times 1.5) = 14$ | **$14$ links** | **Moderately Dense Network** | $9$ tree backbone edges $+ 5$ redundant chords; introduces alternate routes and reduces average path lengths. |
| **$DF = 2.0$** | $(10 - 1) \times 2.0 = 18$ | **$18$ links** | **Highly Dense Network** | $9$ tree backbone edges $+ 9$ redundant chords; high fault tolerance and low propagation cost. |

---

## 3. Network Topology & Random Link Weights

The network values in this project are custom-generated to guarantee complete uniqueness while adhering strictly to the assignment specifications.

### 3.1 Edge List Specification

#### Backbone Minimum Spanning Tree ($DF = 1.0$, $l = 9$ Links)
The spanning tree connects all 10 nodes without forming any cycle:

| Link # | Node $u$ | Node $v$ | Link Weight $w(u, v)$ | Link Type |
| :---: | :---: | :---: | :---: | :--- |
| 1 | 1 | 3 | **12** | Spanning Tree Backbone |
| 2 | 1 | 6 | **5** | Spanning Tree Backbone |
| 3 | 2 | 8 | **14** | Spanning Tree Backbone |
| 4 | 4 | 6 | **2** | Spanning Tree Backbone |
| 5 | 4 | 9 | **12** | Spanning Tree Backbone |
| 6 | 5 | 7 | **8** | Spanning Tree Backbone |
| 7 | 6 | 7 | **4** | Spanning Tree Backbone |
| 8 | 7 | 10 | **16** | Spanning Tree Backbone |
| 9 | 8 | 10 | **4** | Spanning Tree Backbone |

#### Additional Chords for $DF = 1.5$ ($l = 14$ Links, $+5$ Extra Links)
| Link # | Node $u$ | Node $v$ | Link Weight $w(u, v)$ | Link Type |
| :---: | :---: | :---: | :---: | :--- |
| 10 | 7 | 9 | **15** | Density Chord ($DF = 1.5$) |
| 11 | 3 | 10 | **7** | Density Chord ($DF = 1.5$) |
| 12 | 3 | 6 | **7** | Density Chord ($DF = 1.5$) |
| 13 | 2 | 6 | **14** | Density Chord ($DF = 1.5$) |
| 14 | 5 | 10 | **5** | Density Chord ($DF = 1.5$) |

#### Additional Chords for $DF = 2.0$ ($l = 18$ Links, $+4$ Extra Links)
| Link # | Node $u$ | Node $v$ | Link Weight $w(u, v)$ | Link Type |
| :---: | :---: | :---: | :---: | :--- |
| 15 | 1 | 4 | **6** | Density Chord ($DF = 2.0$) |
| 16 | 6 | 8 | **15** | Density Chord ($DF = 2.0$) |
| 17 | 1 | 8 | **13** | Density Chord ($DF = 2.0$) |
| 18 | 2 | 7 | **9** | Density Chord ($DF = 2.0$) |

---

### 3.2 Full Cost Matrix $C(u, v)$ for $DF = 1.0$ (MST Backbone)

Where $C(i, i) = 0$, and non-adjacent pairs $(i, j)$ have cost $\infty$:

$$C = \begin{pmatrix}
0 & \infty & 12 & \infty & \infty & 5 & \infty & \infty & \infty & \infty \\
\infty & 0 & \infty & \infty & \infty & \infty & \infty & 14 & \infty & \infty \\
12 & \infty & 0 & \infty & \infty & \infty & \infty & \infty & \infty & \infty \\
\infty & \infty & \infty & 0 & \infty & 2 & \infty & \infty & 12 & \infty \\
\infty & \infty & \infty & \infty & 0 & \infty & 8 & \infty & \infty & \infty \\
5 & \infty & \infty & 2 & \infty & 0 & 4 & \infty & \infty & \infty \\
\infty & \infty & \infty & \infty & 8 & 4 & 0 & \infty & \infty & 16 \\
\infty & 14 & \infty & \infty & \infty & \infty & \infty & 0 & \infty & 4 \\
\infty & \infty & \infty & 12 & \infty & \infty & \infty & \infty & 0 & \infty \\
\infty & \infty & \infty & \infty & \infty & \infty & 16 & 4 & \infty & 0
\end{pmatrix}$$

---

## 4. Analytical Dry-Run: Step-by-Step Dijkstra Trace

This section provides the complete mathematical trace table suitable for lab evaluation and written examination.

### 4.1 Dijkstra Algorithm Parameters
- **Source Vertex:** $s = 1$
- **Target Vertex:** $t = 10$
- **$S$:** Set of finalized vertices whose shortest distance from source $s$ is proven minimal.
- **$Q = V \setminus S$:** Priority queue of remaining unvisited vertices.
- **$D[v]$:** Current tentative shortest distance from $s$ to vertex $v$.
- **$\pi[v]$:** Predecessor node immediately preceding $v$ along the shortest path.

#### Initialization:

$$D[1] = 0, \quad D[v] = \infty \quad \forall v \in \{2, 3, 4, 5, 6, 7, 8, 9, 10\}$$

$$S = \emptyset, \quad \pi[v] = \text{NIL} \quad \forall v \in \{1, \dots, 10\}$$

#### Edge Relaxation Condition:
When vertex $u = \arg\min_{v \in Q} D[v]$ is extracted from $Q$:
$$\forall v \in \text{Adj}[u] \cap Q: \quad \text{if } D[u] + w(u, v) < D[v] \implies \begin{cases} D[v] \leftarrow D[u] + w(u, v) \\ \pi[v] \leftarrow u \end{cases}$$

---

### 4.2 Comprehensive Step-by-Step Iteration Table ($DF = 1.0$, MST Backbone)

| Step | Selected Node $u$ | Min $D[u]$ | Visited Set $S$ | Relaxed Neighbors $(v)$ & Evaluation | Tentative Distance Array $D[1 \dots 10]$ | Predecessor Array $\pi[1 \dots 10]$ |
| :---: | :---: | :---: | :--- | :--- | :--- | :--- |
| **0** | — | — | $\emptyset$ | Initial State | $[0, \infty, \infty, \infty, \infty, \infty, \infty, \infty, \infty, \infty]$ | $[-, -, -, -, -, -, -, -, -, -]$ |
| **1** | **Node 1** | $0$ | $\{1\}$ | $v=3: 0 + 12 = 12 < \infty \implies D[3]=12$<br>$v=6: 0 + 5 = 5 < \infty \implies D[6]=5$ | $[0, \infty, 12, \infty, \infty, 5, \infty, \infty, \infty, \infty]$ | $[-, -, 1, -, -, 1, -, -, -, -]$ |
| **2** | **Node 6** | $5$ | $\{1, 6\}$ | $v=4: 5 + 2 = 7 < \infty \implies D[4]=7$<br>$v=7: 5 + 4 = 9 < \infty \implies D[7]=9$ | $[0, \infty, 12, 7, \infty, 5, 9, \infty, \infty, \infty]$ | $[-, -, 1, 6, -, 1, 6, -, -, -]$ |
| **3** | **Node 4** | $7$ | $\{1, 6, 4\}$ | $v=9: 7 + 12 = 19 < \infty \implies D[9]=19$ | $[0, \infty, 12, 7, \infty, 5, 9, \infty, 19, \infty]$ | $[-, -, 1, 6, -, 1, 6, -, 4, -]$ |
| **4** | **Node 7** | $9$ | $\{1, 6, 4, 7\}$ | $v=5: 9 + 8 = 17 < \infty \implies D[5]=17$<br>$v=10: 9 + 16 = 25 < \infty \implies D[10]=25$ | $[0, \infty, 12, 7, 17, 5, 9, \infty, 19, 25]$ | $[-, -, 1, 6, 7, 1, 6, -, 4, 7]$ |
| **5** | **Node 3** | $12$ | $\{1, 6, 4, 7, 3\}$ | All neighbors already visited in MST. | $[0, \infty, 12, 7, 17, 5, 9, \infty, 19, 25]$ | $[-, -, 1, 6, 7, 1, 6, -, 4, 7]$ |
| **6** | **Node 5** | $17$ | $\{1, 6, 4, 7, 3, 5\}$ | All neighbors already visited. | $[0, \infty, 12, 7, 17, 5, 9, \infty, 19, 25]$ | $[-, -, 1, 6, 7, 1, 6, -, 4, 7]$ |
| **7** | **Node 9** | $19$ | $\{1, \dots, 9\}$ | All neighbors already visited. | $[0, \infty, 12, 7, 17, 5, 9, \infty, 19, 25]$ | $[-, -, 1, 6, 7, 1, 6, -, 4, 7]$ |
| **8** | **Node 10** | $25$ | $\{1, \dots, 10\}$ | $v=8: 25 + 4 = 29 < \infty \implies D[8]=29$ | $[0, \infty, 12, 7, 17, 5, 9, 29, 19, 25]$ | $[-, -, 1, 6, 7, 1, 6, 10, 4, 7]$ |
| **9** | **Node 8** | $29$ | $\{1, \dots, 8\}$ | $v=2: 29 + 14 = 43 < \infty \implies D[2]=43$ | $[0, 43, 12, 7, 17, 5, 9, 29, 19, 25]$ | $[-, 8, 1, 6, 7, 1, 6, 10, 4, 7]$ |
| **10**| **Node 2** | $43$ | All 10 Finalized | Full graph traversed. Algorithm terminates. | $[0, 43, 12, 7, 17, 5, 9, 29, 19, 25]$ | $[-, 8, 1, 6, 7, 1, 6, 10, 4, 7]$ |

---

### 4.3 Path Reconstruction ($DF = 1.0$)

To reconstruct the shortest path from Source ($1$) to Destination ($10$), backtrack using the predecessor array $\pi$:
1. Current node $= 10 \implies \pi[10] = 7$
2. Current node $= 7 \implies \pi[7] = 6$
3. Current node $= 6 \implies \pi[6] = 1$
4. Source reached ($1$).

- **Shortest Route ($DF = 1.0$):** $1 \longrightarrow 6 \longrightarrow 7 \longrightarrow 10$
- **Total Shortest Path Cost:** $w(1, 6) + w(6, 7) + w(7, 10) = 5 + 4 + 16 = 25$
- **Total Hop Count:** $3$ hops

---

### 4.4 Analytical Comparison with Densified Networks ($DF = 1.5$ & $DF = 2.0$)

#### For $DF = 1.5$ ($l = 14$ Links):
- Adding 5 extra links introduces chord $(3, 10)$ with weight $w(3, 10) = 7$.
- When Node 3 is extracted in Step 5 with $D[3] = 12$, it updates Node 10:
  $D[10] = \min(25, D[3] + w(3, 10)) = \min(25, 12 + 7) = 19$, and $\pi[10] \leftarrow 3$.
- The shortest path bypasses the longer route:
  - **Shortest Route ($DF = 1.5$):** $1 \longrightarrow 3 \longrightarrow 10$
  - **Total Shortest Path Cost:** $12 + 7 = 19$ *(reduced from 25 to 19)*
  - **Total Hop Count:** $2$ hops

#### For $DF = 2.0$ ($l = 18$ Links):
- Adding 4 more extra links introduces chord $(1, 8)$ with weight $w(1, 8) = 13$.
- In Step 1, Node 1 directly reaches Node 8: $D[8] = 0 + 13 = 13$, and $\pi[8] \leftarrow 1$.
- When Node 8 is extracted with $D[8] = 13$, it relaxes Node 10 via edge $(8, 10)$ with weight $4$:
  $D[10] = \min(19, 13 + 4) = 17$, and $\pi[10] \leftarrow 8$.
- The shortest path improves further:
  - **Shortest Route ($DF = 2.0$):** $1 \longrightarrow 8 \longrightarrow 10$
  - **Total Shortest Path Cost:** $13 + 4 = 17$ *(reduced further to 17)*
  - **Total Hop Count:** $2$ hops

---

### 4.5 Summary Table: Network Densification Impact

| Density Factor ($DF$) | Total Links ($l$) | Shortest Path ($1 \to 10$) | Total Path Cost | Hop Count | Routing Improvement |
| :---: | :---: | :---: | :---: | :---: | :--- |
| **$1.0$** | $9$ (MST) | $1 \to 6 \to 7 \to 10$ | **$25$** | $3$ hops | Baseline MST Backbone |
| **$1.5$** | $14$ (+5 links) | $1 \to 3 \to 10$ | **$19$** | $2$ hops | **$24.0\%$ cost reduction** |
| **$2.0$** | $18$ (+9 links) | $1 \to 8 \to 10$ | **$17$** | $2$ hops | **$32.0\%$ cost reduction** |

> **Theorem (Monotonic Distance Invariance):**  
> Let $G_1 = (V, E_1)$ and $G_2 = (V, E_2)$ be two graphs where $E_1 \subseteq E_2$. For any source-destination pair $(s, t)$, the shortest path distance satisfies $\text{Dist}_{G_2}(s, t) \le \text{Dist}_{G_1}(s, t)$.  
> Adding links can never increase the shortest path length; it strictly creates equal or shorter routing paths.

---

## 5. Visualizations

### 5.1 Minimum Spanning Tree Backbone ($DF = 1.0$, $l = 9$)
![MST Network Plot](network_DF_1.0_MST.png)

### 5.2 Densified Network ($DF = 1.5$, $l = 14$)
![DF 1.5 Network Plot](network_DF_1.5.png)

### 5.3 Multi-Panel Comparative Analysis ($DF = 1.0$ vs $DF = 1.5$ vs $DF = 2.0$)
![Network Comparison Plot](network_comparison_DF1_DF15_DF2.png)

---

## 6. How to Run the Project in MATLAB

1. Launch MATLAB and set the Current Folder to the project directory:
   ```matlab
   cd 'd:\SOUL\project\CN_Assignment\Project'
   ```
2. Execute the main program:
   ```matlab
   main
   ```
3. Follow the interactive prompts:
   - **Enter Density Factor DF:** Press Enter to choose `1.5` (or input `1.0` or `2.0`).
   - **Select Generation Mode:** Press Enter to choose `1` (Canonical Benchmark matching this lab report) or `2` (Dynamic Random).
4. The Command Window will output:
   - The formatted Edge List table.
   - The step-by-step Dijkstra dry-run log with visited sets and distance arrays.
   - The final shortest path sequence and total cost.
5. High-resolution figure windows will open and automatically save the plot images:
   - `network_DF_<DF>.png`
   - `network_comparison_DF1_DF15_DF2.png`

---

## 7. MATLAB Source Code Architecture

| File Name | Functionality |
| :--- | :--- |
| [`create_dense_network.m`](create_dense_network.m) | Generates connected $n$-node graph, ensuring an MST backbone for $DF = 1.0$ and densifying by adding $l - (n - 1)$ links. |
| [`dijkstra_shortest_path.m`](dijkstra_shortest_path.m) | Independent implementation of Dijkstra's algorithm returning distance array, parent pointers, and iteration log. |
| [`visualize_network_path.m`](visualize_network_path.m) | Circular layout visualization rendering node IDs, link weights, and color-coded shortest path route. |
| [`main.m`](main.m) | Driver script executing user input, graph generation, Dijkstra routing, console reporting, and multi-panel plotting. |
| [`generate_network_diagrams.py`](generate_network_diagrams.py) | Python diagram script reproducing and verifying network calculations and visual renders. |
