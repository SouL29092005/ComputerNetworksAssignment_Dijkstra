function fig = visualize_network_path(adj_matrix, shortest_path, source_node, target_node, DF, ax_handle)
% VISUALIZE_NETWORK_PATH Plots graph topology and highlights the shortest path.
%
% Inputs:
%   adj_matrix    - Symmetric n x n adjacency weight matrix
%   shortest_path - Array of node indices along shortest path (e.g. [1, 6, 7, 10])
%   source_node   - Starting node ID
%   target_node   - Destination node ID
%   DF            - Density Factor value
%   ax_handle     - (Optional) Axes handle for multi-panel subplots

    n = size(adj_matrix, 1);
    num_links = sum(sum(adj_matrix > 0)) / 2;
    G = graph(adj_matrix);

    % Configure axes or create figure
    if nargin < 6 || isempty(ax_handle)
        fig = figure('Color', 'w', 'Position', [100, 100, 920, 680], 'Name', sprintf('Network DF = %.1f', DF));
        ax = gca;
    else
        fig = ancestor(ax_handle, 'figure');
        ax = ax_handle;
    end

    % Base graph visualization using circular layout
    p = plot(ax, G, 'Layout', 'circle', ...
             'EdgeLabel', G.Edges.Weight, ...
             'NodeColor', [0.16, 0.50, 0.73], ...
             'MarkerSize', 8.5, ...
             'NodeFontSize', 11, ...
             'NodeFontWeight', 'bold', ...
             'EdgeColor', [0.72, 0.78, 0.84], ...
             'LineWidth', 1.4, ...
             'EdgeFontSize', 9, ...
             'EdgeAlpha', 0.85);

    hold(ax, 'on');

    % Highlight shortest path if path is found
    if ~isempty(shortest_path) && length(shortest_path) >= 2
        % Shortest path edges in bold red
        p_src = shortest_path(1:end-1);
        p_dst = shortest_path(2:end);
        highlight(p, p_src, p_dst, 'EdgeColor', [0.86, 0.16, 0.16], 'LineWidth', 3.6);

        % Intermediate nodes in amber orange
        if length(shortest_path) > 2
            intermediate_nodes = shortest_path(2:end-1);
            highlight(p, intermediate_nodes, 'NodeColor', [0.95, 0.61, 0.07], 'MarkerSize', 10);
        end

        % Source node in emerald green
        highlight(p, source_node, 'NodeColor', [0.15, 0.68, 0.38], 'MarkerSize', 12);

        % Target node in crimson red
        highlight(p, target_node, 'NodeColor', [0.86, 0.16, 0.16], 'MarkerSize', 12);

        % Compute total path cost
        total_cost = 0;
        for k = 1:(length(shortest_path) - 1)
            total_cost = total_cost + adj_matrix(shortest_path(k), shortest_path(k + 1));
        end

        % Format shortest path string cleanly without manual string slicing
        path_cells = strtrim(cellstr(num2str(shortest_path(:))));
        path_str = strjoin(path_cells, ' \\rightarrow ');
        sub_text = sprintf('Shortest Path: %s  |  Total Cost = %d', path_str, total_cost);
    else
        sub_text = 'No path available between specified vertices';
    end

    % Title and styling
    title(ax, {sprintf('\\bfTopology (n = %d, DF = %.1f, Links l = %d)', n, DF, num_links), ...
               sprintf('\\rm\\color[rgb]{0.25,0.3,0.35}%s', sub_text)}, ...
          'FontSize', 11.5, 'Interpreter', 'tex');

    axis(ax, 'off');
    box(ax, 'off');

    % Add legend box if single plot
    if nargin < 6 || isempty(ax_handle)
        text(ax, 0.02, 0.06, ...
             sprintf('{\\color[rgb]{0.15,0.68,0.38}\\bullet} Source (Node %d)\n{\\color[rgb]{0.86,0.16,0.16}\\bullet} Target (Node %d)\n{\\color[rgb]{0.95,0.61,0.07}\\bullet} Path Nodes\n{\\color[rgb]{0.86,0.16,0.16}\\bf---} Shortest Path Route', source_node, target_node), ...
             'Units', 'normalized', 'FontSize', 9.5, ...
             'BackgroundColor', [0.97, 0.98, 0.99], ...
             'EdgeColor', [0.82, 0.87, 0.92], 'Margin', 6);
    end

    hold(ax, 'off');
end
