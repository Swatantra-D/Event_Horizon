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
load("C:\Codes\Event_Horizon\Work\data\middle_dfc.mat")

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
fprintf('Processing Young subjects...\n');

% Get data dimensions
[n_young_subjects, n_timepoints, n_regions] = size(young_time_series);
fprintf('Young group: %d subjects, %d timepoints, %d regions\n', ...
    n_young_subjects, n_timepoints, n_regions);

% Initialize storage for results
young_dfc_speeds = zeros(n_young_subjects, 1);  % Typical speeds (median)
young_speed_series = cell(n_young_subjects, 1); % Full speed time series

% Process each young subject
for subj = 1:n_young_subjects
    % Extract this subject's time series
    subj_ts = squeeze(young_time_series(subj, :, :)); % Now [timepoints, regions]
    
    % Verify dimensions are correct
    assert(size(subj_ts, 1) == n_timepoints, 'Wrong timepoint dimension');
    assert(size(subj_ts, 2) == n_regions, 'Wrong region dimension');
    
    % Step 1: Create dFC stream using TS2dFCstream
    dfc_stream = TS2dFCstream(subj_ts, W, lag, format);
    
    % Step 2: Calculate dFC speeds using dFC_Speeds
    [young_dfc_speeds(subj), young_speed_series{subj}] = dFC_Speeds(dfc_stream, 1);
    
    % Display progress
    if mod(subj, 10) == 0 || subj == n_young_subjects
        fprintf('Processed young subject %d/%d (speed = %.4f)\n', ...
            subj, n_young_subjects, young_dfc_speeds(subj));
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

% Process each old subject
for subj = 1:n_old_subjects
    % Extract this subject's time series
    subj_ts = squeeze(old_time_series(subj, :, :)); % Now [timepoints, regions]
    
    % Create dFC stream and calculate speeds
    dfc_stream = TS2dFCstream(subj_ts, W, lag, format);
    [old_dfc_speeds(subj), old_speed_series{subj}] = dFC_Speeds(dfc_stream, 1);
    
    % Display progress
    if mod(subj, 10) == 0 || subj == n_old_subjects
        fprintf('Processed old subject %d/%d (speed = %.4f)\n', ...
            subj, n_old_subjects, old_dfc_speeds(subj));
    end
end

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



%%

