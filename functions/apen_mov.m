function [H, stats, fig] = apen_mov(subject_cohort, condition_cohort, time_matrix, base_path)


num_subj = length(subject_cohort);
num_cond = length(condition_cohort);
H        = zeros(num_subj, num_cond, 2); % [Subjects x Conditions x Time (Pre/Post)]

% Calculate ApEn from EEG
eeglab_started = false;

for cond = 1:num_cond
    cond_path = [base_path, 'cond_', num2str(condition_cohort(cond)), '\'];
    for subj = 1:num_subj
        if ~eeglab_started
            eeglab; close; % Start EEGLAB in background
            eeglab_started = true;
        end
        
        subject_ID = sprintf('%03d', subject_cohort(subj));
        file       = [subject_ID, '_EEG_cond', num2str(condition_cohort(cond)), '_v2.set'];
        EEG        = pop_loadset('filename', file, 'filepath', cond_path);
        
        % Find channel indices
        chan_labels = {EEG.chanlocs.labels};
        target_chans = {'C3', 'C1', 'C5', 'FC3', 'CP3'};
        chan_idx = find(ismember(chan_labels, target_chans));
        
        for tim = 1:2
            idx_time = find(EEG.times >= time_matrix(tim, 1) & EEG.times <= time_matrix(tim, 2));          
            
            % Average target channels
            eeg_M1 = squeeze(mean(EEG.data(chan_idx, idx_time, :), 1));
            
            % Calculate entropy per trial
            entropy_sub = zeros(1, size(eeg_M1, 2));
            for trl = 1:size(eeg_M1, 2)
                entropy_sub(trl) = approximateEntropy(eeg_M1(:, trl));
            end
            H(subj, cond, tim) = mean(entropy_sub);
        end   
    end
end

% Generate Min/Max Randomness Controls
rng(42);
num_trials = 18;       
sig_len    = [96, 86]; % Lengths for Pre, Post
ApEn_max   = zeros(num_trials, 2);  
ApEn_min   = zeros(num_trials, 2);  

for trial = 1:num_trials
    for win = 1:2
        % Positive control: Max randomness (White Noise)
        max_sig = randn(sig_len(win), 1);
        ApEn_max(trial, win) = approximateEntropy(max_sig);
        
        % Negative control: Min randomness (Sine Wave)
        phase   = 2 * pi * rand();  
        t       = (1:sig_len(win))';
        freq    = 0.5 + (45 - 0.5) * rand();  
        min_sig = sin(2 * pi * freq * t + phase);
        ApEn_min(trial, win) = approximateEntropy(min_sig);
    end
end

% Visualization Setup
plot_data        = {H(:,:,1), H(:,:,2)}; % {Pre, Post}
colour_matrix    = [2 197 247; 252 108 133; 254 191 4]; % Rest, AO200, AO700
bar_colours      = colour_matrix ./ 255;
bar_colours_line = bar_colours * 0.8; 

condition_labels = {'Rest', 'AO_{200}', 'AO_{700}'};
time_labels      = {'Pre_TMS', 'Post_TMS'};

fig = figure('Units', 'centimeters', 'Position', [10, 10, 18, 16]);

% Plot Base Daboxplot
h = daboxplot(plot_data, 'groups', time_labels, 'xtlabels', condition_labels, ...
    'fill', 1, 'scatter', 2, 'scattercolors', {'w', 'k'}, ...
    'colors', bar_colours_line, 'scattersize', 25, 'mean', 1, ...
    'boxwidth', 1, 'boxspacing', 1.0, 'outliers', 0);

% --- 4. Graphical Adjustments (Custom Shading & Lines) ---
for k = 1:size(h.bx, 1) 
    this_color = bar_colours_line(k, :);
    
    % Pre-TMS (Shaded)
    set(h.bx(k,1), 'FaceColor', bar_colours(k,:), 'FaceAlpha', 0.4, ... 
                   'EdgeColor', this_color, 'LineWidth', 1.8);
    % Post-TMS (Outline Only)
    set(h.bx(k,2), 'FaceColor', 'none', 'EdgeColor', this_color, 'LineWidth', 1.8);
               
    % Match Mean/Median Lines
    set(h.mn(k,:), 'Color', this_color, 'LineWidth', 2.0);
    set(h.md(k,:), 'Color', this_color, 'LineWidth', 2.0);
end

% Scatters
uistack(h.sc(:), 'top'); 
for g = 1:size(h.sc,2)  
    for k = 1:size(h.sc,1)  
        set(h.sc(k,g), 'MarkerFaceColor', bar_colours(k,:), 'MarkerEdgeColor', 'k', 'LineWidth', 1.2);
    end
end

% Min/Max Control Patches
ctrl_win = 2; 

% Max Randomness Line & Patch
mean_max = mean(ApEn_max(:,ctrl_win));
sem_max  = std(ApEn_max(:,ctrl_win)) / sqrt(num_trials);
line([0 5], [mean_max mean_max], 'Color', 'k', 'LineStyle', '--', 'LineWidth', 1.5);
patch('XData', [0, 5, 5, 0], 'YData', [mean_max-sem_max, mean_max-sem_max, mean_max+sem_max, mean_max+sem_max], ...
      'FaceColor', 'k', 'FaceAlpha', 0.1, 'EdgeColor', 'none');

% Min Randomness Line & Patch
mean_min = mean(ApEn_min(:,ctrl_win));
sem_min  = std(ApEn_min(:,ctrl_win)) / sqrt(num_trials);
line([0 5], [mean_min mean_min], 'Color', 'k', 'LineStyle', '--', 'LineWidth', 1.5);
patch('XData', [0, 5, 5, 0], 'YData', [mean_min-sem_min, mean_min-sem_min, mean_min+sem_min, mean_min+sem_min], ...
      'FaceColor', 'k', 'FaceAlpha', 0.1, 'EdgeColor', 'none');
uistack(findobj(gca, 'type', 'patch'), 'bottom');

% Axes Formatting
ax = gca;
ax.FontSize = 13;
ax.FontName = 'Times New Roman';
ax.LineWidth = 1.2;
ax.Box = 'off';
ax.TickDir = 'out';
ax.TickLabelInterpreter = 'tex';

ylabel('Approximate Entropy (a.u.)', 'FontSize', 13);
xlabel('Conditions', 'FontSize', 13);
title('Mean Entropy at M1', 'FontSize', 15);

% Stats
% Pairwise comparisons (Pre and Post)
stats = struct();
comps = [1 2; 1 3; 2 3]; % Rest vs AO200, Rest vs AO700, AO200 vs AO700
comp_names = {'Rest_vs_AO200', 'Rest_vs_AO700', 'AO200_vs_AO700'};

for w = 1:2
    win_name = time_labels{w};
    for c = 1:3
        idx1 = comps(c, 1);
        idx2 = comps(c, 2);
        
        x = H(:, idx2, w);
        y = H(:, idx1, w);
        
        [~, p, ~, st] = ttest(x, y);
        eff = meanEffectSize(x, y, 'Paired', true, 'Effect', "cohen", 'Alpha', 0.05);
        
        stats.(win_name).(comp_names{c}).p_value = p;
        stats.(win_name).(comp_names{c}).t_stat  = st.tstat;
        stats.(win_name).(comp_names{c}).cohens_d = eff.Effect;
    end
end

end