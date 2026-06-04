function [peaks_final, stats, fig] = ersp_mov(subject_cohort, condition_cohort, time_range, fb_matrix, base_path)
% Extracts TF data, calculates mean ERSP (dB change) for specified bands,
% plots a grouped boxplot, and runs automated statistical analysis.

num_subj      = length(subject_cohort);
num_cond      = length(condition_cohort);
num_bands_all = size(fb_matrix, 1);
bandpower_M1  = zeros(num_subj, num_bands_all, num_cond);

% --- 1. Data Loading & Time-Frequency Averaging ---
for cond = 1:num_cond
    cond_dir = ['cond', num2str(condition_cohort(cond)), '\'];
    for subj = 1:num_subj
        subject_ID = sprintf('%03d', subject_cohort(subj));
        data_path  = fullfile(base_path, cond_dir, [subject_ID, '_cond', num2str(condition_cohort(cond)), '_TF.mat']);
        
        if exist(data_path, 'file')
            data = load(data_path);
            
            % Integrated EEG_tfmean logic
            t_idx   = find(data.times >= time_range(1) & data.times <= time_range(2));
            ersp_M1 = mean(data.ersp_M1(:, t_idx), 2); % Average across target time window
            
            for b = 1:num_bands_all
                f_idx = find(data.freqs >= fb_matrix(b, 1) & data.freqs <= fb_matrix(b, 2));
                bandpower_M1(subj, b, cond) = mean(ersp_M1(f_idx)); % Average across target freq band
            end
        else
            warning(['File not found: ' data_path]);
        end
    end    
end

% Extract only the specific sub-bands for plotting (Indices 2:5)
band_indices   = 2:5; 
num_plot_bands = length(band_indices);
peaks_final    = cell(1, num_plot_bands);

for b = 1:num_plot_bands
    peaks_final{b} = squeeze(bandpower_M1(:, band_indices(b), :)); 
end

% --- 2. Visualization Setup ---
fb_names         = {'Theta (4-8 Hz)', 'Alpha (8-13 Hz)', 'Beta (13-30 Hz)', 'Low Gamma (30-45 Hz)'};
condition_labels = {'Rest', 'AO_{200}', 'AO_{700}'};

colour_matrix    = [2 197 247; 252 108 133; 254 191 4]; 
bar_colours      = colour_matrix ./ 255; 

% Prepare Data in Long Format
all_data = []; combined_group = []; x_pos = []; offset = 0;
for b = 1:num_plot_bands
    for c = 1:num_cond
        all_data       = [all_data; peaks_final{b}(:, c)];
        combined_group = [combined_group; repmat((b-1)*num_cond + c, num_subj, 1)];
        x_pos          = [x_pos, offset + c];
    end
    offset = offset + num_cond + 1.2;
end

% --- 3. Figure Creation & Boxplot ---
fig = figure('Units', 'centimeters', 'Position', [10, 10, 25, 16], 'Color', 'w');

% Standard MATLAB boxplot
boxplot(all_data, combined_group, 'Positions', x_pos, ...
    'Colors', 'k', 'Symbol', '', 'Widths', 0.6);
hold on;

% --- 4. Graphical Adjustments ---
h_box = findobj(gca, 'Tag', 'Box');
h_med = findobj(gca, 'Tag', 'Median');

for j = 1:(num_cond * num_plot_bands)
    c_idx = mod(j-1, num_cond) + 1;  
    
    % Color box edges and median lines
    set(h_box(end-j+1), 'Color', bar_colours(c_idx,:)*0.8, 'LineWidth', 1.6);
    set(h_med(end-j+1), 'Color', bar_colours(c_idx,:)*0.8, 'LineWidth', 1.8);
    
    % Scatters and Dotted Mean Line
    idx      = find(combined_group == j);
    y_vals   = all_data(idx);
    x_center = x_pos(j);
    
    % Jittered Scatter Points
    x_jitter = x_center + 0.15 * randn(numel(idx), 1);
    scatter(x_jitter, y_vals, 24, 'MarkerFaceColor', bar_colours(c_idx,:), ...
        'MarkerEdgeColor', 'k', 'LineWidth', 0.6);
    
    % Mean lines (dotted)
    box_half_width = 0.25;
    plot([x_center - box_half_width, x_center + box_half_width], ...
         [mean(y_vals), mean(y_vals)], ...
         ':', 'Color', bar_colours(c_idx,:)*0.8, 'LineWidth', 1.5);
end

% Axes Formatting
xticks = zeros(1, num_plot_bands);
for b = 1:num_plot_bands
    start_idx = (b - 1) * num_cond + 1;
    xticks(b) = mean(x_pos(start_idx : start_idx + num_cond - 1));
end

ax = gca;
set(ax, 'XTick', xticks, 'XTickLabel', fb_names, 'TickLabelInterpreter', 'tex', ...
    'FontSize', 12, 'FontName', 'Calibri', 'LineWidth', 1.2, ...
    'Box', 'off', 'TickDir', 'out');

xlabel('Frequency Bands', 'FontName', 'Calibri');
ylabel('dB change from baseline', 'FontName', 'Calibri');
ylim([-4 13]);
title('Mean M1 ERSP', 'FontName', 'Calibri', 'FontSize', 14);
hold off;

% --- 5. Statistical Analysis ---
stats = struct();
pairs = [1 2; 1 3; 2 3]; % Rest vs AO200, Rest vs AO700, AO200 vs AO700
comp_names = {'Rest_vs_AO200', 'Rest_vs_AO700', 'AO200_vs_AO700'};

for b = 1:num_plot_bands
    band_name   = strrep(fb_names{b}, ' ', '_'); 
    band_name   = strrep(strrep(strrep(band_name, '(', ''), ')', ''), '-', '_');
    data_matrix = peaks_final{b};
    
    % Normality Test
    h_norm = zeros(1, num_cond);
    for c = 1:num_cond; [h_norm(c), ~] = lillietest(data_matrix(:, c)); end
    
    % Main Effect
    if all(h_norm == 0) % All normal -> RM-ANOVA
        t_tbl = table(data_matrix(:,1), data_matrix(:,2), data_matrix(:,3), 'VariableNames', {'C1', 'C2', 'C3'});
        Meas  = table([1 2 3]', 'VariableNames', {'Condition'});
        rm    = fitrm(t_tbl, 'C1-C3~1', 'WithinDesign', Meas);
        rtbl  = ranova(rm);
        stats.(band_name).MainEffect_p = rtbl.pValue(1);
        stats.(band_name).MainEffect_Test = 'RM-ANOVA';
    else % Non-normal -> Friedman
        [p_main, ~, ~] = friedman(data_matrix, 1, 'off');
        stats.(band_name).MainEffect_p = p_main;
        stats.(band_name).MainEffect_Test = 'Friedman';
    end
    
    % Pairwise Comparisons (Bonferroni Corrected)
    for p = 1:size(pairs, 1)
        c1 = pairs(p, 1); c2 = pairs(p, 2);
        d1 = data_matrix(:, c1); d2 = data_matrix(:, c2);
        
        if h_norm(c1) == 0 && h_norm(c2) == 0
            [~, p_raw, ~, st] = ttest(d1, d2);
            stats.(band_name).(comp_names{p}).test = 'Paired t-test';
            stats.(band_name).(comp_names{p}).stat = st.tstat;
        else
            [p_raw, ~, st] = signrank(d1, d2);
            stats.(band_name).(comp_names{p}).test = 'Wilcoxon signrank';
            stats.(band_name).(comp_names{p}).stat = st.zval;
        end
        
        stats.(band_name).(comp_names{p}).p_adj = min(p_raw * 3, 1.0); % Bonferroni x3
    end
end

end