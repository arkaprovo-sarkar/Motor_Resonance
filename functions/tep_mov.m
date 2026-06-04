function [peaks_final, stats_results] = tep_mov(M1_mean, times, subject_cohort, condition_cohort)
% Calculates TEP peaks and runs pairwise statistics.

num_subj = length(subject_cohort);
num_cond = length(condition_cohort);

% Initialize arrays
N15  = zeros(2, num_subj, num_cond);
P30  = zeros(2, num_subj, num_cond);
N45  = zeros(2, num_subj, num_cond);
P60  = zeros(2, num_subj, num_cond);
N100 = zeros(2, num_subj, num_cond);

time_matrix = [15 25; 25 35; 40 50; 55 65; 80 120];

% Peak Extraction
for cond = 1:num_cond
    for subject = 1:num_subj
        y = M1_mean(subject,:,cond); 
        x = times;
        time = x;
        
        % Find peaks in the data
        derivative_signal = diff(y) ./ diff(x); % Derivative of signal
        change_points = find(diff(sign(derivative_signal)) ~= 0) + 1; % Points where derivative (slope) changes sign
        time_of_changes = x(change_points);
        peak_index = find(ismember(x, time_of_changes));
        peak_index = peak_index(x(peak_index) > 10 & x(peak_index) < 130);
        
        N15_flag  = false;
        P30_flag  = false;
        N45_flag  = false;
        P60_flag  = false;
        N100_flag = false;
             
        % Calculate the peaks
        for i = 1:length(peak_index)
            peak_saved = false;
            
            % N15
            if time(peak_index(i)) > time_matrix(1,1) && time(peak_index(i)) < time_matrix(1,2) && N15_flag == false && peak_saved == false && derivative_signal(peak_index(i)-1) < 0  % makes it a trough
                N15(1, subject, cond) =  y(peak_index(i));
                N15(2, subject, cond) =  time(peak_index(i));
                N15_flag = true;
                peak_saved = true;
            elseif N15_flag == false
                target_time = find(x >= time_matrix(1,1) & x<= time_matrix(1,2));
                N15(1, subject, cond) =  mean(y(target_time));
                N15(2, subject, cond) =  0;
            end
            
            % P30
            if time(peak_index(i)) > time_matrix(2,1) && time(peak_index(i)) < time_matrix(2,2) && P30_flag == false && peak_saved == false && derivative_signal(peak_index(i)-1) > 0  % makes it a peak
                P30(1, subject, cond) =  y(peak_index(i));
                P30(2, subject, cond) =  time(peak_index(i));
                P30_flag = true;
                peak_saved = true;
            elseif P30_flag == false
                target_time = find(x >= time_matrix(2,1) & x<= time_matrix(2,2));
                P30(1, subject, cond) =  mean(y(target_time));
                P30(2, subject, cond) =  0;
            end
            
            % N45
            if time(peak_index(i)) > time_matrix(3,1) && time(peak_index(i)) < time_matrix(3,2) && N45_flag == false && peak_saved == false && derivative_signal(peak_index(i)-1) < 0  % makes it a trough
                N45(1, subject, cond) =  y(peak_index(i));
                N45(2, subject, cond) =  time(peak_index(i));
                N45_flag = true;
                peak_saved = true;
            elseif N45_flag == false
                target_time = find(x >= time_matrix(3,1) & x<= time_matrix(3,2));
                N45(1, subject, cond) =  mean(y(target_time));
                N45(2, subject, cond) =  0;
            end
            
            % P60
            if time(peak_index(i)) > time_matrix(4,1) && time(peak_index(i)) < time_matrix(4,2) && P60_flag == false && peak_saved == false && derivative_signal(peak_index(i)-1) > 0  % makes it a peak
                P60(1, subject, cond) =  y(peak_index(i));
                P60(2, subject, cond) =  time(peak_index(i));
                P60_flag = true;
                peak_saved = true;
            elseif P60_flag == false
                target_time = find(x >= time_matrix(4,1) & x<= time_matrix(4,2));
                P60(1, subject, cond) =  mean(y(target_time));
                P60(2, subject, cond) =  0;
            end
            
            % N100
            if time(peak_index(i)) > time_matrix(5,1) && time(peak_index(i)) < time_matrix(5,2) && N100_flag == false && peak_saved == false && derivative_signal(peak_index(i)-1) < 0  % makes it a trough
                N100(1, subject, cond) =  y(peak_index(i));
                N100(2, subject, cond) =  time(peak_index(i));
                N100_flag = true;
                peak_saved = true;
            elseif N100_flag == false
                target_time = find(x >= time_matrix(5,1) & x<= time_matrix(5,2));
                N100(1, subject, cond) =  mean(y(target_time));
                N100(2, subject, cond) =  0;
            end  
        end
    end
end

% Extract peak amplitudes
peaks_N15  = squeeze(N15(1,:,:));
peaks_P30  = squeeze(P30(1,:,:));
peaks_N45  = squeeze(N45(1,:,:));
peaks_P60  = squeeze(P60(1,:,:));
peaks_N100 = squeeze(N100(1,:,:));

peaks = {peaks_N15, peaks_P30, peaks_N45, peaks_P60, peaks_N100};

% Swap to get AO200 before AO700 and remove active
for p = 1:length(peaks)
    dummy = peaks{p}(:,2);
    peaks{p}(:,2) = peaks{p}(:,3);
    peaks{p}(:,3) = dummy;

    if size(peaks{p}, 2) >= 4
        peaks{p}(:,4) = [];
    end
end

peaks_final = peaks(1:5);

% Statistics
num_final_cond = size(peaks_final{1}, 2);
bf_comps       = (factorial(num_final_cond) ./ (factorial(2) * factorial(num_final_cond - 2)));
stats_results  = struct();

for p = 1:5
    target_data = peaks_final{p};
    stats_results(p).p_matrix = zeros(num_final_cond);
    stats_results(p).t_matrix = zeros(num_final_cond);
    stats_results(p).d_matrix = zeros(num_final_cond);
    stats_results(p).z_matrix = zeros(num_final_cond);
    stats_results(p).r_matrix = zeros(num_final_cond);
    
    for i = 1:num_final_cond
        for j = 1:num_final_cond
            if i ~= j % No self comparison
                x = target_data(:, i);
                y = target_data(:, j);
                
                norm_check = (lillietest(x) == 0) && (lillietest(y) == 0); % 1 if normal, 0 if not 
                
                if norm_check
                    [~, p_val, ~, st] = ttest(x, y, 'alpha', 0.05); % paired t test for parametric
                    stats_results(p).p_matrix(i, j) = p_val * bf_comps;
                    stats_results(p).t_matrix(i, j) = round(st.tstat, 4);
                    effect = meanEffectSize(x, y, 'Paired', true, 'Effect', "cohen");
                    stats_results(p).d_matrix(i, j) = round(effect.Effect, 4); % Cohen's D
                else
                    [p_val, ~, st] = signrank(x, y, 'alpha', 0.05); % for non parametric
                    stats_results(p).p_matrix(i, j) = p_val * bf_comps;
                    stats_results(p).z_matrix(i, j) = round(st.zval, 3);
                    stats_results(p).r_matrix(i, j) = round(abs(st.zval)/sqrt(num_subj), 3); % effect size
                end
            end
        end
    end
end
end