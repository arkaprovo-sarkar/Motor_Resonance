% Manuscirpt Main Script: Final Version 

%% Section 1: MEP Amplitude and CV
clc;
% Function Folder
cd D:\ARKO\DATA\MotorOutputVariability\Scripts_Final\ManuscriptCode\Final_Version\functions

% Variable Initialization
subject_cohort      = [1 2 11:17 19:27];
condition_cohort    = [1 6 3];
num_subj            = length(subject_cohort);
num_cond            = length(condition_cohort);
MEP_all             = zeros(num_subj, num_cond);
CV_all              = zeros(num_subj, num_cond);

% Data Loading
for cond = 1:num_cond
    curr_cond   = condition_cohort(cond);    
    filepath    = ['D:\ARKO\DATA\MotorOutputVariability\Preprocessing_Final\cond_', num2str(curr_cond),'\'];  
    for subj = 1:num_subj
        subject_ID          = sprintf('%03d', subject_cohort(subj));
        file                =  [subject_ID, '_MEP_amp_cond', num2str(curr_cond), '.mat'];
        data                = load([filepath, file]); 
        p2p_data            = data.peak_to_peak;         
        MEP_all(subj, cond) = mean(p2p_data) / 1000; % Convert to mV
        CV_all(subj, cond)  = std(p2p_data) / mean(p2p_data);
    end
end

% Linear Mixed Effects Model performed in R. It also has post-hoc comparisons from emmeans
% Script name: [Insert Script Name Here]

% Plot
y_label             = 'Amplitude (mV)'; 
x_label             = 'Conditions'; 
title_name          = 'MEP Amplitude';
var_labels          = {'Rest', 'AO_2_0_0', 'AO_7_0_0'}; 
y_range             = [0 6];
fig_dimensions      = [10, 10, 11, 14]; % [x_screen_pos, y_screen_pos, width, height]
boxplot_mov(MEP_all, x_label, y_label, title_name, var_labels, y_range, fig_dimensions); % Plotting function
fig                 = gcf; 

% Save
% save_path_pdf = 'D:\ARKO\DATA\MotorOutputVariability\Manuscript\hd_img\MEP_boxplot_uV.pdf';
% exportgraphics(fig, save_path_pdf, 'ContentType', 'vector', 'BackgroundColor', 'white');
% close all;

%% Supplementary 1: Plot CV Savepath

y_range             = [0 2];
boxplot_mov(CV_all, x_label, 'CV', 'MEP Variability', var_labels, y_range, fig_dimensions);

% MEP Fig Savepath
% save_path_pdf = 'D:\ARKO\DATA\MotorOutputVariability\Manuscript\hd_img\supple\MEP_boxplot_uV.pdf';
% exportgraphics(fig, save_path_pdf, 'ContentType', 'vector', 'BackgroundColor', 'white');

%% Section 2: M1 TEP Waveforms

% Filepath Initialization
filepath            = 'D:\ARKO\DATA\MotorOutputVariability\TEP_data\Mean_TEPs_uV.mat';

% Data Loading & Formatting
data                = load(filepath);
M1_mean             = data.M1_mean;
M1_mean(:,:,4)      = [];                       % Remove Movement Condition
M1_mean(:,:,[2 3])  = M1_mean(:,:,[3 2]);       % Swap columns: put AO200 first, AO700 next

% Time Window Extraction
time_window         = find(data.times >= -100 & data.times <= 250);
M1_TEP              = M1_mean(:, time_window, :);
selected_time       = data.times(time_window);

% Plot
error_bar           = true;                     % Plot with or without shaded error bars
waveplot_mov(M1_TEP, selected_time, error_bar); % Plotting function
fig                 = gcf; 

% Save
% save_path_pdf       = 'D:\ARKO\DATA\MotorOutputVariability\Manuscript\hd_img\raw\TMS_curve_legend.pdf';
% exportgraphics(fig, save_path_pdf, 'ContentType', 'vector', 'BackgroundColor', 'white');
% close all;

%% Section 3: TEP Peak Amplitudes

% Variable Initialization
subject_cohort      = [1 2 11:17 19:27];
condition_cohort    = [1 3 6 4]; 
filepath            = 'D:\ARKO\DATA\MotorOutputVariability\TEP_data\Mean_TEPs_uV.mat';

% Data Loading
data                = load(filepath);
M1_mean             = data.M1_mean;
times               = data.times;

% TEP Peaks and Statistics
[peaks_final, stats] = tep_mov(M1_mean, times, subject_cohort, condition_cohort);

% Plotting
peak_names          = {'N_{15}', 'P_{30}', 'N_{45}', 'P_{60}', 'N_{100}'};
fig_dimensions      = [10, 10, 25, 16]; % [x, y, width, height] in cm
boxplot_tep_mov(peaks_final, peak_names, fig_dimensions);
fig                 = gcf;

% Save Output
% save_path_pdf       = 'D:\ARKO\DATA\MotorOutputVariability\Manuscript\hd_img\raw\TEP_boxplot_legend.pdf';
% exportgraphics(fig, save_path_pdf, 'ContentType', 'vector', 'BackgroundColor', 'white');
% close all;
% Define the labels for your cells and columns

% % Save table
% peak_names = {'N15', 'P30', 'N45', 'P60', 'N100'};
% cond_names = {'Rest', 'AO200', 'AO700'};
% num_subjects = 18;
% 
% % 1. Create the initial table with just a Subject ID column
% Subject = (1:num_subjects)';
% T_wide = table(Subject);
% 
% % 2. Loop through each cell (peak) and column (condition) to populate the table
% for p = 1:length(peak_names)
%     for c = 1:length(cond_names)
%         % Create a dynamic column name (e.g., 'N15_Rest')
%         col_name = sprintf('%s_%s', peak_names{p}, cond_names{c});
% 
%         % Extract the specific column from the cell array and add to table
%         T_wide.(col_name) = peaks_final{p}(:, c);
%     end
% end
% 
% % Save as table
% writetable(T_wide, 'TEP_PeakAmps_uV.csv');


%% Supplementary 2: TEP-MEP Correlations

% Assuming MEP_all and peaks_final are loaded in workspace from Sections 1 & 3
peak_names = {'N_{15}', 'P_{30}', 'N_{45}', 'P_{60}', 'N_{100}'};
cond_names = {'Rest', 'AO_{200}', 'AO_{700}'};

num_conds = 3;
num_peaks = 5;

% Figure Setup
fig = figure('Units', 'centimeters', 'Position', [5, 5, 35, 20]);
t = tiledlayout(num_conds, num_peaks, 'TileSpacing', 'compact', 'Padding', 'normal');

% Correlation and Plots
for c = 1:num_conds
    for p = 1:num_peaks
        
        % Extract data for current condition and peak
        x = peaks_final{p}(:, c); % X-axis: TEP Peak (uV)
        y = MEP_all(:, c);        % Y-axis: MEP Amplitude (mV)
        
        % 1. Spearman Correlation
        [rho, pval] = corr(x, y, 'Type', 'Spearman');
        
        % 2. Linear Regression & 95% Confidence Intervals
        mdl = fitlm(x, y);
        x_grid = linspace(min(x), max(x), 100)'; % Smooth x-axis for plotting
        [y_pred, y_ci] = predict(mdl, x_grid);   % Get predictions and CI bounds
        
        % 3. Plotting
        nexttile;
        hold on;
        
        % Plot 95% CI shaded region (Light Grey)
        patch([x_grid; flipud(x_grid)], [y_ci(:,1); flipud(y_ci(:,2))], ...
              [0.85 0.85 0.85], 'EdgeColor', 'none', 'FaceAlpha', 0.7);
          
        % Plot Regression Line (Red)
        plot(x_grid, y_pred, 'r-', 'LineWidth', 1.5);
        
        % Plot Scatter Points (Black)
        scatter(x, y, 25, 'k', 'filled', 'MarkerEdgeColor', 'w', 'LineWidth', 0.5);
        
        hold off;
        
        % Subplot Formatting
        ax          = gca;
        ax.FontName = 'Times New Roman';
        ax.FontSize = 11;
        ax.Box      = 'off';
        ax.TickDir  = 'out';
        
        % Bold title for significant p-values, regular for non-significant
        if pval < 0.05
            title_str = sprintf('\\rho = %.2f | p = %.3f *', rho, pval);
            title(title_str, 'FontSize', 12, 'FontWeight', 'bold');
        else
            title_str = sprintf('\\rho = %.2f | p = %.3f', rho, pval);
            title(title_str, 'FontSize', 11, 'FontWeight', 'normal');
        end
        
        % Outer edge labeling to reduce clutter
        if c == num_conds
            xlabel([peak_names{p} ' Amplitude (\muV)'], 'Interpreter', 'tex');
        end
        
        if p == 1
            ylabel({cond_names{c}, 'MEP (mV)'}, 'Interpreter', 'tex', 'FontWeight', 'bold');
        end
        
    end
end

% --- Main Figure Formatting & Export ---
title(t, 'Correlations: TEP Peak Amplitudes vs. MEP Amplitudes', 'FontName', 'Times New Roman', 'FontSize', 16, 'FontWeight', 'bold');

% save_path_pdf = 'D:\ARKO\DATA\MotorOutputVariability\Manuscript\hd_img\supple\TEP_MEP_Correlations.pdf';
% exportgraphics(fig, save_path_pdf, 'ContentType', 'vector', 'BackgroundColor', 'white');

%% Section 4: Plotting topographical Maps and Cluster-based Permutation done in Brainstorm using GUI

%% Section 5: Variance Curve

clc;

% Initialize Variables
subject_cohort = [1 2 11:17 19:27];
condition_cohort = [1 6 3]; % Rest, AO200, AO700
select_time = [-200 400];
time_matrix_peaks = [15 25; 25 35; 40 50; 55 65; 80 120];

% Plot RVC Curves
[RVC_curve_all, mean_variance, times] = rvc_mov(subject_cohort, condition_cohort, select_time, time_matrix_peaks);

% Export Curve Fig
% fig_curve = gcf;
% exportgraphics(fig_curve, 'D:\ARKO\DATA\MotorOutputVariability\Manuscript\hd_img\RVC_curve.pdf', 'ContentType', 'vector', 'BackgroundColor', 'white');

% Plot Mean Variance
[fig_boxplot, stats_table] = mean_var_mov(RVC_curve_all, times);

% Export Boxplot Fig
% exportgraphics(fig_boxplot, 'D:\ARKO\DATA\MotorOutputVariability\Manuscript\hd_img\raw\RVC_boxplot.pdf', 'ContentType', 'vector', 'BackgroundColor', 'white');

% close all;

%% Section 6: Mean Entropy (ApEn)
clc;

% Variable Initialization
subject_cohort      = [1 2 11:17 19:27];
condition_cohort    = [1 6 3]; % Rest, AO200, AO700
time_matrix         = [-100 -5; 15 100]; % Pre and Post TMS windows
base_path           = 'D:\ARKO\DATA\MotorOutputVariability\Preprocessing_Final\';

[H, stats, fig]     = apen_mov(subject_cohort, condition_cohort, time_matrix, base_path);

% Save Fig
% save_path_pdf       = 'D:\ARKO\DATA\MotorOutputVariability\Manuscript\hd_img\raw\apen_boxplot.pdf';
% exportgraphics(fig, save_path_pdf, 'ContentType', 'vector', 'BackgroundColor', 'white');

%% Section 7: Mean M1 ERSP
clc;

% --- 1. Variable Initialization ---
subject_cohort      = [1 2 11:17 19:27];
condition_cohort    = [1 6 3]; % Rest, AO200, AO700
time_range          = [15 100]; 
fb_matrix           = [4 45; 4 8; 8 13; 13 30; 30 45]; % Row 1: All, Rows 2-5: Target Bands
style               = 'Tubingen';
base_path           = ['D:\ARKO\DATA\MotorOutputVariability\TF_data\', style, '_parameters\'];

% --- 2. Calculate ERSP, Plot, and Run Stats ---
% This function extracts TF data, calculates the mean power across specified 
% time/frequency windows, generates the grouped boxplot, and calculates stats.
[peaks_final, stats_results, fig] = ersp_mov(subject_cohort, condition_cohort, time_range, fb_matrix, base_path);

% --- 3. Export Figure ---
% save_path_pdf       = 'D:\ARKO\DATA\MotorOutputVariability\Manuscript\hd_img\raw\ERSP_dbchange.pdf';
% exportgraphics(fig, save_path_pdf, 'ContentType', 'vector', 'BackgroundColor', 'white');

% Save table
% % Define the labels for your frequency bands and conditions
% band_names = {'theta', 'alpha', 'beta', 'lowgamma'};
% cond_names = {'Rest', 'AO200', 'AO700'};
% num_subjects = 18;
% 
% % 1. Create the initial table with just a Subject ID column
% Subject = (1:num_subjects)';
% T_wide_ersp = table(Subject);
% 
% % 2. Loop through each cell (band) and column (condition) to populate
% for b = 1:length(band_names)
%     for c = 1:length(cond_names)
%         % Create a dynamic column name (e.g., 'alpha_Rest')
%         col_name = sprintf('%s_%s', band_names{b}, cond_names{c});
% 
%         % Extract the specific column from the cell array and add to table
%         T_wide_ersp.(col_name) = peaks_final{b}(:, c);
%     end
% end
% 
% % Save table
% writetable(T_wide_ersp, 'ERSP_MeanAmps_dB.csv');


%% Supplementary 3: ERSP-MEP Correlations

clc;

% --- Configuration ---
% Assumes MEP_all (from Section 1) and peaks_final (ERSP data from Section 7) 
% are already loaded in the workspace.

fb_names   = {'Theta (4-8 Hz)', 'Alpha (8-13 Hz)', 'Beta (13-30 Hz)', 'Low Gamma (30-45 Hz)'};
cond_names = {'Rest', 'AO_{200}', 'AO_{700}'};

% Figure Dimensions: [x, y, width, height] in cm (slightly narrower than the 5-col TEP version)
fig_dimensions = [5, 5, 28, 20]; 

% --- Generate Tiled Correlation Plot ---
% Calls the dedicated function to perform stats and render the 3x4 grid
fig = ersp_mep_corr_mov(peaks_final, MEP_all, fb_names, cond_names, fig_dimensions);

% --- Export Figure ---
 save_path_pdf = 'D:\ARKO\DATA\MotorOutputVariability\Manuscript\hd_img\supple\ERSP_MEP_Correlations.pdf';
 exportgraphics(fig, save_path_pdf, 'ContentType', 'vector', 'BackgroundColor', 'white');

%% Section 8: Neural Firing

clc;
clear;


model_v = readtable('D:\ARKO\DATA\MotorOutputVariability\Scripts_Final\ManuscriptCode\Final_Version\Data.csv');

rest_v_data  = table2array(model_v(:, 14));
ao200_v_data = table2array(model_v(:, 15));
ao700_v_data = table2array(model_v(:, 16));

firing_rate_all = [rest_v_data, ao200_v_data, ao700_v_data];

% Plotting
x_label        = 'Conditions';
y_label        = 'Spikes';
title_name     = 'Population Firing Activity of Layer 5 Neurons';
var_labels     = {'Rest', 'AO_{200}', 'AO_{700}'};
y_range        = [3 15];
fig_dimensions = [10, 10, 14, 16]; % [x_screen, y_screen, width, height] in cm

% Generate Boxplot
boxplot_mov(firing_rate_all, x_label, y_label, title_name, var_labels, y_range, fig_dimensions);
fig = gcf;
hold on;


% save_path_pdf       = 'D:\ARKO\DATA\MotorOutputVariability\Manuscript\hd_img\raw\firing_layer5.pdf';
% exportgraphics(fig, save_path_pdf, 'ContentType', 'vector', 'BackgroundColor', 'white');
