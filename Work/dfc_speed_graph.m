%% Setup and loading

% Script to generate dFC streams for all subjects
clear all; close all; clc;

% Add dFCwalk toolbox to path if not already added
addpath('c:\Codes\Event_Horizon\dFCwalk-main\');

% Define paths and load data
data_path = 'c:\Codes\Event_Horizon\Work\data\';


% Load the data into structures
load("C:\Codes\Event_Horizon\Work\data\young_time_series.mat")
load("C:\Codes\Event_Horizon\Work\data\old_time_series.mat")
load("C:\Codes\Event_Horizon\Work\data\middle_time_series.mat")

% Access the variables loaded (assuming they are named consistently)

%% 
% Load your data
load("C:\Codes\Event_Horizon\Work\data\young_time_series.mat")
load("C:\Codes\Event_Horizon\Work\data\old_time_series.mat")

% Add dFCwalk toolbox to path
addpath('c:\Codes\Event_Horizon\dFCwalk-main\');

% Parameters for dFC calculation
W = 10;        % Window size
lag = 5;       % Shift size (smaller = more overlap)
format = '3D'; % Output format


%% Process Young Group
fprintf('\nProcessing Young subjects...\n');

% Get data dimensions
[n_young_subjects, n_timepoints_young, n_regions_young] = size(young_time_series);
fprintf('Young group: %d subjects, %d timepoints, %d regions\n', ...
    n_young_subjects, n_timepoints_young, n_regions_young);

% Initialize storage for results
young_dfc_speeds = zeros(n_young_subjects, 1);
young_speed_series = cell(n_young_subjects, 1);
young_MC_streams = cell(n_young_subjects, 1);

% Process each young subject
for subj = 1:n_young_subjects
    % Extract this subject's time series
    subj_ts = squeeze(young_time_series(subj, :, :)); % Now [timepoints, regions]
    
    % Create dFC stream and calculate speeds
    dfc_stream = TS2dFCstream(subj_ts, W, lag, format);
    [young_dfc_speeds(subj), young_speed_series{subj}] = dFC_Speeds(dfc_stream, 1);
    
    % calculate MC stream
    young_MC_streams{subj} = dFCstream2MC(dfc_stream, 0);

    % Display progress
    if mod(subj, 10) == 0 || subj == n_young_subjects
        fprintf('Processed young subject %d/%d (speed = %.4f)\n', ...
            subj, n_young_subjects, young_dfc_speeds(subj));
    end
end

%% Process Middle Group
fprintf('\nProcessing Middle subjects...\n');

% Get data dimensions
[n_middle_subjects, n_timepoints_middle, n_regions_middle] = size(middle_time_series);
fprintf('Middle group: %d subjects, %d timepoints, %d regions\n', ...
    n_middle_subjects, n_timepoints_middle, n_regions_middle);

% Initialize storage for results
middle_dfc_speeds = zeros(n_middle_subjects, 1);
middle_speed_series = cell(n_middle_subjects, 1);
middle_MC_streams = cell(n_middle_subjects, 1);

% Process each middle subject
for subj = 1:n_middle_subjects
    % Extract this subject's time series
    subj_ts = squeeze(middle_time_series(subj, :, :)); % Now [timepoints, regions]
    
    % Create dFC stream and calculate speeds
    dfc_stream = TS2dFCstream(subj_ts, W, lag, format);
    [middle_dfc_speeds(subj), middle_speed_series{subj}] = dFC_Speeds(dfc_stream, 1);
    
    % calculate MC stream
    middle_MC_streams{subj} = dFCstream2MC(dfc_stream, 0);

    % Display progress
    if mod(subj, 10) == 0 || subj == n_middle_subjects
        fprintf('Processed middle subject %d/%d (speed = %.4f)\n', ...
            subj, n_middle_subjects, middle_dfc_speeds(subj));
    end
end

%% Process Old Group
fprintf('\nProcessing Old subjects...\n');

% Get data dimensions
[n_old_subjects, n_timepoints_old, n_regions_old] = size(old_time_series);
fprintf('Old group: %d subjects, %d timepoints, %d regions\n', ...
    n_old_subjects, n_timepoints_old, n_regions_old);

% Initialize storage for results
old_dfc_speeds = zeros(n_old_subjects, 1);
old_speed_series = cell(n_old_subjects, 1);
old_MC_streams = cell(n_old_subjects, 1);

% Process each old subject
for subj = 1:n_old_subjects
    % Extract this subject's time series
    subj_ts = squeeze(old_time_series(subj, :, :)); % Now [timepoints, regions]
    
    % Create dFC stream and calculate speeds
    dfc_stream = TS2dFCstream(subj_ts, W, lag, format);
    [old_dfc_speeds(subj), old_speed_series{subj}] = dFC_Speeds(dfc_stream, 1);
    
    % calculate MC stream
    old_MC_streams{subj} = dFCstream2MC(dfc_stream, 0);
    % Display progress
    if mod(subj, 10) == 0 || subj == n_old_subjects
        fprintf('Processed old subject %d/%d (speed = %.4f)\n', ...
            subj, n_old_subjects, old_dfc_speeds(subj));
    end
end

%% 
% test if the distributions are normal
fprintf('\n=== Normality Tests ===\n');
[h_young, p_young] = kstest(young_dfc_speeds);
fprintf('Young group: p-value = %.6f, h = %d (0 = normal, 1 = not normal)\n', ...
    p_young, h_young);
[h_middle, p_middle] = kstest(middle_dfc_speeds);
fprintf('Middle group: p-value = %.6f, h = %d (0 = normal, 1 = not normal)\n', ...
    p_middle, h_middle);    
[h_old, p_old] = kstest(old_dfc_speeds);
fprintf('Old group: p-value = %.6f, h = %d (0 = normal, 1 = not normal)\n', ...
    p_old, h_old);

%%

%% Do a pairwise t-test between different age groups for dFC speeds
fprintf('\n=== Pairwise t-tests between groups ===\n');
[h_young_middle, p_young_middle] = ttest2(young_dfc_speeds, middle_dfc_speeds);
fprintf('Young vs Middle: t-statistic = %.4f, p-value = %.6f\n', ...
    h_young_middle, p_young_middle);
[h_young_old, p_young_old] = ttest2(young_dfc_speeds, old_dfc_speeds);
fprintf('Young vs Old: t-statistic = %.4f, p-value = %.6f\n', ...
    h_young_old, p_young_old);
[h_middle_old, p_middle_old] = ttest2(middle_dfc_speeds, old_dfc_speeds);
fprintf('Middle vs Old: t-statistic = %.4f, p-value = %.6f\n', ...
    h_middle_old, p_middle_old);

%% Do a pairwise t-test between different age groups for dFC speeds seeries
fprintf('\n=== Pairwise t-tests between groups ===\n');
[h_young_middle, p_young_middle] = ttest2(young_speed_series, middle_speed_series);
fprintf('Young vs Middle: t-statistic = %.4f, p-value = %.6f\n', ...
    h_young_middle, p_young_middle);
[h_young_old, p_young_old] = ttest2(young_speed_series, old_speed_series);
fprintf('Young vs Old: t-statistic = %.4f, p-value = %.6f\n', ...
    h_young_old, p_young_old);
[h_middle_old, p_middle_old] = ttest2(middle_speed_series, old_speed_series);
fprintf('Middle vs Old: t-statistic = %.4f, p-value = %.6f\n', ...
    h_middle_old, p_middle_old);


%% Do a krushkal-wallis test between different age groups for dFC speeds
% Combine all dFC speeds and group labels
all_dfc_speeds = [young_dfc_speeds; middle_dfc_speeds; old_dfc_speeds];
group_labels = [repmat({'Young'}, numel(young_dfc_speeds), 1); ...
                repmat({'Middle'}, numel(middle_dfc_speeds), 1); ...
                repmat({'Old'}, numel(old_dfc_speeds), 1)];

% Perform Kruskal-Wallis test
[p_kw, tbl_kw, stats_kw] = kruskalwallis(all_dfc_speeds, group_labels, 'off');
fprintf('\nKruskal-Wallis test across groups: p-value = %.6f\n', p_kw);

% Optionally, perform post-hoc multiple comparisons
if p_kw < 0.05
    fprintf('Significant group differences detected. Running post-hoc tests...\n');
    c_kw = multcompare(stats_kw, 'Display', 'off');
    disp(array2table(c_kw, 'VariableNames', ...
        {'Group1','Group2','LowerCI','Difference','UpperCI','pValue'}));
end

%% krushkal-wallis for group pairwise dFC speed
% Kruskal-Wallis pairwise tests for dFC speeds between groups
group_pairs = {'Young', 'Middle'; 'Young', 'Old'; 'Middle', 'Old'};
speed_data = {young_dfc_speeds, middle_dfc_speeds, old_dfc_speeds};

fprintf('\n=== Pairwise Kruskal-Wallis tests for dFC speeds ===\n');
for i = 1:size(group_pairs, 1)
    % Get indices for the two groups
    idx1 = find(strcmp({'Young','Middle','Old'}, group_pairs{i,1}));
    idx2 = find(strcmp({'Young','Middle','Old'}, group_pairs{i,2}));
    % Combine data and labels
    pair_data = [speed_data{idx1}; speed_data{idx2}];
    pair_labels = [repmat({group_pairs{i,1}}, numel(speed_data{idx1}), 1); ...
                   repmat({group_pairs{i,2}}, numel(speed_data{idx2}), 1)];
    [p, tbl, stats] = kruskalwallis(pair_data, pair_labels, 'off');
    fprintf('%s vs %s: p-value = %.6f, chi2-stat = %.4f, df = %d\n', ...
        group_pairs{i,1}, group_pairs{i,2}, p, tbl{2,5}, tbl{2,3});
end


%%
% Kruskal-Wallis test for typical dFC speeds
all_dfc_speeds = [young_dfc_speeds; middle_dfc_speeds; old_dfc_speeds];
group_labels = [repmat({'Young'}, numel(young_dfc_speeds), 1); ...
                repmat({'Middle'}, numel(middle_dfc_speeds), 1); ...
                repmat({'Old'}, numel(old_dfc_speeds), 1)];

[p_kw, tbl_kw, stats_kw] = kruskalwallis(all_dfc_speeds, group_labels, 'off');
fprintf('\nKruskal-Wallis test across groups (typical speeds): p-value = %.6f\n', p_kw);

if p_kw < 0.05
    fprintf('Significant group differences detected. Running post-hoc tests...\n');
    c_kw = multcompare(stats_kw, 'Display', 'off');
    disp(array2table(c_kw, 'VariableNames', ...
        {'Group1','Group2','LowerCI','Difference','UpperCI','pValue'}));
end

% Kruskal-Wallis test for dFC speed series (all timepoints pooled)
all_speed_series = [vertcat(young_speed_series{:}); ...
                    vertcat(middle_speed_series{:}); ...
                    vertcat(old_speed_series{:})];
group_labels_series = [repmat({'Young'}, numel(vertcat(young_speed_series{:})), 1); ...
                       repmat({'Middle'}, numel(vertcat(middle_speed_series{:})), 1); ...
                       repmat({'Old'}, numel(vertcat(old_speed_series{:})), 1)];

[p_kw_series, tbl_kw_series, stats_kw_series] = kruskalwallis(all_speed_series, group_labels_series, 'off');
fprintf('\nKruskal-Wallis test across groups (speed series): p-value = %.6f\n', p_kw_series);

if p_kw_series < 0.05
    fprintf('Significant group differences detected in speed series. Running post-hoc tests...\n');
    c_kw_series = multcompare(stats_kw_series, 'Display', 'off');
    disp(array2table(c_kw_series, 'VariableNames', ...
        {'Group1','Group2','LowerCI','Difference','UpperCI','pValue'}));
end


%% Save Results and export to CSV
% Save all results to a .mat file
save('dfc_all_results.mat', ...
    'young_dfc_speeds', 'middle_dfc_speeds', 'old_dfc_speeds', ...
    'young_speed_series', 'middle_speed_series', 'old_speed_series', ...
    'young_MC_streams', 'middle_MC_streams', 'old_MC_streams', ...
    'W', 'lag', 'format');

% Export typical dFC speeds to CSV
T = table( ...
    [repmat({'Young'}, numel(young_dfc_speeds), 1); ...
     repmat({'Middle'}, numel(middle_dfc_speeds), 1); ...
     repmat({'Old'}, numel(old_dfc_speeds), 1)], ...
    [young_dfc_speeds; middle_dfc_speeds; old_dfc_speeds], ...
    'VariableNames', {'Group', 'dFC_Speed'});
writetable(T, 'dfc_speeds_summary.csv');

% Optionally, export MC streams and speed series as .mat files for each group
save('young_speed_series_MC.mat', 'young_speed_series', 'young_MC_streams', '-v7.3');
save('middle_speed_series_MC.mat', 'middle_speed_series', 'middle_MC_streams', '-v7.3');
save('old_speed_series_MC.mat', 'old_speed_series', 'old_MC_streams', '-v7.3');

fprintf('\nAll group results saved to dfc_all_results.mat and CSV exported.\n');



%% Test to see the distribution of all subjects speed pooled:
young_speeds_pooled = vertcat(young_speed_series{:});
middle_speeds_pooled = vertcat(middle_speed_series{:}); 
old_speeds_pooled = vertcat(old_speed_series{:});

% print the shapes:
% disp("shape of young" , size(young_speeds_pooled))

%%

%% Display Results Summary
fprintf('\n=== RESULTS SUMMARY ===\n');
fprintf('Young group dFC speeds: %.4f ± %.4f (mean ± std)\n', ...
    mean(young_dfc_speeds), std(young_dfc_speeds));
fprintf('Old group dFC speeds: %.4f ± %.4f (mean ± std)\n', ...
    mean(old_dfc_speeds), std(old_dfc_speeds));

%% Visualize Speed Distributions
figure('Position', [100, 100, 1200, 400]);

% Subplot 1: Box plot comparison
subplot(1, 3, 1);
data_for_boxplot = [young_dfc_speeds; old_dfc_speeds];
groups = [ones(length(young_dfc_speeds), 1); 2*ones(length(old_dfc_speeds), 1)];
boxplot(data_for_boxplot, groups, 'Labels', {'Young', 'Old'});
ylabel('dFC Speed');
title('dFC Speed Distribution by Group');
grid on;

% Subplot 2: Histograms
subplot(1, 3, 2);
histogram(young_dfc_speeds, 'Normalization', 'probability', 'Alpha', 0.7, 'DisplayName', 'Young');
hold on;
histogram(old_dfc_speeds, 'Normalization', 'probability', 'Alpha', 0.7, 'DisplayName', 'Old');
xlabel('dFC Speed');
ylabel('Probability');
title('dFC Speed Histograms');
legend;
grid on;

% Subplot 3: Individual subject speeds
subplot(1, 3, 3);
scatter(ones(length(young_dfc_speeds), 1), young_dfc_speeds, 'o', 'DisplayName', 'Young');
hold on;
scatter(2*ones(length(old_dfc_speeds), 1), old_dfc_speeds, 's', 'DisplayName', 'Old');
errorbar(1, mean(young_dfc_speeds), std(young_dfc_speeds), 'ro', 'LineWidth', 2);
errorbar(2, mean(old_dfc_speeds), std(old_dfc_speeds), 'bs', 'LineWidth', 2);
xlim([0.5, 2.5]);
xticks([1, 2]);
xticklabels({'Young', 'Old'});
ylabel('dFC Speed');
title('Individual Subject dFC Speeds');
legend;
grid on;

%% Statistical Comparison
[h, p, ci, stats] = ttest2(young_dfc_speeds, old_dfc_speeds);
fprintf('\n=== STATISTICAL COMPARISON ===\n');
fprintf('Two-sample t-test results:\n');
fprintf('t-statistic: %.4f\n', stats.tstat);
fprintf('p-value: %.6f\n', p);
fprintf('Degrees of freedom: %d\n', stats.df);
if h
    fprintf('Result: Significant difference (p < 0.05)\n');
else
    fprintf('Result: No significant difference (p >= 0.05)\n');
end

%% Save Results
save('dfc_speeds_results.mat', 'young_dfc_speeds', 'old_dfc_speeds', ...
     'young_speed_series', 'old_speed_series', 'W', 'lag', 'format');
fprintf('\nResults saved to dfc_speeds_results.mat\n');


%% Dfc speed distribution
% Plot mean and standard deviation of dFC speed series across young subjects
all_speeds = cell2mat(cellfun(@(x) x(:)', young_speed_series, 'UniformOutput', false));
min_len = min(cellfun(@length, young_speed_series));
speeds_mat = cell2mat(cellfun(@(x) x(1:min_len)', young_speed_series, 'UniformOutput', false));
mean_speed = mean(speeds_mat, 1);
std_speed = std(speeds_mat, 0, 1);

figure;
% Plot mean as a line, std as a thick, more opaque line
plot(1:min_len, mean_speed, '-b', 'LineWidth', 2); hold on;
plot(1:min_len, mean_speed + std_speed, '-', 'Color', [0 0 1 0.7], 'LineWidth', 4);
plot(1:min_len, mean_speed - std_speed, '-', 'Color', [0 0 1 0.7], 'LineWidth', 4);
xlabel('Timepoint');
ylabel('dFC Speed');
title('Mean dFC Speed Series (Young Group)');
grid on;


%% Plot the median vDFC value for each time point across all subjects per group and show the interqartile as a shaded area
% Calculate median and standard deviation for each time point

% Define your events
events = [ 11  15  19  27  36  74  83  86  98 103 108 125 128 134 138 145 169 177 185];

% Young group plot
figure('Position', [100, 100, 900, 500]);
hold on;
fill([1:min_len, fliplr(1:min_len)], ...
    [young_median + young_std, fliplr(young_median - young_std)], ...
    [0.2 0.6 1], 'FaceAlpha', 0.2, 'EdgeColor', 'none');
plot(1:min_len, young_median, 'Color', [0.2 0.6 1], 'LineWidth', 2, 'DisplayName', 'Young');
% Add event lines
for i = 1:length(events)
    xline(events(i), '--k','color',[1 0 0], 'LineWidth', 0.5, 'Alpha', 0.5);
end
xlabel('Timepoint');
ylabel('dFC Speed');
title('Median dFC Speed Series with Std (Young Group)');
legend('Young Std', 'Young Median');
grid on;
hold off;

% Middle group plot
figure('Position', [100, 100, 900, 500]);
hold on;
fill([1:min_len, fliplr(1:min_len)], ...
    [middle_median + middle_std, fliplr(middle_median - middle_std)], ...
    [0.2 0.8 0.2], 'FaceAlpha', 0.2, 'EdgeColor', 'none');
plot(1:min_len, middle_median, 'Color', [0.2 0.8 0.2], 'LineWidth', 2, 'DisplayName', 'Middle');
% Add event lines
for i = 1:length(events)
    xline(events(i), '--k','color',[1 0 0], 'LineWidth', 0.5, 'Alpha', 0.5);
end
xlabel('Timepoint');
ylabel('dFC Speed');
title('Median dFC Speed Series with Std (Middle Group)');
legend('Middle Std', 'Middle Median');
grid on;
hold off;

% Old group plot  
figure('Position', [100, 100, 900, 500]);
hold on;
fill([1:min_len, fliplr(1:min_len)], ...
    [old_median + old_std, fliplr(old_median - old_std)], ...
    [1 0.4 0.2], 'FaceAlpha', 0.2, 'EdgeColor', 'none');
plot(1:min_len, old_median, 'Color', [1 0.4 0.2], 'LineWidth', 2, 'DisplayName', 'Old');
% Add event lines
for i = 1:length(events)
    xline(events(i), '--k','color',[1 0 0], 'LineWidth', 0.5, 'Alpha', 0.5);
end
xlabel('Timepoint');
ylabel('dFC Speed');
title('Median dFC Speed Series with Std (Old Group)');
legend('Old Std', 'Old Median');
grid on;
hold off;

%% New
% Compute minimum length for all groups
% Since all subjects have same length, no need for min_len calculation
% Just get the length from any subject
series_len = length(young_speed_series{1});

% Young group: median and IQR (simplified)
young_mat = cell2mat(cellfun(@(x) x', young_speed_series, 'UniformOutput', false));
young_median = median(young_mat, 1);
young_q25 = quantile(young_mat, 0.25, 1);
young_q75 = quantile(young_mat, 0.75, 1);

% Middle group: median and IQR (simplified)
middle_mat = cell2mat(cellfun(@(x) x', middle_speed_series, 'UniformOutput', false));
middle_median = median(middle_mat, 1);
middle_q25 = quantile(middle_mat, 0.25, 1);
middle_q75 = quantile(middle_mat, 0.75, 1);

% Old group: median and IQR (simplified)
old_mat = cell2mat(cellfun(@(x) x', old_speed_series, 'UniformOutput', false));
old_median = median(old_mat, 1);
old_q25 = quantile(old_mat, 0.25, 1);
old_q75 = quantile(old_mat, 0.75, 1);

% Plot for Young Group
figure;
fill([1:min_len, fliplr(1:min_len)], [young_q75, fliplr(young_q25)], [0.2 0.6 1], 'FaceAlpha', 0.2, 'EdgeColor', 'none');
hold on;
plot(1:min_len, young_median, 'Color', [0.2 0.6 1], 'LineWidth', 2);
title('Young Group dFC Speed (Median & IQR)');
xlabel('Timepoint'); ylabel('dFC Speed');
grid on; hold off;

% Plot for Middle Group
figure;
fill([1:min_len, fliplr(1:min_len)], [middle_q75, fliplr(middle_q25)], [0.2 0.8 0.2], 'FaceAlpha', 0.2, 'EdgeColor', 'none');
hold on;
plot(1:min_len, middle_median, 'Color', [0.2 0.8 0.2], 'LineWidth', 2);
title('Middle Group dFC Speed (Median & IQR)');
xlabel('Timepoint'); ylabel('dFC Speed');
grid on; hold off;

% Plot for Old Group
figure;
fill([1:min_len, fliplr(1:min_len)], [old_q75, fliplr(old_q25)], [1 0.4 0.2], 'FaceAlpha', 0.2, 'EdgeColor', 'none');
hold on;
plot(1:min_len, old_median, 'Color', [1 0.4 0.2], 'LineWidth', 2);
title('Old Group dFC Speed (Median & IQR)');
xlabel('Timepoint'); ylabel('dFC Speed');
grid on; hold off;
