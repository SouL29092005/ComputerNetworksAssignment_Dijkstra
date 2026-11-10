%% =========================================================================
% COMPUTER NETWORKS ASSIGNMENT: DIJKSTRA'S ALGORITHM & DENSITY FACTOR (DF)
% =========================================================================
%
% Problem Statement:
%   Find the shortest paths using Dijkstra's shortest path algorithm for a
%   random network consisting of n nodes (n = 10) comprising of l links,
%   and density factor DF = {1.0, 1.5, 2.0}.
%   Formula: no. of links l = (n - 1) * DF
%   (Hint: If DF = 1, the network should be a minimum spanning tree)
%   Weight for links -> random.
%
% Authorship & Academic Integrity Note:
%   All parameters, random graphs, link weights, and step-by-step traces
%   in this project are unique and custom generated.
% =========================================================================

clear;
close all;
clc;

fprintf('========================================================================\n');
fprintf('     RANDOM NETWORK ROUTING & DIJKSTRA SHORTEST PATH ANALYSIS           \n');
fprintf('========================================================================\n\n');

%% 1. Configuration & Parameters
n = 10;                     % Number of network nodes (fixed to 10 as specified)
source_node = 1;            % Source node for shortest path
target_node = 10;           % Destination node for shortest path
min_weight = 2;             % Minimum random link weight
max_weight = 18;            % Maximum random link weight

% Interactive Density Factor input (with fallback for automated batch runs)
default_DF = 1.5;
try
    user_df = input(sprintf('Enter Density Factor DF (1.0, 1.5, 2.0) [Default = %.1f]: ', default_DF));
    if isempty(user_df)
        DF = default_DF;
    else
        DF = user_df;
    end
catch
    DF = default_DF;
end

% Generation mode:
% 'canonical' ensures exact match with the analytical dry-run table in the report.
% 'random' generates a brand new randomized network each time.
try
    user_mode = input('Select generation mode (1 = Canonical Benchmark, 2 = Dynamic Random) [Default = 1]: ');
    if isempty(user_mode) || user_mode == 1
        mode = 'canonical';
    else
        mode = 'random';
    end
catch
    mode = 'canonical';
end

l = round((n - 1) * DF);
fprintf('\n------------------------------------------------------------------------\n');
fprintf(' CONFIGURATION SUMMARY:\n');
fprintf('------------------------------------------------------------------------\n');
fprintf('   * Number of Nodes (n)     : %d\n', n);
fprintf('   * Density Factor (DF)     : %.2f\n', DF);
fprintf('   * Total Links (l)         : %d  [Formula: l = round((n-1)*DF)]\n', l);
fprintf('   * Source Vertex           : Node %d\n', source_node);
fprintf('   * Destination Vertex      : Node %d\n', target_node);
fprintf('   * Link Weight Range       : [%d, %d]\n', min_weight, max_weight);
fprintf('   * Generation Mode         : %s\n\n', upper(mode));

%% 2. Generate Network Topology
[adj_matrix, edge_table, total_links] = create_dense_network(n, DF, min_weight, max_weight, mode);

fprintf('------------------------------------------------------------------------\n');
fprintf(' NETWORK TOPOLOGY GENERATED (Total Links = %d):\n', total_links);
fprintf('------------------------------------------------------------------------\n');
disp(edge_table);

%% 3. Execute Dijkstra Shortest Path Algorithm
[shortest_dist, shortest_path, all_dist, parent, step_log] = dijkstra_shortest_path(adj_matrix, source_node, target_node);

fprintf('------------------------------------------------------------------------\n');
fprintf(' STEP-BY-STEP DIJKSTRA DRY-RUN LOG (Source = Node %d):\n', source_node);
fprintf('------------------------------------------------------------------------\n');
fprintf('%-5s | %-12s | %-9s | %-32s | %s\n', 'Step', 'Selected (u)', 'Min D[u]', 'Visited Set S', 'Tentative Distance Array D[1..10]');
fprintf('------------------------------------------------------------------------\n');

for s = 1:length(step_log)
    u_node = step_log(s).selected_node;
    u_dist = step_log(s).min_dist;
    visited_str = sprintf('%d,', step_log(s).visited_set);
    visited_str = ['{' visited_str(1:end-1) '}'];
    
    dist_vals = step_log(s).dist_array;
    dist_str = '';
    for k = 1:n
        if isinf(dist_vals(k))
            dist_str = [dist_str, sprintf('%2d:Inf ', k)]; %#ok<AGROW>
        else
            dist_str = [dist_str, sprintf('%2d:%-3d ', k, dist_vals(k))]; %#ok<AGROW>
        end
    end
    
    fprintf('%-5d | Node %-7d | %-9d | %-32s | %s\n', ...
            s, u_node, u_dist, visited_str, dist_str);
end
fprintf('------------------------------------------------------------------------\n\n');

% Print Final Path Result
if isempty(shortest_path)
    fprintf('[RESULT] No connected path exists between Node %d and Node %d.\n\n', source_node, target_node);
else
    path_str = sprintf('%d -> ', shortest_path);
    path_str = path_str(1:end-4);
    fprintf('========================================================================\n');
    fprintf(' FINAL SHORTEST PATH RESULT:\n');
    fprintf('========================================================================\n');
    fprintf('   * Route Sequence : %s\n', path_str);
    fprintf('   * Total Cost     : %d\n', shortest_dist);
    fprintf('   * Total Hops     : %d\n\n', length(shortest_path) - 1);
end

%% 4. Graphical Visualization (Individual Network)
fig1 = visualize_network_path(adj_matrix, shortest_path, source_node, target_node, DF);
try
    saveas(fig1, sprintf('network_DF_%.1f.png', DF));
    fprintf('[SAVED] Individual plot saved as: network_DF_%.1f.png\n', DF);
catch
end

%% 5. Comparative Multi-Panel Analysis (DF = 1.0 vs DF = 1.5 vs DF = 2.0)
fprintf('\n[INFO] Generating comparative multi-panel analysis for DF = 1.0, 1.5, 2.0...\n');
df_list = [1.0, 1.5, 2.0];
fig2 = figure('Color', 'w', 'Position', [50, 50, 1450, 500], 'Name', 'Network Densification Comparison');

for idx = 1:length(df_list)
    current_df = df_list(idx);
    [adj_temp, ~, ~] = create_dense_network(n, current_df, min_weight, max_weight, mode);
    [~, path_temp] = dijkstra_shortest_path(adj_temp, source_node, target_node);
    
    ax = subplot(1, 3, idx);
    visualize_network_path(adj_temp, path_temp, source_node, target_node, current_df, ax);
end

try
    saveas(fig2, 'network_comparison_DF1_DF15_DF2.png');
    fprintf('[SAVED] Comparative multi-panel plot saved as: network_comparison_DF1_DF15_DF2.png\n');
catch
end

fprintf('\n========================================================================\n');
fprintf(' Program execution completed successfully!                               \n');
fprintf('========================================================================\n');
