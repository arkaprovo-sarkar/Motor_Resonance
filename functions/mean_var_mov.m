function [fig] = mean_var_mov(RVC_curve_all, times)

% Initialize
time_matrix = [-200 -10; 10 200; 210 400];
num_subj    = size(RVC_curve_all, 2);
num_cond    = size(RVC_curve_all, 3);

pre_time    = times >= time_matrix(1,1) & times <= time_matrix(1,2);
post_time   = times >= time_matrix(2,1) & times <= time_matrix(2,2);
ppost_time  = times >= time_matrix(3,1) & times <= time_matrix(3,2);

pre_TMS_var   = zeros(num_subj, num_cond);
post_TMS_var  = zeros(num_subj, num_cond);
ppost_TMS_var = zeros(num_subj, num_cond);

% Data Extraction
for subj = 1:num_subj
    for cond = 1:num_cond
        pre_TMS_var(subj, cond)   = mean(RVC_curve_all(pre_time, subj, cond));
        post_TMS_var(subj, cond)  = mean(RVC_curve_all(post_time, subj, cond));
        ppost_TMS_var(subj, cond) = mean(RVC_curve_all(ppost_time, subj, cond));
    end
end


data_preTMS   = [pre_TMS_var(:,1), pre_TMS_var(:,2), pre_TMS_var(:,3)];
data_postTMS  = [post_TMS_var(:,1), post_TMS_var(:,2), post_TMS_var(:,3)];
data_lateresp = [ppost_TMS_var(:,1), ppost_TMS_var(:,2), ppost_TMS_var(:,3)];
plot_data     = {data_preTMS, data_postTMS, data_lateresp};


colour_matrix       = [49 136 189;    % Pre (Blue)
                       244 109 67;    % Post (Orange)
                       102 194 165];  % Late (Green)
bar_colours         = colour_matrix ./ 255;
bar_colours_line    = bar_colours * 0.8;

condition_labels    = {'Rest', 'AO_{200}', 'AO_{700}'};


fig = figure('Units', 'centimeters', 'Position', [10, 10, 20, 12]);
h = daboxplot(plot_data, 'groups', condition_labels, 'xtlabels', condition_labels, ...
    'fill', 0, 'scatter', 2, 'scattercolors', {'w', 'k'}, ...
    'colors', bar_colours_line, 'scattersize', 25, 'mean', 1, ...
    'boxwidth', 1, 'boxspacing', 1.0, 'outliers', 0);


uistack(h.sc(:), 'top'); % Bringing all scatter points to the front

% Color the scatter points to match their Time Window
for g = 1:size(h.sc, 2)  
    for k = 1:size(h.sc, 1)  
        set(h.sc(k, g), 'MarkerFaceColor', bar_colours(g,:), ...
                        'MarkerEdgeColor', 'k', 'LineWidth', 1.2);
    end
end

% Fig Adjustments
ax                  = gca;
ax.FontSize         = 12;
ax.FontName         = 'Times New Roman';
ax.LineWidth        = 1.2;
ax.Box              = 'off';
ax.TickDir          = 'out';
ax.TickLabelInterpreter = 'tex';

ylim([0 100]);
ylabel('\muV^2', 'Interpreter', 'tex', 'FontSize', 12);
xlabel('Conditions', 'FontSize', 12);
title('Mean Variance of M1 Response to TMS', 'FontSize', 14);

end