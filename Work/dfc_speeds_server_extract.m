%% Setup and loading

% Script to generate dFC streams for all subjects
clear all; close all; clc;

% Add dFCwalk toolbox to path if not already added
addpath('c:\Codes\Event_Horizon\dFCwalk-main\');

% Define paths and load data
data_path = 'C:\Datasets\Main\Work_data\time_series_mat';

% import the new data and subject info
resting_desikan = load('c:\Datasets\Main\Work_data\time_series_mat\all_groups_timeseries_resting_desikan.mat');
resting_schaefer = load('c:\Datasets\Main\Work_data\time_series_mat\all_groups_timeseries_resting_schaefer.mat');


% Subject ids
metadata_rst = load('c:\Datasets\Main\Work_data\time_series_mat\metadata_rst.mat');

%%

% % Load the data into structures
% load("C:\Codes\Event_Horizon\Work\data\young_time_series_desikan_all.mat")
% load("C:\Codes\Event_Horizon\Work\data\middle_time_series_desikan_all.mat")
% load("C:\Codes\Event_Horizon\Work\data\old_time_series_desikan_all.mat")

% load this data into structures for updated age groups:
%timeseries_data =
%load("C:\Datasets\Main\timeseries\all_groups_timeseries_desikan.mat"); %  movie watching
% timeseries_data = load("C:\Datasets\Main\Work_data\time_series_mat\all_groups_timeseries_resting_schaefer.mat"); % resting state

% image out dir
timestamp = datestr(now, 'yyyymmdd_HHMMSS');
output_dir = fullfile('C:\Codes\Event_Horizon\Work\data\images\', [timestamp '_result'])
mkdir(output_dir);
% Access the variables loaded (assuming they are named consistently)

%% Get data dimensions for all groups
% [n_young_subjects, n_timepoints_young, n_regions_young] = size(young_time_series);
% [n_middle_subjects, n_timepoints_middle, n_regions_middle] = size(middle_time_series);
% [n_old_subjects, n_timepoints_old, n_regions_old] = size(old_time_series);

% updated:
% [n_young_subjects, n_timepoints_young, n_regions_young] = size(resting_desikan.young_time_series);
% [n_middle_subjects, n_timepoints_middle, n_regions_middle] = size(resting_desikan.middle_time_series);
% [n_old_subjects, n_timepoints_old, n_regions_old] = size(resting_desikan.old_time_series);
% [n_very_old_subjects, n_timepoints_very_old, n_regions_very_old] = size(resting_desikan.very_old_time_series);

% % get all the timeseries into variables:

% young_time_series = resting_desikan.young_time_series;
% % middle_time_series = resting_desikan.middle_time_series;
% % old_time_series = resting_desikan.old_time_series;
% very_old_time_series = resting_desikan.very_old_time_series;

% % import the subject ids and age data
% % sub_info = readtable("C:\Codes\Event_Horizon\Work\data\subjects_age_info.csv");
% sub_info = readtable("C:\Codes\Event_Horizon\Work\data\subjects_young_very_old_age_info.csv"); % for resting state 

% % subject ages
% young_sub_age = sub_info.age(1:n_young_subjects);
% % middle_sub_age = sub_info.age(n_young_subjects+1:n_young_subjects+n_middle_subjects);
% % old_sub_age = sub_info.age(n_young_subjects+n_middle_subjects+1:n_young_subjects+n_middle_subjects+n_old_subjects);
% very_old_age = sub_info.age(end-43:end);


% % print the dimentions
% fprintf('Data dimensions:\n');
% fprintf('Young group: %d subjects, %d timepoints, %d regions\n', n_young_subjects, n_timepoints_young, n_regions_young);
% % fprintf('Middle group: %d subjects, %d timepoints, %d regions\n', n_middle_subjects, n_timepoints_middle, n_regions_middle);
% % fprintf('Old group: %d subjects, %d timepoints, %d regions\n', n_old_subjects, n_timepoints_old, n_regions_old);
% fprintf('Very old group: %d subjects, %d timepoints, %d regions\n', n_very_old_subjects, n_timepoints_very_old, n_regions_very_old);


%% before we proceed lets remove the faulty subs
% young: 29
% old 21 28

% Remove faulty subjects from young and very old groups
% young_time_series(29, :, :) = []; % Remove faulty subject from young group
% very_old_time_series([21, 28], :, :) = []; % Remove faulty subjects from very old group
% % remove the age values of these too
% % Remove the ages of the faulty subjects from the young and very old groups
% young_sub_age(29) = []; % Remove age of faulty subject from young group
% very_old_age([21, 28]) = []; % Remove ages of faulty subjects from very old group


%% Loop for Multiple Window Sizes and Groups - Parallelized Version
% Define different window sizes to test
window_sizes = 4:80; % keep it 4-80 (9-200 Seconds approx)
lag = 1;               % stride
format = '3D';         % series of dfc mats

% Define group information
groups = {'young', 'middle', 'old', 'very_old'};
% groups = {'young', 'very_old'};
time_series_data = {resting_schaefer.young_time_series, resting_schaefer.middle_time_series, resting_schaefer.old_time_series, resting_schaefer.very_old_time_series};
n_subjects = [size(resting_schaefer.young_time_series, 1), size(resting_schaefer.middle_time_series, 1), size(resting_schaefer.old_time_series, 1), size(resting_schaefer.very_old_time_series, 1)];

% time_series_data = {resting_desikan.young_time_series, resting_desikan.middle_time_series, resting_desikan.old_time_series, resting_desikan.very_old_time_series};
% n_subjects = [size(resting_desikan.young_time_series, 1), size(resting_desikan.middle_time_series, 1), size(resting_desikan.old_time_series, 1), size(resting_desikan.very_old_time_series, 1)];

% Initialize storage for results across window sizes and groups
results_all_windows_schaefer = struct();
results_cell_schaefer = cell(length(window_sizes), 1);

% Start parallel pool if not already running
% Close existing pool if it exists
if ~isempty(gcp('nocreate'))
    delete(gcp('nocreate'));
end

% Start a new parallel pool
parpool(2);

% Parallelized loop over window sizes
parfor w_idx = 1:length(window_sizes)
    W = window_sizes(w_idx);
    fprintf('Processing window size W = %d\n', W);
    
    % Initialize temporary storage for this window size
    temp_results = struct();
    
    for g_idx = 1:length(groups)
        group_name = groups{g_idx};
        current_data = time_series_data{g_idx};
        n_subj = n_subjects(g_idx);
        
        % Initialize storage for this group and window size
        dfc_speeds = zeros(n_subj, 1);
        speed_series = cell(n_subj, 1);
        % MC_streams = cell(n_subj, 1);
        
        % Process each subject in current group
        for subj = 1:n_subj
            % Extract this subject's time series
            subj_ts = squeeze(current_data(subj, :, :));
            
            % Create dFC stream and calculate speeds
            dfc_stream = TS2dFCstream(subj_ts, W, lag, format);
            [dfc_speeds(subj), speed_series{subj}] = dFC_Speeds(dfc_stream, 1);
            
            % Calculate MC stream
            %MC_streams{subj} = dFCstream2MC(dfc_stream, 0);
        end
        
        % Store results for this group and window size
        temp_results.([group_name '_dfc_speeds']) = dfc_speeds;
        temp_results.([group_name '_speed_series']) = speed_series;
        %temp_results.([group_name '_MC_streams']) = MC_streams;
    end
    
    % Store temporary results
    results_cell_schaefer{w_idx} = temp_results;
end

% Combine results from parallel processing
for w_idx = 1:length(window_sizes)
    W = window_sizes(w_idx);
    field_name = ['W' num2str(W)];
    results_all_windows.(field_name) = results_cell_schaefer{w_idx};
end

%% Find and replace NaN values in vDFC speeds for all window sizes
% After the parallel processing and before analysis
% Find subjects with NaN values across all window sizes and groups
subjects_to_remove = struct();
group_names = {'young', 'middle', 'old', 'very_old'};

for g = 1:length(group_names)
    group = group_names{g};
    nan_subjects = [];
    
    % Check all window sizes for this group
    for w_idx = 1:length(window_sizes)
        W = window_sizes(w_idx);
        field_name = ['W' num2str(W)];
        speeds_field = [group '_dfc_speeds'];
        
        if isfield(results_all_windows.(field_name), speeds_field)
            data = results_all_windows.(field_name).(speeds_field);
            nan_idx = find(isnan(data));
            nan_subjects = unique([nan_subjects; nan_idx]);
        end
    end
    
    subjects_to_remove.(group) = nan_subjects;
    if ~isempty(nan_subjects)
        fprintf('Group %s: Removing subjects %s due to NaN values\n', group, mat2str(nan_subjects));
    end
end

% update n_subjects after removing NaN subjects
n_subjects_updated = n_subjects;
for g = 1:length(group_names)
    group = group_names{g};
    n_subjects_updated(g) = n_subjects(g) - length(subjects_to_remove.(group));
end

%%

% Save NaN report
%save('nan_replacement_report.mat', 'nan_report');


%% A simple and robust way to test instead of relying heavily on LLMs

% get the all median dfc values for the three window bins
% Ranges
window_bin_ranges = {4:7, 8:24, 25:80};
window_bin_ranges_type = {'short', 'medium', 'long'};
median_data = struct();

for r = 1:numel(window_bin_ranges)
    current_bin_windows = window_bin_ranges{r};
    young_binned_speeds = [];
    middle_binned_speeds = [];
    old_binned_speeds = [];
    very_old_binned_speeds = [];
    for W = current_bin_windows
        field_name = ['W' num2str(W)];
        young_binned_speeds    = [young_binned_speeds    results_all_windows.(field_name).young_dfc_speeds];
        middle_binned_speeds   = [middle_binned_speeds  results_all_windows.(field_name).middle_dfc_speeds];
        old_binned_speeds      = [old_binned_speeds      results_all_windows.(field_name).old_dfc_speeds];
        very_old_binned_speeds = [very_old_binned_speeds results_all_windows.(field_name).very_old_dfc_speeds];
    end
    median_data.(['young_' window_bin_ranges_type{r}]) = young_binned_speeds;
    median_data.(['middle_' window_bin_ranges_type{r}]) = middle_binned_speeds;
    median_data.(['old_' window_bin_ranges_type{r}]) = old_binned_speeds;
    median_data.(['very_old_' window_bin_ranges_type{r}]) = very_old_binned_speeds;
end

%% export this median data struct as a mat file
% median_data_file = fullfile(output_dir, 'dfc_median_data.mat');
% save(median_data_file, 'median_data');


%% Get median vdfc values per sub per window lengths

young_median_vdfc_long = median(median_data.young_long,2);
% middle_median_vdfc_long = median(median_data.middle_long,2);
% old_median_vdfc_long = median(median_data.old_long,2);
very_old_median_vdfc_long = median(median_data.very_old_long,2);

young_median_vdfc_medium = median(median_data.young_medium,2);
% middle_median_vdfc_medium = median(median_data.middle_medium,2);
% old_median_vdfc_medium = median(median_data.old_medium,2);
very_old_median_vdfc_medium = median(median_data.very_old_medium,2);

young_median_vdfc_short = median(median_data.young_short,2);
% middle_median_vdfc_short = median(median_data.middle_short,2);
% old_median_vdfc_short = median(median_data.old_short,2);
very_old_median_vdfc_short = median(median_data.very_old_short,2);
disp("median_calc_success")

%% check the size of all the median vector's lengths
% Check the size of all the median vector's lengths
young_sizes = [length(young_median_vdfc_long), length(young_median_vdfc_medium), length(young_median_vdfc_short)];
% middle_sizes = [length(middle_median_vdfc_long), length(middle_median_vdfc_medium), length(middle_median_vdfc_short)];
% old_sizes = [length(old_median_vdfc_long), length(old_median_vdfc_medium), length(old_median_vdfc_short)];
very_old_sizes = [length(very_old_median_vdfc_long), length(very_old_median_vdfc_medium), length(very_old_median_vdfc_short)];

disp('Sizes of median vectors:');
disp(['Young: ', num2str(young_sizes)]);
% disp(['Middle: ', num2str(middle_sizes)]);
% disp(['Old: ', num2str(old_sizes)]);
disp(['Very Old: ', num2str(very_old_sizes)]);


%% now we plot subject ages and median data
scatter([young_sub_age; old_sub_age],[young_median_vdfc_long; old_median_vdfc_long]);



%% fitting a line age (Young vs Old) vs vdfc
x = [young_sub_age; old_sub_age];
y = [young_median_vdfc_long; old_median_vdfc_long];

mdl = fitlm(x, y);     % Fit linear model
pval = mdl.Coefficients.pValue(2);  % 2nd row: slope coefficient
plot(mdl)              % Automatically plots data and fitted line
xlabel('age')
ylabel('vdFC')
text(mean(x), mean(y), ['p-value: ', num2str(pval)],'FontSize', 12, 'BackgroundColor', 'w')
% 

%% testing for all windows of long 



%% line with age young vs very old

x = [young_sub_age; very_old_age];
y = [young_median_vdfc_long; very_old_median_vdfc_long];

mdl = fitlm(x, y);     % Fit linear model
pval = mdl.Coefficients.pValue(2);  % 2nd row: slope coefficient
plot(mdl)              % Automatically plots data and fitted line
xlabel('age')
ylabel('vdFC')
text(mean(x), mean(y), ['p-value: ', num2str(pval)],'FontSize', 12, 'BackgroundColor', 'w')

 %% line with age young vs very old medium

x = [young_sub_age; very_old_age];
y = [young_median_vdfc_medium; very_old_median_vdfc_medium];

mdl = fitlm(x, y);     % Fit linear model
pval = mdl.Coefficients.pValue(2);  % 2nd row: slope coefficient
plot(mdl)              % Automatically plots data and fitted line
xlabel('age')
ylabel('vdFC')
text(mean(x), mean(y), ['p-value: ', num2str(pval)],'FontSize', 12, 'BackgroundColor', 'w')


%% line with age vs vdfc

x = [young_sub_age; middle_sub_age; old_sub_age ; very_old_age];
y = [young_median_vdfc_long; middle_median_vdfc_long; old_median_vdfc_long; very_old_median_vdfc_long];

mdl = fitlm(x, y);     % Fit linear model
pval = mdl.Coefficients.pValue(2);  % 2nd row: slope coefficient
plot(mdl)              % Automatically plots data and fitted line
xlabel('age')
ylabel('vdFC')
text(mean(x), mean(y), ['p-value: ', num2str(pval)],'FontSize', 12, 'BackgroundColor', 'w')


%%  line with age vs vdfc medium sliding window
clear x y;
x = [young_sub_age; middle_sub_age; old_sub_age ; very_old_age];
y = [young_median_vdfc_medium; middle_median_vdfc_medium; old_median_vdfc_medium; very_old_median_vdfc_medium];

mdl = fitlm(x, y);     % Fit linear model
pval = mdl.Coefficients.pValue(2);  % 2nd row: slope coefficient
plot(mdl)              % Automatically plots data and fitted line
xlabel('age')
ylabel('vdFC')
text(mean(x), mean(y), ['p-value: ', num2str(pval)],'FontSize', 12, 'BackgroundColor', 'w')



%%

