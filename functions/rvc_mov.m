function [RVC_curve_all, mean_variance, times] = rvc_mov(subject_cohort, condition_cohort, select_time, time_matrix_peaks)
% Calculates Response Variance Curves (RVC) and mean variance in time windows.
% Also generates the RVC line plot with TMS artifact patches.

num_subj = length(subject_cohort);
num_cond = length(condition_cohort);
num_peaks = size(time_matrix_peaks, 1);

% --- 1. Initialize & Extract Time Vector ---
base_path = 'D:\ARKO\DATA\MotorOutputVariability\TEP_data\';
sample_data = load([base_path, 'cond1\001_TEP_uV.mat']);
idx = find(sample_data.times >= select_time(1) & sample_data.times <= select_time(2));
times = sample_data.times(idx);

RVC_curve_all = zeros(length(times), num_subj, num_cond);
mean_variance = zeros(num_subj, num_cond, num_peaks);

% --- 2. Calculate RVC ---
for cond = 1:num_cond
    cond_path = [base_path, 'cond', num2str(condition_cohort(cond)), '\'];
    for subj = 1:num_subj
        subject_ID = sprintf('%03d', subject_cohort(subj));
        data = load([cond_path, subject_ID, '_TEP_uV.mat']);
        
        data_curves = data.M1_data(idx, :);
        
        % Variance at each time point (across trials)
        RVC_curve = var(data_curves, 0, 2)'; % Vectorized variance calculation
        RVC_curve_all(:, subj, cond) = RVC_curve;
        
        % Calculate Mean Variance in specific peak windows
        for tp = 1:num_peaks
            t_idx = find(times >= time_matrix_peaks(tp, 1) & times <= time_matrix_peaks(tp, 2));
            mean_variance(subj, cond, tp) = mean(RVC_curve);
        end
    end
end

% --- 3. Plot RVC Curves ---
target_RVC = squeeze(mean(RVC_curve_all, 2));

colour_matrix = [2 197 247; 252 108 133; 254 191 4]; % Rest, AO200, AO700
curve_colours = (colour_matrix ./ 255);

fig = figure('Units', 'centimeters', 'Position', [10, 10, 18, 12]);
hold on;

for cond = 1:num_cond
    plot(times, target_RVC(:, cond), 'Color', curve_colours(cond,:), 'LineWidth', 1.5);
end

% Formatting & Axes
y_min = 10; y_max = 35;
xlim([-200 400]);
ylim([y_min y_max]);
xlabel('Time (ms)');
ylabel('Variance (\muV^2)', 'Interpreter', 'tex');
title('Variance of M1 Response', 'FontSize', 14);

% TMS Artifact Patches
vertices_x = [-5, 12, 12, -5];
vertices_y = [y_min, y_min, y_max, y_max];
patch('XData', vertices_x, 'YData', vertices_y, 'FaceColor', [0.7, 0.7, 0.7]*1.1, ...
    'FaceAlpha', 1, 'EdgeColor', 'none');
uistack(findobj(gca, 'type', 'patch'), 'top');
line([0 0], [0 45], 'Color', 'r', 'LineStyle', '--', 'LineWidth', 2);

% Figure Aesthetics
ax = gca;
ax.FontName = 'Times New Roman';
ax.FontSize = 12;
ax.LineWidth = 1.2;
ax.Box = 'off';
ax.TickDir = 'out';
hold off;

end