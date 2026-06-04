function [] = boxplot_tep_mov(peaks_final, peak_names, fig_dimensions)

num_peaks       = numel(peaks_final);       
num_conds       = size(peaks_final{1}, 2);   
num_subj        = size(peaks_final{1}, 1);   

% Colors
colour_matrix   = [2 197 247; 252 108 133; 254 191 4]; 
bar_colours     = colour_matrix ./ 255; 

all_data        = [];
combined_group  = [];
x_pos           = [];
offset          = 0;

for p = 1:num_peaks
    for c = 1:num_conds
        all_data        = [all_data; peaks_final{p}(:, c)];
        combined_group  = [combined_group; repmat((p-1)*num_conds + c, num_subj, 1)];
        x_pos           = [x_pos, offset + c];
    end
    offset = offset + num_conds + 1.2; % Gap between groups
end

% Figure
fig = figure('Units','pixels','Position',[100 100 1100 450]);
if ~isempty(fig_dimensions)
    fig.Units    = 'centimeters';
    fig.Position = fig_dimensions;
end

boxplot(all_data, combined_group, 'Positions', x_pos, 'Colors', 'k', 'Symbol', '', 'Widths', 0.6);
hold on;

% Adjustments
h_boxes = findobj(gca, 'Tag', 'Box');
h_med   = findobj(gca, 'Tag', 'Median');

% Apply Box and Median Colors
for j = 1:(num_conds * num_peaks)
    c_idx = mod(j-1, num_conds) + 1;
    set(h_boxes(end-j+1), 'Color', bar_colours(c_idx,:)*0.8, 'LineWidth', 1.6);
    set(h_med(end-j+1),   'Color', bar_colours(c_idx,:)*0.8, 'LineWidth', 1.8);
end

% Overlay Scatters & Mean Lines
for j = 1:(num_peaks * num_conds)
    idx     = find(combined_group == j);
    y_vals  = all_data(idx);
    c_idx   = mod(j-1, num_conds) + 1;
    x_cen   = x_pos(j);
    
    % Scatters
    x_jit = x_cen + 0.15 * randn(numel(idx), 1);
    scatter(x_jit, y_vals, 24, 'MarkerFaceColor', bar_colours(c_idx,:), ...
        'MarkerEdgeColor', 'k', 'LineWidth', 0.6);
    
    % Dotted Mean Line
    plot([x_cen - 0.25, x_cen + 0.25], [mean(y_vals), mean(y_vals)], ...
         ':', 'Color', bar_colours(c_idx,:)*0.8, 'LineWidth', 1.5);
end

% Axes Formatting
xticks      = zeros(1, num_peaks);
for p = 1:num_peaks
    start_idx = (p - 1) * num_conds + 1;
    xticks(p) = mean(x_pos(start_idx : start_idx + num_conds - 1));
end

ax = gca;
set(ax, 'XTick', xticks, 'XTickLabel', peak_names, 'TickLabelInterpreter', 'tex', ...
    'FontSize', 13, 'FontName', 'Times New Roman', 'LineWidth', 1.2, ...
    'Box', 'off', 'TickDir', 'out');

xlabel('TEP Peaks');
ylabel('Amplitude (\muV)');
ylim([-22 22]);
title('TEP Peak Amplitude', 'FontSize', 15);
%legend({'Rest', 'AO_{200}', 'AO_{700}'}, 'Location', 'northeast');

end