function [fig] = ersp_mep_corr_mov(peaks_final, MEP_all, fb_names, cond_names, fig_dimensions)
% Calculates Spearman correlations between ERSP band power and MEP amplitudes.
% Plots a 3x4 tiled layout with regression lines and 95% confidence intervals.

num_conds = 3; % Rest, AO200, AO700
num_bands = 4; % Theta, Alpha, Beta, Low Gamma

% --- Figure Setup ---
fig = figure('Units', 'centimeters', 'Position', fig_dimensions, 'Color', 'w'); 
t = tiledlayout(num_conds, num_bands, 'TileSpacing', 'compact', 'Padding', 'normal');

% --- Correlation & Plotting Loop ---
for c = 1:num_conds
    for b = 1:num_bands
        
        % Extract data for current condition and frequency band
        x = peaks_final{b}(:, c); % X-axis: ERSP Power (dB change)
        y = MEP_all(:, c);        % Y-axis: MEP Amplitude (mV)
        
        % 1. Spearman Correlation
        [rho, pval] = corr(x, y, 'Type', 'Spearman');
        
        % 2. Linear Regression & 95% Confidence Intervals
        mdl = fitlm(x, y);
        x_grid = linspace(min(x), max(x), 100)'; % Smooth x-axis for plotting CI
        [y_pred, y_ci] = predict(mdl, x_grid);   % Get predictions and CI bounds
        
        % 3. Plotting
        nexttile;
        hold on;
        
        % Plot 95% CI shaded region (Light Grey)
        patch([x_grid; flipud(x_grid)], [y_ci(:,1); flipud(y_ci(:,2))], ...
              [0.85 0.85 0.85], 'EdgeColor', 'none', 'FaceAlpha', 0.7);
          
        % Plot Regression Line (Red)
        plot(x_grid, y_pred, 'r-', 'LineWidth', 1.5);
        
        % Plot Scatter Points (Black filled with white edge)
        scatter(x, y, 25, 'k', 'filled', 'MarkerEdgeColor', 'w', 'LineWidth', 0.5);
        
        hold off;
        
        % --- 4. Subplot Formatting ---
        ax = gca;
        ax.FontName = 'Times New Roman';
        ax.FontSize = 11;
        ax.Box = 'off';
        ax.TickDir = 'out';
        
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
            % Strip out the frequency range from the name for a cleaner X-label (optional)
            clean_name = strsplit(fb_names{b}, ' ('); 
            xlabel([clean_name{1} ' ERSP (dB)'], 'Interpreter', 'tex');
        end
        
        if b == 1
            ylabel({cond_names{c}, 'MEP (mV)'}, 'Interpreter', 'tex', 'FontWeight', 'bold');
        end
        
    end
end

% --- Main Figure Formatting ---
title(t, 'Correlations: M1 ERSP vs. MEP Amplitudes', 'FontName', 'Times New Roman', 'FontSize', 16, 'FontWeight', 'bold');

end