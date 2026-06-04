function [] = boxplot_mov(plot_value, x_label, y_label, title_name, var_labels, y_range, fig_dimensions)

% --- Dynamic Array Flattening & Grouping ---
% Converts the N x C matrix into a single column and creates matching groups dynamically
N = size(plot_value, 1);
C = size(plot_value, 2);
plot_value_flat = plot_value(:); 
group_inx = repelem(1:C, N)';

% --- Colors ---
colour_matrix = [2 197 247;   % Rest
                 252 108 133; % FTV/AO 200
                 254 191 4];  % FTV/AO 700
bar_colours = colour_matrix./255; % Convert RGB values to range [0, 1]
bar_colours_line = bar_colours*0.8;

% --- Figure Setup ---
fig = figure('Units','pixels','Position',[100 100 600 700]); % Medium elongated window
if ~isempty(fig_dimensions)
    fig.Units = 'centimeters';
    fig.Position = fig_dimensions;
end

% --- Boxplot Generation ---
h = daboxplot(plot_value_flat, 'groups', group_inx, 'xtlabels', var_labels, 'fill', 0,...
    'scatter',2, 'scattercolors',{'w', 'k'}, 'colors',bar_colours_line,...
    'scattersize', 30, 'mean', 1, ...
    'boxwidth', 2, 'outliers', 0);

% --- Graphical Adjustments ---
% Move scatter markers on top manually
for g = 1:numel(h.sc(1,:))
    for k = 1:size(h.sc,1)
        uistack(h.sc(k,g), 'top');
    end
end

% Now modify the scatter point colors manually
for g = 1:size(h.sc,2)  % for each group
    for k = 1:size(h.sc,1)  % for each condition
        set(h.sc(k,g), 'MarkerFaceColor', bar_colours(g,:), ...
                       'MarkerEdgeColor', 'k', 'LineWidth',1.2);
    end
end

xlim([0 4]);
set(h.mn,'LineWidth',3); % customize mean lines
set(h.bx,  'LineWidth',2);
set(h.sc, 'LineWidth',0.3);
set(h.sc, 'ColorVariable',true);

% --- Axes Formatting ---
ylabel(y_label);
xlabel(x_label);
set(gca,'FontSize',12);
title(title_name, 'FontSize', 14);
ylim(y_range);
fontname("Calibri");

end