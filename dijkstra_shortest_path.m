function [shortest_dist, shortest_path, dist, parent, step_log] = dijkstra_shortest_path(adj_matrix, source_node, target_node)
% DIJKSTRA_SHORTEST_PATH Computes the shortest path from source to target.
%
% Algorithm Overview:
%   1. Initialize tentative distance array D[s] = 0, D[v] = Inf for all v ~= s.
%   2. Maintain set of visited nodes S (initially empty) and predecessor array pi.
%   3. At each iteration, extract node u from unvisited set with minimum D[u].
%   4. Mark u as visited (add to S).
%   5. Relax every unvisited adjacent neighbor v of u:
%        if D[u] + weight(u, v) < D[v]:
%            D[v] = D[u] + weight(u, v)
%            pi[v] = u
%   6. Terminate when all reachable nodes are visited or target is finalized.
%
% Inputs:
%   adj_matrix  - Symmetric n x n weighted adjacency matrix (0 = no edge)
%   source_node - Starting vertex index (default: 1)
%   target_node - Destination vertex index (default: n)
%
% Outputs:
%   shortest_dist - Minimum path distance to target_node
%   shortest_path - Vector of node indices representing the optimal path
%   dist          - 1 x n vector containing shortest distances from source
%   parent        - 1 x n predecessor vector for path reconstruction
%   step_log      - Struct array capturing state snapshots per iteration

    n = size(adj_matrix, 1);

    if nargin < 2 || isempty(source_node), source_node = 1; end
    if nargin < 3 || isempty(target_node), target_node = n; end

    if source_node < 1 || source_node > n || target_node < 1 || target_node > n
        error('Invalid node indices. Source and target must be within 1 and %d.', n);
    end

    % Construct cost matrix: 0 on non-diagonal indicates no direct link (Inf)
    cost = adj_matrix;
    cost(cost == 0) = inf;
    for i = 1:n
        cost(i, i) = 0;
    end

    % Distance, visited, and predecessor arrays
    dist = inf(1, n);
    dist(source_node) = 0;
    visited = false(1, n);
    parent = zeros(1, n);

    step_log = struct('step', {}, 'selected_node', {}, 'min_dist', {}, ...
                      'visited_set', {}, 'dist_array', {}, 'parent_array', {}, ...
                      'relaxed_notes', {});
    step_num = 0;

    for iter = 1:n
        % 1. Find unvisited node with lowest tentative distance
        unvisited = find(~visited);
        if isempty(unvisited)
            break;
        end

        [min_val, local_idx] = min(dist(unvisited));
        u = unvisited(local_idx);

        % If minimum distance is Inf, remaining nodes are unreachable
        if isinf(min_val)
            break;
        end

        % 2. Mark node u as visited
        visited(u) = true;
        step_num = step_num + 1;

        % 3. Relax all unvisited neighbors of node u
        relaxed_desc = {};
        for v = 1:n
            if ~visited(v) && cost(u, v) < inf
                w_uv = cost(u, v);
                if dist(u) + w_uv < dist(v)
                    dist(v) = dist(u) + w_uv;
                    parent(v) = u;
                    relaxed_desc{end+1} = sprintf('v=%d (%d)', v, dist(v)); %#ok<AGROW>
                end
            end
        end

        if isempty(relaxed_desc)
            note = 'None';
        else
            note = strjoin(relaxed_desc, ', ');
        end

        % Record iteration state
        step_log(step_num).step = step_num;
        step_log(step_num).selected_node = u;
        step_log(step_num).min_dist = min_val;
        step_log(step_num).visited_set = find(visited);
        step_log(step_num).dist_array = dist;
        step_log(step_num).parent_array = parent;
        step_log(step_num).relaxed_notes = note;
    end

    % Reconstruct optimal shortest path from target back to source
    if isinf(dist(target_node))
        shortest_dist = inf;
        shortest_path = [];
    else
        shortest_dist = dist(target_node);
        curr = target_node;
        path_vec = [curr];
        while curr ~= source_node
            curr = parent(curr);
            if curr == 0
                path_vec = [];
                break;
            end
            path_vec = [curr, path_vec]; %#ok<AGROW>
        end
        shortest_path = path_vec;
    end
end
