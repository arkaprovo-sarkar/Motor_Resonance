function [] = waveplot_mov(TEP_data, selected_time, error_bar)

colour_matrix =  [2 197 247; % Rest
                  252 108 133; % AO 200
                  254 191 4];  % AO 700
bar_colours = colour_matrix./255; % Convert RGB values to range [0, 1]


% SEM
standard_error = zeros(size(TEP_data,1), size(TEP_data,2));
for i = 1:size(TEP_data, 3)
    standard_error(i,:) = std(TEP_data(:,:,i))./sqrt(size(TEP_data,1));
end

M1_TEP_subavg = squeeze(mean(TEP_data, 1));

figure;
for i =1:size(TEP_data, 3)
    plot(selected_time, M1_TEP_subavg(:,i), 'Color',bar_colours(i,:), 'LineWidth',1.5);    
    hold on;
    lineProps = {'-','color',bar_colours(i,:),'markerfacecolor',bar_colours(i,:)};
    if error_bar
        shadedErrorBar(selected_time, M1_TEP_subavg(:, i), standard_error(i,:), lineProps , 1);
        hold on;
    end
end

fig = gcf;
% Add labels and legend
ylim([-7 6])
xlim([-100 250])
yLimits = get(gca,'YLim');
patch([-5 12 12 -5], [-7 -7 6 6], [0.7, 0.7, 0.7]*1.1, 'EdgeColor', 'none', 'FaceAlpha', 1);  % Grey shading
line([0 0], yLimits, 'Color', 'r', 'LineStyle', '--', 'LineWidth', 2);
xlabel('Time (ms)', 'FontSize', 12);
ylabel('Amplitude (µV)','FontSize', 12 );
title('M1 TEPs', 'FontSize', 14);
if ~error_bar
    legend('Rest', 'AO_2_0_0', 'AO_7_0_0', '', 'TMS Pulse');
end

set(gca, 'FontSize', 14);
fontname("Times New Roman")

hold off

% save_path = "D:\ARKO\DATA\ICCN_poster\avgTEPM1.jpeg";
% save_path = 'D:\ARKO\DATA\MotorOutputVariability\Final_Images\TEP\TEP_legends.jpeg';
% exportgraphics(gcf, save_path, 'BackgroundColor', 'white', 'Resolution', 660);

fig = gcf;
ax = gca;
% 2. Set strict figure dimensions (e.g., 9 cm wide by 7 cm tall for a single column)
fig.Units = 'centimeters';
fig.Position = [10, 10, 18, 12]; % [x_screen_pos, y_screen_pos, width, height]
% 3. Clean up the aesthetics
fontname("Times New Roman");
ax.FontSize = 12; % Standard journal font size (usually 8-10 pt)
title('M1 TEPs', 'FontSize', 14)
ax.LineWidth = 1.2; % Make the axes lines a bit bolder
ax.Box = 'off'; % Removes the top and right borders for a cleaner look
ax.TickDir = 'out'; % Points tick marks outward, standard for publications

