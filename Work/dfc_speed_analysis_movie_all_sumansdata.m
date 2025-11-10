%% Setup and loading

% Script to generate dFC streams for all subjects
clear all; close all; clc;

% Add dFCwalk toolbox to path if not already added
addpath('c:\Codes\Event_Horizon\dFCwalk-main\');

% Define paths and load data
data_path = 'C:\Datasets\Main\Work_data\time_series_mat';

% import the new data and subject info
% movie_aal = load("C:\Datasets\Main\Work_data\time_series_mat\all_groups_timeseries_movie_aal.mat");
% movie_schaefer = load("C:\Datasets\Main\Work_data\time_series_mat\all_groups_timeseries_movie_schaefer.mat");

% movie watching data

% new data from suman saha
movie_aal = load("C:\Datasets\Main\camcan_preproc_data_suman\movie_sorted.mat");
movie_aal_dtd = load("C:\Datasets\Main\sumans_data\timeseries_115_suman_movie_detrended.mat");
% Subject ids
smt_aal = load("C:\Datasets\Main\camcan_preproc_data_suman\smt_sorted.mat");
rst_aal = load("C:\Datasets\Main\camcan_preproc_data_suman\rest_sorted.mat");
% metadata_rst = load('c:\Datasets\Main\Work_data\time_series_mat\metadata_rst.mat'); % for now we use the same subjects

%%

% % Load the data into structures
% load("C:\Codes\Event_Horizon\Work\data\young_time_series_aal_all.mat")
% load("C:\Codes\Event_Horizon\Work\data\middle_time_series_aal_all.mat")
% load("C:\Codes\Event_Horizon\Work\data\old_time_series_aal_all.mat")

% load this data into structures for updated age groups:
%timeseries_data =
%load("C:\Datasets\Main\timeseries\all_groups_timeseries_aal.mat"); %  movie watching
% timeseries_data = load("C:\Datasets\Main\Work_data\time_series_mat\all_groups_timeseries_movie_schaefer.mat"); % movie state

% image out dir
timestamp = datestr(now, 'yyyymmdd_HHMMSS');
output_dir = fullfile('C:\Datasets\Main\results', [timestamp 'mv_result'])
mkdir(output_dir);
% Access the variables loaded (assuming they are named consistently)


vdfc_folder = 'C:\Datasets\Main\vdfc_variables\';
%% Get data dimensions for all groups
% [n_young_subjects, n_timepoints_young, n_regions_young] = size(young_time_series);
% [n_middle_subjects, n_timepoints_middle, n_regions_middle] = size(middle_time_series);
% [n_old_subjects, n_timepoints_old, n_regions_old] = size(old_time_series);

% updated:
% [n_young_subjects, n_timepoints_young, n_regions_young] = size(movie_aal.young_time_series);
% [n_middle_subjects, n_timepoints_middle, n_regions_middle] = size(movie_aal.middle_time_series);
% [n_old_subjects, n_timepoints_old, n_regions_old] = size(movie_aal.old_time_series);
% [n_very_old_subjects, n_timepoints_very_old, n_regions_very_old] = size(movie_aal.very_old_time_series);

% % get all the timeseries into variables:

% young_time_series = movie_aal.young_time_series;
% % middle_time_series = movie_aal.middle_time_series;
% % old_time_series = movie_aal.old_time_series;
% very_old_time_series = movie_aal.very_old_time_series;

% % import the subject ids and age data
% sub_info = readtable("C:\Codes\Event_Horizon\Work\data\subjects_age_info.csv");
% sub_info = readtable("C:\Codes\Event_Horizon\Work\data\subjects_young_very_old_age_info.csv"); % for movie state 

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
%% nans
%% Find NaNs within all timeseries
movie_aal = smt_aal;
%% Find NaN values by region across all subjects
fprintf('\n=== NaN VALUES BY BRAIN REGION ===\n');

% Get total number of regions from first subject
n_regions = size(movie_aal.movie_sorted{1, 2}, 2);
region_nan_counts = zeros(n_regions, 1);

% Count NaNs per region across all subjects
for i = 1:size(movie_aal.movie_sorted, 1)
    ts = movie_aal.movie_sorted{i, 2};
    for region = 1:n_regions
        region_nan_counts(region) = region_nan_counts(region) + sum(isnan(ts(:, region)));
    end
end

% Display regions with NaN values
fprintf('Regions with NaN values:\n');
fprintf('Region\tNaN Count\n');
for region = 1:n_regions
    if region_nan_counts(region) > 0
        fprintf('%d\t%d\n', region, region_nan_counts(region));
    end
end

fprintf('\nTotal regions with NaN values: %d/%d\n', sum(region_nan_counts > 0), n_regions);
%%
%% Find NaN values by region across all subjects
fprintf('\n=== NaN VALUES BY BRAIN REGION ===\n');

% Get total number of regions from first subject
n_regions = size( rst_aal.rest_sorted{1, 2}, 2);
region_nan_counts = zeros(n_regions, 1);

% Count NaNs per region across all subjects
for i = 1:size( rst_aal.rest_sorted, 1)
    ts =  rst_aal.rest_sorted{i, 2};
    for region = 1:n_regions
        region_nan_counts(region) = region_nan_counts(region) + sum(isnan(ts(:, region)));
    end
end

% Display regions with NaN values
fprintf('Regions with NaN values:\n');
fprintf('Region\tNaN Count\n');
for region = 1:n_regions
    if region_nan_counts(region) > 0
        fprintf('%d\t%d\n', region, region_nan_counts(region));
    end
end

fprintf('\nTotal regions with NaN values: %d/%d\n', sum(region_nan_counts > 0), n_regions);

%%


%% just renaming as aal for minimal code edits for now
% movie_aal = movie_aal;

%% remove region 109 cerebellum needs to be removed from subjects since its NaN
for i = 1:size(movie_aal.movie_sorted, 1)
    movie_aal.movie_sorted{i, 2}(:, 109) = [];
end

fprintf('Column 109 removed from all %d timeseries matrices\n', size(movie_aal.movie_sorted, 1));
%%
for i = 1:size(rst_aal.rest_sorted, 1)
    rst_aal.rest_sorted{i, 2}(:, 109) = [];
end
for i = 1:size(smt_aal.smt_sorted, 1)
    smt_aal.smt_sorted{i, 2}(:, 109) = [];
end

%% timeseries data 
time_series_data = movie_aal.movie_sorted(:,2);
% time_series_data_smt = smt_aal.smt_sorted(:,2);
% time_series_data_rst = rst_aal.rest_sorted(:,2);

%% export timeseries
output_path = "C:\Datasets\Main\sumans_data";
% save(fullfile(output_path, 'timeseries_115_suman_movie.mat'),'time_series_data');
save(fullfile(output_path, 'timeseries_115_suman_rst.mat'),'time_series_data_rst');
save(fullfile(output_path, 'timeseries_115_suman_smt.mat'),'time_series_data_smt');
%% create the four age groups time series and age vectors
% S = movie_aal.movie_sorted;

% % Extract basic data (assuming cell array format)
% subj_ids = S(:,1);
% ts_cells = S(:,2);
% ages = cell2mat(S(:,end));

% % Define age groups
% young_mask = ages >= 18 & ages <= 34;
% middle_mask = ages >= 35 & ages <= 50;
% old_mask = ages >= 51 & ages <= 65;
% very_old_mask = ages >= 66 & ages <= 88;

% % Simple function to create cell array for each age group instead of stacking
% function out = create_cell_timeseries(ts_data, mask)
%     indices = find(mask);
%     if isempty(indices)
%         out = {};
%         return;
%     end
    
%     n_subjects = length(indices);
    
%     % Initialize output cell array
%     out = cell(n_subjects, 1);
    
%     % Store each subject's timeseries in a cell
%     for i = 1:n_subjects
%         ts = ts_data{indices(i)};
%         if size(ts, 2) > size(ts, 1)  % If regions > timepoints (transposed)
%             ts = ts';
%         end
%         out{i} = ts;  % Store as cell
%     end
% end

% % Create age group cell arrays
% movie_aal.young_time_series = create_cell_timeseries(ts_cells, young_mask);
% movie_aal.middle_time_series = create_cell_timeseries(ts_cells, middle_mask);
% movie_aal.old_time_series = create_cell_timeseries(ts_cells, old_mask);
% movie_aal.very_old_time_series = create_cell_timeseries(ts_cells, very_old_mask);

% % Create metadata in same order as concatenated groups
% all_indices = [find(young_mask); find(middle_mask); find(old_mask); find(very_old_mask)];
% metadata_rst.id = subj_ids(all_indices);
% metadata_rst.age = ages(all_indices);

%%%%%%%%%%%% EDA %%%%%%%%%%%%%%
%% Count NaN values per column per subject for all groups

% groups = {'young', 'middle', 'old', 'very_old'};
% time_series_data = movie_aal.movie_sorted;
% fprintf('\n=== NaN COUNT ANALYSIS ===\n');
% for g = 1:length(groups)
%     data = time_series_data{g};
%     [n_subj, n_time, n_regions] = size(data);
    
%     fprintf('\n%s group (%d subjects, %d timepoints, %d regions):\n', upper(groups{g}), n_subj, n_time, n_regions);
    
%     for subj = 1:n_subj
%         subj_data = squeeze(data(subj, :, :)); % timepoints x regions
%         nan_per_region = sum(isnan(subj_data), 1); % count NaNs per column (region)
%         total_nans = sum(nan_per_region);
        
%         if total_nans > 0
%             fprintf('Subject %d: total NaNs %d, regions with NaNs: %s\n', ...
%                 subj, total_nans, mat2str(find(nan_per_region > 0)));
%         end
%     end
% end



%% Loop for Multiple Window Sizes and Groups - Parallelized Version
% Define different window sizes to test
window_sizes = 4:7; % keep it 4-80 (9-200 Seconds approx)
lag = 1;               % stride
format = '3D';         % series of dfc mats

% Define group information
groups = {'young', 'middle', 'old', 'very_old'};
% groups = {'young', 'very_old'};
% time_series_data = {movie_schaefer.young_time_series, movie_schaefer.middle_time_series, movie_schaefer.old_time_series, movie_schaefer.very_old_time_series};
% n_subjects = [size(movie_schaefer.young_time_series, 1), size(movie_schaefer.middle_time_series, 1), size(movie_schaefer.old_time_series, 1), size(movie_schaefer.very_old_time_series, 1)];

% time_series_data = movie_aal.movie_sorted(:,2);
n_subjects = 645;
% Initialize storage for results across window sizes and groups

results_all_windows = struct();
% results_cell = cell(length(window_sizes), 1);

% Start parallel pool if not already running
% Close existing pool if it exists
if ~isempty(gcp('nocreate'))
    delete(gcp('nocreate'));
end

% Start parallel pool
parpool(4);

% Parallelized loop over window sizes
for w_idx = 1:length(window_sizes)
    W = window_sizes(w_idx);
    fprintf('Processing window size W = %d\n', W);
    
    % Initialize temporary storage for this window size
    temp_results = struct();
    dfc_speeds = zeros(n_subjects, 1);
    speed_series = cell(n_subjects, 1);
    
    % Process each subject
    for subj = 1:n_subjects
        % Extract this subject's time series
        subj_ts = time_series_data{subj};
        
        % Create dFC stream and calculate speeds
        dfc_stream = TS2dFCstream(subj_ts, W, lag, format);
        [dfc_speeds(subj), speed_series{subj}] = dFC_Speeds(dfc_stream, 1);
    end
    
    % Store results (no groups - just all subjects)
    temp_results.all_dfc_speeds = dfc_speeds;
    temp_results.all_speed_series = speed_series;
    
    % Store temporary results in sliced variable
    results_all_windows{w_idx} = temp_results;
end

% Combine results from parallel processing
for w_idx = 1:length(window_sizes)
    W = window_sizes(w_idx);
    field_name = ['W' num2str(W)];
    results_all_windows.(field_name) = results_cell_aal{w_idx};
end

%% save the scefar_results value as a mat file
% Save the results_all_windows struct to a .mat file
% save(fullfile(output_dir, 'results_all_windows_schefar.mat'), 'results_all_windows');

%% Clean up parallel pool
% delete(gcp('nocreate'));
% disp('Parallel processing completed.');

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
        series_field = [group '_speed_series'];
        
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

% Remove subjects with NaN from results_all_windows struct (remove rows)
% for w_idx = 1:length(window_sizes)
%     W = window_sizes(w_idx);
%     field_name = ['W' num2str(W)];
%     for g = 1:length(group_names)
%         group = group_names{g};
%         speeds_field = [group '_dfc_speeds'];
%         series_field = [group '_speed_series'];
%         nan_subjects = subjects_to_remove.(group);
%         if isfield(results_all_windows.(field_name), speeds_field)
%             data = results_all_windows.(field_name).(speeds_field);
%             data(nan_subjects,:) = []; % Remove rows for NaN subjects
%             results_all_windows.(field_name).(speeds_field) = data;
%         end

%         if isfield(results_all_windows.(field_name), series_field)
%             series_data = results_all_windows.(field_name).(series_field);
%             series_data(nan_subjects,:) = []; % Remove rows for NaN subjects
%             results_all_windows.(field_name).(series_field) = series_data;
%         end
%     end
% end

%% update n_subjects and metadata after removing NaN subjects
% update n_subjects after removing NaN subjects
n_subjects_updated = n_subjects;
for g = 1:length(group_names)
    group = group_names{g};
    n_subjects_updated(g) = n_subjects(g) - length(subjects_to_remove.(group));
end

% update the metadata_rst to remove the NaN subjects
all_removed_indices = [];
for g = 1:length(group_names)
    group = group_names{g};
    n_subj = n_subjects(g);
    if g == 1
        start_idx = 1;
    else
        start_idx = sum(n_subjects(1:g-1)) + 1;
    end

    end_idx = sum(n_subjects(1:g));
    group_indices = start_idx:end_idx;
    removed_indices = group_indices(subjects_to_remove.(group));
    all_removed_indices = [all_removed_indices; removed_indices(:)];

end

% Remove the discarded subjects from metadata_rst
fields = fieldnames(metadata_rst);
for f = 1:length(fields)
    field_data = metadata_rst.(fields{f});
    if length(field_data) == sum(n_subjects)
        metadata_rst.(fields{f})(all_removed_indices) = [];
    end
end

disp('NaN replacement and metadata update done.');

%% display the number of subjects of each group in the results_all_windows struct
for g = 1:length(group_names)
    group = group_names{g};
    n_subj = n_subjects_updated(g);
    fprintf('Group %s: %d subjects after NaN removal\n', group, n_subj);
end

%% save the results
% save the scefar_results value as a mat file % fix the name
% Save the results_all_windows struct to a .mat file
save(fullfile(vdfc_folder, 'results_all_windows_mv_aal.mat'), 'results_all_windows');

%% import the data
load("C:\Datasets\Main\vdfc_variables\results_all_windows_mv_aal.mat");
groups = {'young', 'middle', 'old', 'very_old'};

%% get age data

% Get age data for each group and remove ages of subjects that were removed due to NaN values
% Index all subjects other than the removed ones for the young group
% Get valid indices for each group after removing NaN subjects
n_young_subjects = size(results_all_windows.W5.young_dfc_speeds, 1);
n_middle_subjects = size(results_all_windows.W5.middle_dfc_speeds, 1);
n_old_subjects = size(results_all_windows.W5.old_dfc_speeds, 1);
n_very_old_subjects = size(results_all_windows.W5.very_old_dfc_speeds, 1);

% Young group
all_young_indices = 1:n_young_subjects;
young_sub_age = metadata_rst.age(all_young_indices);

% Middle group
middle_start = n_young_subjects + 1;
middle_end = n_young_subjects + n_middle_subjects;
all_middle_indices = middle_start:middle_end;
middle_sub_age = metadata_rst.age(all_middle_indices);

% Old group
old_start = middle_end + 1;
old_end = middle_end + n_old_subjects;
all_old_indices = old_start:old_end;
old_sub_age = metadata_rst.age(all_old_indices);

% Very old group
very_old_start = old_end + 1;
very_old_end = old_end + n_very_old_subjects;
all_very_old_indices = very_old_start:very_old_end;
very_old_age = metadata_rst.age(all_very_old_indices);

% converting to vectors
young_sub_age = young_sub_age(:);
middle_sub_age = middle_sub_age(:);
old_sub_age = old_sub_age(:);
very_old_age = very_old_age(:);

% Convert all age variables to double
young_sub_age = double(young_sub_age(:));
middle_sub_age = double(middle_sub_age(:));
old_sub_age = double(old_sub_age(:));
very_old_age = double(very_old_age(:));

%% get the age data from the metadata_rst table
age_data = struct();
age_data.young = young_sub_age;
age_data.middle = middle_sub_age;
age_data.old = old_sub_age;
age_data.very_old = very_old_age;

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%% A simple and robust way to test instead of relying heavily on LLMs
% 6-15 15-60 60-210 seconds window range
% get the all median dfc values for the three window bins
% Ranges
% window_bin_ranges = {4:8, 9:30, 31:107}; % this one is specifically for movie state since the tr is 1970 milliseconds

% window_bin_ranges_type = {'short', 'medium', 'long'};
% median_data = struct();

% for r = 1:numel(window_bin_ranges)
%     current_bin_windows = window_bin_ranges{r};
%     young_binned_speeds = [];
%     middle_binned_speeds = [];
%     old_binned_speeds = [];
%     very_old_binned_speeds = [];
%     for W = current_bin_windows
%         field_name = ['W' num2str(W)];
%         young_binned_speeds    = [young_binned_speeds    results_all_windows.(field_name).young_dfc_speeds];
%         middle_binned_speeds   = [middle_binned_speeds  results_all_windows.(field_name).middle_dfc_speeds];
%         old_binned_speeds      = [old_binned_speeds      results_all_windows.(field_name).old_dfc_speeds];
%         very_old_binned_speeds = [very_old_binned_speeds results_all_windows.(field_name).very_old_dfc_speeds];
%     end
%     median_data.(['young_' window_bin_ranges_type{r}]) = young_binned_speeds;
%     median_data.(['middle_' window_bin_ranges_type{r}]) = middle_binned_speeds;
%     median_data.(['old_' window_bin_ranges_type{r}]) = old_binned_speeds;
%     median_data.(['very_old_' window_bin_ranges_type{r}]) = very_old_binned_speeds;
% end

%% export this median data struct as a mat file
% median_data_file = fullfile(output_dir, 'dfc_median_data.mat');
% save(median_data_file, 'median_data');


% %% Get median vdfc values per sub per window lengths

% young_median_vdfc_long = median(median_data.young_long,2);
% middle_median_vdfc_long = median(median_data.middle_long,2);
% old_median_vdfc_long = median(median_data.old_long,2);
% very_old_median_vdfc_long = median(median_data.very_old_long,2);

% young_median_vdfc_medium = median(median_data.young_medium,2);
% middle_median_vdfc_medium = median(median_data.middle_medium,2);
% old_median_vdfc_medium = median(median_data.old_medium,2);
% very_old_median_vdfc_medium = median(median_data.very_old_medium,2);

% young_median_vdfc_short = median(median_data.young_short,2);
% middle_median_vdfc_short = median(median_data.middle_short,2);
% old_median_vdfc_short = median(median_data.old_short,2);
% very_old_median_vdfc_short = median(median_data.very_old_short,2);
% disp("median_calc_success")

% %% check the size of all the median vector's lengths
% % Check the size of all the median vector's lengths
% young_sizes = [length(young_median_vdfc_long), length(young_median_vdfc_medium), length(young_median_vdfc_short)];
% middle_sizes = [length(middle_median_vdfc_long), length(middle_median_vdfc_medium), length(middle_median_vdfc_short)];
% old_sizes = [length(old_median_vdfc_long), length(old_median_vdfc_medium), length(old_median_vdfc_short)];
% very_old_sizes = [length(very_old_median_vdfc_long), length(very_old_median_vdfc_medium), length(very_old_median_vdfc_short)];

% disp('Sizes of median vectors:');
% disp(['Young: ', num2str(young_sizes)]);
% disp(['Middle: ', num2str(middle_sizes)]);
% disp(['Old: ', num2str(old_sizes)]);
% disp(['Very Old: ', num2str(very_old_sizes)]);


% %% fitting a line age (Young vs Old) vs vdfc
% x = [young_sub_age; old_sub_age];
% y = [young_median_vdfc_long; old_median_vdfc_long];


% %% fitting to check the age vs vdfc 
% x = [young_sub_age; middle_sub_age; old_sub_age ; very_old_age];
% y = [young_median_vdfc_long; middle_median_vdfc_long; old_median_vdfc_long; very_old_median_vdfc_long];

% % fit a correlation line and show p value
% mdl = fitlm(x, y);     % Fit linear model
% pval = mdl.Coefficients.pValue(2);  % 2nd row: slope coefficient
% figure;               % Create a new figure for the plot
% plot(mdl)              % Automatically plots data and fitted line
% xlabel('age')         % Label for x-axis
% ylabel('vdFC')        % Label for y-axis
% title('Linear Fit of Age vs vdFC') % Title for the plot
% text(mean(x), mean(y), ['p-value: ', num2str(pval)],'FontSize', 12, 'BackgroundColor', 'w')
% % plot(x,y,'o')
% % xlabel('age')
% % ylabel('vdFC')
% % title('age vs vdfc long window')
% % 

% %% line with age young vs very old

% x = [young_sub_age; very_old_age];
% y = [young_median_vdfc_long; very_old_median_vdfc_long];

% mdl = fitlm(x, y);     % Fit linear model
% pval = mdl.Coefficients.pValue(2);  % 2nd row: slope coefficient
% plot(mdl)              % Automatically plots data and fitted line
% xlabel('age')
% ylabel('vdFC')
% text(mean(x), mean(y), ['p-value: ', num2str(pval)],'FontSize', 12, 'BackgroundColor', 'w')

% %% line with age young vs very old medium

% x = [young_sub_age; very_old_age];
% y = [young_median_vdfc_medium; very_old_median_vdfc_medium];

% mdl = fitlm(x, y);     % Fit linear model
% pval = mdl.Coefficients.pValue(2);  % 2nd row: slope coefficient
% plot(mdl)              % Automatically plots data and fitted line
% xlabel('age')
% ylabel('vdFC')
% text(mean(x), mean(y), ['p-value: ', num2str(pval)],'FontSize', 12, 'BackgroundColor', 'w')


% %% line with age vs vdfc

% x = [young_sub_age; middle_sub_age; old_sub_age ; very_old_age];
% y = [young_median_vdfc_long; middle_median_vdfc_long; old_median_vdfc_long; very_old_median_vdfc_long];

% mdl = fitlm(x, y);     % Fit linear model
% pval = mdl.Coefficients.pValue(2);  % 2nd row: slope coefficient
% plot(mdl)              % Automatically plots data and fitted line
% xlabel('age')
% ylabel('vdFC')
% text(mean(x), mean(y), ['p-value: ', num2str(pval)],'FontSize', 12, 'BackgroundColor', 'w')


% %%  line with age vs vdfc medium sliding window
% clear x y;
% x = [young_sub_age; middle_sub_age; old_sub_age ; very_old_age];
% y = [young_median_vdfc_medium; middle_median_vdfc_medium; old_median_vdfc_medium; very_old_median_vdfc_medium];

% mdl = fitlm(x, y);     % Fit linear model
% pval = mdl.Coefficients.pValue(2);  % 2nd row: slope coefficient
% plot(mdl)              % Automatically plots data and fitted line
% xlabel('age')
% ylabel('vdFC')
% text(mean(x), mean(y), ['p-value: ', num2str(pval)],'FontSize', 12, 'BackgroundColor', 'w')

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%






%%  get all of the speed sereis

% 6-15 15-60 60-210 seconds window range
% get the all median dfc values for the three window bins
% Ranges
window_bin_ranges = {4:6, 7:24, 25:85}; % this one is specifically for movie state since the resting tr is 1970 milliseconds

window_bin_ranges_type = {'short(6-15)', 'medium(15-60)', 'long(60-210)'};
speed_series_binned = struct();

for r = 1:numel(window_bin_ranges)
    current_bin_windows = window_bin_ranges{r};
    young_binned_speeds = [];
    middle_binned_speeds = [];
    old_binned_speeds = [];
    very_old_binned_speeds = [];
    for W = current_bin_windows
        field_name = ['W' num2str(W)];
        young_binned_speeds    = [young_binned_speeds    results_all_windows.(field_name).young_speed_series];
        middle_binned_speeds   = [middle_binned_speeds  results_all_windows.(field_name).middle_speed_series];
        old_binned_speeds      = [old_binned_speeds      results_all_windows.(field_name).old_speed_series];
        very_old_binned_speeds = [very_old_binned_speeds results_all_windows.(field_name).very_old_speed_series];
    end
    speed_series_binned.(['young_' window_bin_ranges_type{r}]) = young_binned_speeds;
    speed_series_binned.(['middle_' window_bin_ranges_type{r}]) = middle_binned_speeds;
    speed_series_binned.(['old_' window_bin_ranges_type{r}]) = old_binned_speeds;
    speed_series_binned.(['very_old_' window_bin_ranges_type{r}]) = very_old_binned_speeds;
end

disp("binning done")


%% Merge all rows for speed_series_binned cells for each condition
speed_series_merged = struct();

% Merge all columns per subject for speed_series_binned
for r = 1:numel(window_bin_ranges)
    window_type = window_bin_ranges_type{r};
    
    for g = 1:length(groups)
        group_name = groups{g};
        field_name = [group_name '_' window_type];
        
        if isfield(speed_series_binned, field_name)
            data = speed_series_binned.(field_name);
            n_subj = size(data, 1);
            
            % Merge columns per subject
            merged_data = cell(n_subj, 1);
            for subj = 1:n_subj
                merged_data{subj} = vertcat(data{subj, :});
            end
            
            % Store in new variable
            speed_series_merged.(field_name) = merged_data;
        end
    end
end

disp("Speed series merging completed - new variable created: speed_series_merged");


%% median vdfc values per subject per window bins

% short bins (4-8)
young_median_vdfc_short = cellfun(@median, speed_series_merged.young_short);
middle_median_vdfc_short = cellfun(@median, speed_series_merged.middle_short);
old_median_vdfc_short = cellfun(@median, speed_series_merged.old_short);
very_old_median_vdfc_short = cellfun(@median, speed_series_merged.very_old_short);

% medium bins (8-30)
young_median_vdfc_medium = cellfun(@median, speed_series_merged.young_medium);
middle_median_vdfc_medium = cellfun(@median, speed_series_merged.middle_medium);
old_median_vdfc_medium = cellfun(@median, speed_series_merged.old_medium);
very_old_median_vdfc_medium = cellfun(@median, speed_series_merged.very_old_medium);

% long bins (30-107)
young_median_vdfc_long = cellfun(@median, speed_series_merged.young_long);
middle_median_vdfc_long = cellfun(@median, speed_series_merged.middle_long);
old_median_vdfc_long = cellfun(@median, speed_series_merged.old_long);
very_old_median_vdfc_long = cellfun(@median, speed_series_merged.very_old_long);

disp("median vdfc from speed series done")

%% a bare eyed visualization of age vs vdfc for all window bins with simple scatter plots

% short window
figure;
x = [young_sub_age; middle_sub_age; old_sub_age ; very_old_age];
y = [young_median_vdfc_short; middle_median_vdfc_short; old_median_vdfc_short; very_old_median_vdfc_short];
scatter(x,y)
xlabel("Age")
ylabel("vdFC")
saveas(gcf, fullfile(output_dir, 'short_window_age_vs_vdfc_scatter_movie_aal.png'));

% medium window
figure;
x = [young_sub_age; middle_sub_age; old_sub_age ; very_old_age];
y = [young_median_vdfc_medium; middle_median_vdfc_medium; old_median_vdfc_medium; very_old_median_vdfc_medium];

scatter(x,y)
xlabel("Age")
ylabel("vdFC")
saveas(gcf, fullfile(output_dir, 'medium_window_age_vs_vdfc_scatter_movie_aal.png'));

% long window
figure;
x = [young_sub_age; middle_sub_age; old_sub_age ; very_old_age];
y = [young_median_vdfc_long; middle_median_vdfc_long; old_median_vdfc_long; very_old_median_vdfc_long];

scatter(x,y)
xlabel("Age")
ylabel("vdFC")
saveas(gcf, fullfile(output_dir, 'long_window_age_vs_vdfc_scatter_movie_aal.png'));

disp("All top plots saved successfully");

%% now fit correlation lines for all the three window bins

% Short window
figure;
x = [young_sub_age; middle_sub_age; old_sub_age ; very_old_age];
y = [young_median_vdfc_short; middle_median_vdfc_short; old_median_vdfc_short; very_old_median_vdfc_short];
mdl_short = fitlm(x, y);
pval_short = mdl_short.Coefficients.pValue(2);
plot(mdl_short)
xlabel('Age (years)')
ylabel('vdFC Speed')
title('Short Window (6-15 sec): Age vs vdFC Speed')
text(mean(x), mean(y), ['p-value: ', num2str(pval_short, '%.4f')],'FontSize', 12, 'BackgroundColor', 'w')
saveas(gcf, fullfile(output_dir, 'short_window_age_vs_vdfc_fit_all_groups_aal.png'))

% Medium window
figure;
x = [young_sub_age; middle_sub_age; old_sub_age ; very_old_age];
y = [young_median_vdfc_medium; middle_median_vdfc_medium; old_median_vdfc_medium; very_old_median_vdfc_medium];
mdl_medium = fitlm(x, y);
pval_medium = mdl_medium.Coefficients.pValue(2);
plot(mdl_medium)
xlabel('Age (years)')
ylabel('vdFC Speed')
title('Medium Window (15-60 sec): Age vs vdFC Speed')
text(mean(x), mean(y), ['p-value: ', num2str(pval_medium, '%.4f')],'FontSize', 12, 'BackgroundColor', 'w')
saveas(gcf, fullfile(output_dir, 'medium_window_age_vs_vdfc_fit_all_groups.png'))

% Long window
figure;
x = [young_sub_age; middle_sub_age; old_sub_age ; very_old_age];
y = [young_median_vdfc_long; middle_median_vdfc_long; old_median_vdfc_long; very_old_median_vdfc_long];
mdl_long = fitlm(x, y);
pval_long = mdl_long.Coefficients.pValue(2);
plot(mdl_long)
xlabel('Age (years)')
ylabel('vdFC Speed')
title('Long Window (60-210 sec): Age vs vdFC Speed')
text(mean(x), mean(y), ['p-value: ', num2str(pval_long, '%.4f')],'FontSize', 12, 'BackgroundColor', 'w')
saveas(gcf, fullfile(output_dir, 'long_window_age_vs_vdfc_fit_all_groups.png'))

%% show the slopes of all the three window bins
slope_short = mdl_short.Coefficients.Estimate(2);
slope_medium = mdl_medium.Coefficients.Estimate(2);
slope_long = mdl_long.Coefficients.Estimate(2);

% ex

%% Calculate and display correlation coefficients for all three window bins

% Short window correlation
x_short = [young_sub_age; middle_sub_age; old_sub_age; very_old_age];
y_short = [young_median_vdfc_short; middle_median_vdfc_short; old_median_vdfc_short; very_old_median_vdfc_short];
[r_short, p_short] = corrcoef(x_short, y_short);
corr_short = r_short(1,2);
pval_corr_short = p_short(1,2);

% Medium window correlation
x_medium = [young_sub_age; middle_sub_age; old_sub_age; very_old_age];
y_medium = [young_median_vdfc_medium; middle_median_vdfc_medium; old_median_vdfc_medium; very_old_median_vdfc_medium];
[r_medium, p_medium] = corrcoef(x_medium, y_medium);
corr_medium = r_medium(1,2);
pval_corr_medium = p_medium(1,2);

% Long window correlation
x_long = [young_sub_age; middle_sub_age; old_sub_age; very_old_age];
y_long = [young_median_vdfc_long; middle_median_vdfc_long; old_median_vdfc_long; very_old_median_vdfc_long];
[r_long, p_long] = corrcoef(x_long, y_long);
corr_long = r_long(1,2);
pval_corr_long = p_long(1,2);

% Display correlation results
fprintf('\n=== CORRELATION COEFFICIENTS ===\n');
fprintf('Short window (6-15 sec):   r = %.4f, p = %.4f\n', corr_short, pval_corr_short);
fprintf('Medium window (15-60 sec): r = %.4f, p = %.4f\n', corr_medium, pval_corr_medium);
fprintf('Long window (60-210 sec): r = %.4f, p = %.4f\n', corr_long, pval_corr_long);

% Create a summary table
correlation_summary = table({'Short(6-15)'; 'Medium(15-60)'; 'Long(60-210)'}, ...
                           [corr_short; corr_medium; corr_long], ...
                           [pval_corr_short; pval_corr_medium; pval_corr_long], ...
                           'VariableNames', {'Window_Range', 'Correlation_r', 'P_Value'});

fprintf('\n=== CORRELATION SUMMARY TABLE ===\n');
disp(correlation_summary);

%% export the correlation summary table to a CSV file
correlation_summary_file = fullfile(output_dir, 'correlation_summary_movie.csv');
writetable(correlation_summary, correlation_summary_file);

%% correlation for young vs very old only for all three window bins
% Short window correlation
% Short window correlation (young vs very old only)
x_short = [young_sub_age; very_old_age];
y_short = [young_median_vdfc_short; very_old_median_vdfc_short];
[r_short, p_short] = corrcoef(x_short, y_short);
corr_short = r_short(1,2);
pval_corr_short = p_short(1,2);

% Medium window correlation (young vs very old only)
x_medium = [young_sub_age; very_old_age];
y_medium = [young_median_vdfc_medium; very_old_median_vdfc_medium];
[r_medium, p_medium] = corrcoef(x_medium, y_medium);
corr_medium = r_medium(1,2);
pval_corr_medium = p_medium(1,2);

% Long window correlation (young vs very old only)
x_long = [young_sub_age; very_old_age];
y_long = [young_median_vdfc_long; very_old_median_vdfc_long];
[r_long, p_long] = corrcoef(x_long, y_long);
corr_long = r_long(1,2);
pval_corr_long = p_long(1,2);

% Display correlation results
fprintf('\n=== CORRELATION COEFFICIENTS (Young vs Very Old) ===\n');
fprintf('Short window (6-15 sec):   r = %.4f, p = %.4f\n', corr_short, pval_corr_short);
fprintf('Medium window (15-60 sec): r = %.4f, p = %.4f\n', corr_medium, pval_corr_medium);
fprintf('Long window (60-210 sec): r = %.4f, p = %.4f\n', corr_long, pval_corr_long);

% Create a summary table
correlation_summary = table({'Short(6-15)'; 'Medium(15-60)'; 'Long(60-210)'}, ...
                           [corr_short; corr_medium; corr_long], ...
                           [pval_corr_short; pval_corr_medium; pval_corr_long], ...
                           'VariableNames', {'Window_Range', 'Correlation_r', 'P_Value'});

fprintf('\n=== CORRELATION SUMMARY TABLE (Young vs Very Old) ===\n');
disp(correlation_summary);
%% export the correlation summary table to a CSV file
correlation_summary_file = fullfile(output_dir, 'correlation_summary_young_vs_very_old_movie.csv');
writetable(correlation_summary, correlation_summary_file);

%% plot young and very old only for all three window bins age vs vdfc

% Short window
figure;
scatter(x_short, y_short)
xlabel('Age (years)')
ylabel('vdFC Speed')
title('Short Window (6-15 sec): Age vs vdFC Speed (Young vs Very Old)')
text(mean(x_short), mean(y_short), ['r: ', num2str(corr_short, '%.4f') ', p: ' num2str(pval_corr_short, '%.4f')],'FontSize', 12, 'BackgroundColor', 'w')
saveas(gcf, 'C:\Codes\Event_Horizon\Work\data\images\20250921_184500_result\medium_window_age_vs_vdfc_fit_all_young_very_old.png')


% Medium window
figure;
scatter(x_medium, y_medium)
xlabel('Age (years)')
ylabel('vdFC Speed')
title('Medium Window (15-60 sec): Age vs vdFC Speed (Young vs Very Old)')
text(mean(x_medium), mean(y_medium), ['r: ', num2str(corr_medium, '%.4f') ', p: ' num2str(pval_corr_medium, '%.4f')],'FontSize', 12, 'BackgroundColor', 'w')
saveas(gcf, 'C:\Codes\Event_Horizon\Work\data\images\20250921_184500_result\medium_window_age_vs_vdfc_fit_young_very_old.png')


% Long window
figure;
scatter(x_long, y_long)
xlabel('Age (years)')
ylabel('vdFC Speed')
title('Long Window (60-210 sec): Age vs vdFC Speed (Young vs Very Old)')
text(mean(x_long), mean(y_long), ['r: ', num2str(corr_long, '%.4f') ', p: ' num2str(pval_corr_long, '%.4f')],'FontSize', 12, 'BackgroundColor', 'w')
saveas(gcf, 'C:\Codes\Event_Horizon\Work\data\images\20250921_184500_result\medium_window_age_vs_vdfc_fit_young_very_old.png')


%% close the parallel pool
delete(gcp('nocreate'));
disp('Parallel pool closed.');

%% fit the young vs with a line and plot 
% Fit a linear model for young vs very old
mdl_young_vs_old_short = fitlm(x_short, y_short);
mdl_young_vs_old_medium = fitlm(x_medium, y_medium);
mdl_young_vs_old_long = fitlm(x_long, y_long);

% Model slope values
% Extract model coefficients for slope values
slope_short = mdl_young_vs_old_short.Coefficients.Estimate(2);
slope_medium = mdl_young_vs_old_medium.Coefficients.Estimate(2);
slope_long = mdl_young_vs_old_long.Coefficients.Estimate(2);

% Plot for Short window
figure;


plot(mdl_young_vs_old_short)
xlabel('Age (years)')
ylabel('vdFC Speed')
title('Short Window (6-15 sec): Age vs vdFC Speed (Young vs Very Old)')
text(mean(x_short), mean(y_short), ['p-value: ', num2str(mdl_young_vs_old_short.Coefficients.pValue(2), '%.4f')],'FontSize', 12, 'BackgroundColor', 'w')
saveas(gcf, 'C:\Codes\Event_Horizon\Work\data\images\20250921_184500_result\short_window_fit_young_vs_very_old.png')
hold off

% Plot for Medium window
figure;


plot(mdl_young_vs_old_medium)
xlabel('Age (years)')
ylabel('vdFC Speed')
title('Medium Window (15-60 sec): Age vs vdFC Speed (Young vs Very Old)')
text(mean(x_medium), mean(y_medium), ['p-value: ', num2str(mdl_young_vs_old_medium.Coefficients.pValue(2), '%.4f')],'FontSize', 12, 'BackgroundColor', 'w')
saveas(gcf, 'C:\Codes\Event_Horizon\Work\data\images\20250921_184500_result\medium_window_fit_young_vs_very_old.png')
hold off

% Plot for Long window
figure;

plot(mdl_young_vs_old_long)
xlabel('Age (years)')
ylabel('vdFC Speed')
title('Long Window (60-210 sec): Age vs vdFC Speed (Young vs Very Old)')
text(mean(x_long), mean(y_long), ['p-value: ', num2str(mdl_young_vs_old_long.Coefficients.pValue(2), '%.4f')],'FontSize', 12, 'BackgroundColor', 'w')
saveas(gcf, 'C:\Codes\Event_Horizon\Work\data\images\20250921_184500_result\long_window_fit_young_vs_very_old.png')
hold off


%% movie state vdfc distribution for all window ranges
% the data is in speed_series_merged variable


SpeedsCell_short = {young_speeds_short, middle_speeds_short, old_speeds_short, very_old_speeds_short};
Labels = {'18-34 yrs', '35-50 yrs', '51-65 yrs', '66-88 yrs'};

% Plot short window distributions
% figure;
% histo_short = BuildMultiSpeedHistogram(SpeedsCell_short, Labels, 10, 1);
% title('Short Window (4-6 TR): dFC Speed Distributions');
% saveas(gcf, fullfile(output_dir, 'short_window_speed_distributions_movie.png'));


SpeedsCell_medium = {young_speeds_medium, middle_speeds_medium, old_speeds_medium, very_old_speeds_medium};

% Plot medium window distributions
% figure;
% histo_medium = BuildMultiSpeedHistogram(SpeedsCell_medium, Labels, 50);
% title('Medium Window (7-24 TR): dFC Speed Distributions');
% saveas(gcf, fullfile(output_dir, 'medium_window_speed_distributions_movie.png'));



SpeedsCell_long = {young_speeds_long, middle_speeds_long, old_speeds_long, very_old_speeds_long};

% Plot long window distributions
% figure;
% histo_long = BuildMultiSpeedHistogram(SpeedsCell_long, Labels, 50);
% title('Long Window (25-85 TR): dFC Speed Distributions');
% saveas(gcf, fullfile(output_dir, 'long_window_speed_distributions_movie.png'));

disp('All distribution plots saved successfully');


%% Extract histogram details from BuildMultiSpeedHistogram


% Short window distribution (4-6 TR)
young_speeds_short = vertcat(speed_series_merged.young_short{:});
middle_speeds_short = vertcat(speed_series_merged.middle_short{:});
old_speeds_short = vertcat(speed_series_merged.old_short{:});
very_old_speeds_short = vertcat(speed_series_merged.very_old_short{:});

% Get histogram data without plotting for Short window
SpeedsCell_short = {young_speeds_short, middle_speeds_short, old_speeds_short, very_old_speeds_short};
Labels = {'18-34 yrs', '35-50 yrs', '51-65 yrs', '66-88 yrs'};

% Call function with plotting = 0 to get data only
histo_data_short = BuildMultiSpeedHistogram(SpeedsCell_short, Labels, 30, 0);

% Extract bin centers and counts for Short window
bin_centers_short = histo_data_short(1).BinCenters;  % Same for all groups
young_counts_short = histo_data_short(1).BinCounts;
middle_counts_short = histo_data_short(2).BinCounts;
old_counts_short = histo_data_short(3).BinCounts;
very_old_counts_short = histo_data_short(4).BinCounts;

% Plot with custom styling for Short window
figure;
plot(bin_centers_short, young_counts_short, 'b-', 'LineWidth', 2, 'DisplayName', '18-34 yrs');
hold on;
plot(bin_centers_short, middle_counts_short, 'r-', 'LineWidth', 2, 'DisplayName', '35-50 yrs');
plot(bin_centers_short, old_counts_short, 'g-', 'LineWidth', 2, 'DisplayName', '51-65 yrs');
plot(bin_centers_short, very_old_counts_short, 'm-', 'LineWidth', 2, 'DisplayName', '66-88 yrs');
legend('show');
xlabel('dFC Speed');
ylabel('Frequency Density');
title('Short Window (6-15 sec)');
grid on;

% save the plot to output dir
saveas(gcf, fullfile(output_dir, 'vdfc_distribution_all_groups_short.png'));

%% Get histogram data without plotting for Medium window

% Medium window distribution (7-24 TR)
young_speeds_medium = vertcat(speed_series_merged.young_medium{:});
middle_speeds_medium = vertcat(speed_series_merged.middle_medium{:});
old_speeds_medium = vertcat(speed_series_merged.old_medium{:});
very_old_speeds_medium = vertcat(speed_series_merged.very_old_medium{:});

% merge
SpeedsCell_medium = {young_speeds_medium, middle_speeds_medium, old_speeds_medium, very_old_speeds_medium};
Labels = {'18-34 yrs', '35-50 yrs', '51-65 yrs', '66-88 yrs'};
% Call function with plotting = 0 to get data only
histo_data_medium = BuildMultiSpeedHistogram(SpeedsCell_medium, Labels, 50, 0);

% Extract bin centers and counts for Medium window
bin_centers_medium = histo_data_medium(1).BinCenters;  % Same for all groups
young_counts_medium = histo_data_medium(1).BinCounts;
middle_counts_medium = histo_data_medium(2).BinCounts;
old_counts_medium = histo_data_medium(3).BinCounts;
very_old_counts_medium = histo_data_medium(4).BinCounts;

% Plot with custom styling for Medium window
figure;
plot(bin_centers_medium, young_counts_medium, 'b-', 'LineWidth', 2, 'DisplayName', '18-34 yrs');
hold on;
plot(bin_centers_medium, middle_counts_medium, 'r-', 'LineWidth', 2, 'DisplayName', '35-50 yrs');
plot(bin_centers_medium, old_counts_medium, 'g-', 'LineWidth', 2, 'DisplayName', '51-65 yrs');
plot(bin_centers_medium, very_old_counts_medium, 'm-', 'LineWidth', 2, 'DisplayName', '66-88 yrs');
legend('show');
xlabel('dFC Speed');
ylabel('Frequency Density');
title('Medium Window (15-60 sec)');
grid on;

% save the plot to output dir
saveas(gcf, fullfile(output_dir, 'vdfc_distribution_all_groups_middle.png'));

%% Get histogram data without plotting for Long window

% Long window distribution (25-85 TR)
young_speeds_long = vertcat(speed_series_merged.young_long{:});
middle_speeds_long = vertcat(speed_series_merged.middle_long{:});
old_speeds_long = vertcat(speed_series_merged.old_long{:});
very_old_speeds_long = vertcat(speed_series_merged.very_old_long{:});

% merge
SpeedsCell_long = {young_speeds_long, middle_speeds_long, old_speeds_long, very_old_speeds_long};
Labels = {'18-34 yrs', '35-50 yrs', '51-65 yrs', '66-88 yrs'};
% Call function with plotting = 0 to get data only
histo_data_long = BuildMultiSpeedHistogram(SpeedsCell_long, Labels, 50, 0);

% Extract bin centers and counts for Long window
bin_centers_long = histo_data_long(1).BinCenters;  % Same for all groups
young_counts_long = histo_data_long(1).BinCounts;
middle_counts_long = histo_data_long(2).BinCounts;
old_counts_long = histo_data_long(3).BinCounts;
very_old_counts_long = histo_data_long(4).BinCounts;

% Plot with custom styling for Long window
figure;
plot(bin_centers_long, young_counts_long, 'b-', 'LineWidth', 2, 'DisplayName', '18-34 yrs');
hold on;
plot(bin_centers_long, middle_counts_long, 'r-', 'LineWidth', 2, 'DisplayName', '35-50 yrs');
plot(bin_centers_long, old_counts_long, 'g-', 'LineWidth', 2, 'DisplayName', '51-65 yrs');
plot(bin_centers_long, very_old_counts_long, 'm-', 'LineWidth', 2, 'DisplayName', '66-88 yrs');
legend('show');
xlabel('dFC Speed');
ylabel('Frequency Density');
title('Long Window (60-210 sec)');
grid on;

% save the plot to output dir
saveas(gcf, fullfile(output_dir, 'vdfc_distribution_all_groups_long.png'));

%% komogrov smirnov test for all the three window bins

% Define age group names for easier reference
age_groups = {'young', 'middle', 'old', 'very_old'};
age_group_labels = {'18-34 yrs', '35-50 yrs', '51-65 yrs', '66-88 yrs'};

% Initialize storage for KS test results
ks_results = struct();

%% KS tests for Short window (6-15 sec)
fprintf('\n=== KOLMOGOROV-SMIRNOV TESTS - SHORT WINDOW (6-15 sec) ===\n');
speed_data_short = {young_speeds_short, middle_speeds_short, old_speeds_short, very_old_speeds_short};

% Create comparison matrix for short window
n_groups = length(speed_data_short);
ks_h_short = zeros(n_groups, n_groups);
ks_p_short = zeros(n_groups, n_groups);
ks_stat_short = zeros(n_groups, n_groups);

for i = 1:n_groups
    for j = 1:n_groups
        if i ~= j
            [h, p, ks_stat] = kstest2(speed_data_short{i}, speed_data_short{j});
            ks_h_short(i,j) = h;
            ks_p_short(i,j) = p;
            ks_stat_short(i,j) = ks_stat;
            fprintf('%s vs %s: KS-stat = %.4f, p = %.4f\n', ...
                age_group_labels{i}, age_group_labels{j}, ks_stat, p);
        end
    end
end

% Store results for short window
ks_results.short.h_matrix = ks_h_short;
ks_results.short.p_matrix = ks_p_short;
ks_results.short.stat_matrix = ks_stat_short;

%% KS tests for Medium window (15-60 sec)
fprintf('\n=== KOLMOGOROV-SMIRNOV TESTS - MEDIUM WINDOW (15-60 sec) ===\n');
speed_data_medium = {young_speeds_medium, middle_speeds_medium, old_speeds_medium, very_old_speeds_medium};

% Create comparison matrix for medium window
ks_h_medium = zeros(n_groups, n_groups);
ks_p_medium = zeros(n_groups, n_groups);
ks_stat_medium = zeros(n_groups, n_groups);

for i = 1:n_groups
    for j = 1:n_groups
        if i ~= j
            [h, p, ks_stat] = kstest2(speed_data_medium{i}, speed_data_medium{j});
            ks_h_medium(i,j) = h;
            ks_p_medium(i,j) = p;
            ks_stat_medium(i,j) = ks_stat;
            fprintf('%s vs %s: KS-stat = %.4f, p = %.4f\n', ...
                age_group_labels{i}, age_group_labels{j}, ks_stat, p);
        end
    end
end

% Store results for medium window
ks_results.medium.h_matrix = ks_h_medium;
ks_results.medium.p_matrix = ks_p_medium;
ks_results.medium.stat_matrix = ks_stat_medium;

%% KS tests for Long window (60-210 sec)
fprintf('\n=== KOLMOGOROV-SMIRNOV TESTS - LONG WINDOW (60-210 sec) ===\n');
speed_data_long = {young_speeds_long, middle_speeds_long, old_speeds_long, very_old_speeds_long};

% Create comparison matrix for long window
ks_h_long = zeros(n_groups, n_groups);
ks_p_long = zeros(n_groups, n_groups);
ks_stat_long = zeros(n_groups, n_groups);

for i = 1:n_groups
    for j = 1:n_groups
        if i ~= j
            [h, p, ks_stat] = kstest2(speed_data_long{i}, speed_data_long{j});
            ks_h_long(i,j) = h;
            ks_p_long(i,j) = p;
            ks_stat_long(i,j) = ks_stat;
            fprintf('%s vs %s: KS-stat = %.4f, p = %.4f\n', ...
                age_group_labels{i}, age_group_labels{j}, ks_stat, p);
        end
    end
end

% Store results for long window
ks_results.long.h_matrix = ks_h_long;
ks_results.long.p_matrix = ks_p_long;
ks_results.long.stat_matrix = ks_stat_long;

%% Create summary tables for KS test results

% Short window summary table
comparisons = {};
ks_statistics = [];
p_values = [];
significant = {};

idx = 1;
for i = 1:n_groups
    for j = i+1:n_groups  % Only upper triangle to avoid duplicates
        comparisons{idx} = [age_group_labels{i} ' vs ' age_group_labels{j}];
        ks_statistics(idx) = ks_stat_short(i,j);
        p_values(idx) = ks_p_short(i,j);
        significant{idx} = ks_h_short(i,j);
        idx = idx + 1;
    end
end

ks_summary_short = table(comparisons', ks_statistics', p_values', significant', ...
    'VariableNames', {'Comparison', 'KS_Statistic', 'P_Value', 'Significant'});

% Medium window summary table
comparisons = {};
ks_statistics = [];
p_values = [];
significant = {};

idx = 1;
for i = 1:n_groups
    for j = i+1:n_groups
        comparisons{idx} = [age_group_labels{i} ' vs ' age_group_labels{j}];
        ks_statistics(idx) = ks_stat_medium(i,j);
        p_values(idx) = ks_p_medium(i,j);
        significant{idx} = ks_h_medium(i,j);
        idx = idx + 1;
    end
end

ks_summary_medium = table(comparisons', ks_statistics', p_values', significant', ...
    'VariableNames', {'Comparison', 'KS_Statistic', 'P_Value', 'Significant'});

% Long window summary table
comparisons = {};
ks_statistics = [];
p_values = [];
significant = {};

idx = 1;
for i = 1:n_groups
    for j = i+1:n_groups
        comparisons{idx} = [age_group_labels{i} ' vs ' age_group_labels{j}];
        ks_statistics(idx) = ks_stat_long(i,j);
        p_values(idx) = ks_p_long(i,j);
        significant{idx} = ks_h_long(i,j);
        idx = idx + 1;
    end
end

ks_summary_long = table(comparisons', ks_statistics', p_values', significant', ...
    'VariableNames', {'Comparison', 'KS_Statistic', 'P_Value', 'Significant'});

%% Display summary tables
fprintf('\n=== KS TEST SUMMARY TABLES ===\n');
fprintf('\nShort Window (6-15 sec):\n');
disp(ks_summary_short);

fprintf('\nMedium Window (15-60 sec):\n');
disp(ks_summary_medium);

fprintf('\nLong Window (60-210 sec):\n');
disp(ks_summary_long);

%% Save KS test results to CSV files
writetable(ks_summary_short, fullfile(output_dir, 'ks_test_results_short_window_movie.csv'));
writetable(ks_summary_medium, fullfile(output_dir, 'ks_test_results_medium_window_movie.csv'));
writetable(ks_summary_long, fullfile(output_dir, 'ks_test_results_long_window_movie.csv'));

% Save the complete KS results structure
save(fullfile(output_dir, 'ks_test_results_all_windows_movie.mat'), 'ks_results');

fprintf('\nKS test results saved to CSV files and MAT file.\n');

%% show the box plots for all the three window bins and show the median, interquartile range, and standard deviation as text
figure;

% Prepare data for boxplots
% Create group labels for each data point
young_labels = repmat({'18-34 yrs'}, length(young_speeds_short), 1);
middle_labels = repmat({'35-50 yrs'}, length(middle_speeds_short), 1);
old_labels = repmat({'51-65 yrs'}, length(old_speeds_short), 1);
very_old_labels = repmat({'66-88 yrs'}, length(very_old_speeds_short), 1);

% Short window box plot
subplot(3,1,1);
short_data = [young_speeds_short; middle_speeds_short; old_speeds_short; very_old_speeds_short];
short_groups = [young_labels; middle_labels; old_labels; very_old_labels];
boxplot(short_data, short_groups);
title('Short Window (6-15 sec)');
ylabel('vdFC Speed');
grid on;

% Medium window box plot
subplot(3,1,2);
medium_data = [young_speeds_medium; middle_speeds_medium; old_speeds_medium; very_old_speeds_medium];
medium_groups = [young_labels; middle_labels; old_labels; very_old_labels];
boxplot(medium_data, medium_groups);
title('Medium Window (15-60 sec)');
ylabel('vdFC Speed');
grid on;

% Long window box plot
subplot(3,1,3);
long_data = [young_speeds_long; middle_speeds_long; old_speeds_long; very_old_speeds_long];
long_groups = [young_labels; middle_labels; old_labels; very_old_labels];
boxplot(long_data, long_groups);
title('Long Window (60-210 sec)');
ylabel('vdFC Speed');
grid on;

% Save the boxplot
saveas(gcf, fullfile(output_dir, 'boxplots_all_windows_movie.png'));

%% Calculate and display summary statistics for each window and age group
fprintf('\n=== SUMMARY STATISTICS ===\n');

% Short window statistics
fprintf('\nShort Window (6-15 sec):\n');
fprintf('Group\t\tMedian\t\tIQR\t\tStd Dev\n');
fprintf('18-34 yrs\t%.4f\t\t%.4f\t\t%.4f\n', median(young_speeds_short), iqr(young_speeds_short), std(young_speeds_short));
fprintf('35-50 yrs\t%.4f\t\t%.4f\t\t%.4f\n', median(middle_speeds_short), iqr(middle_speeds_short), std(middle_speeds_short));
fprintf('51-65 yrs\t%.4f\t\t%.4f\t\t%.4f\n', median(old_speeds_short), iqr(old_speeds_short), std(old_speeds_short));
fprintf('66-88 yrs\t%.4f\t\t%.4f\t\t%.4f\n', median(very_old_speeds_short), iqr(very_old_speeds_short), std(very_old_speeds_short));

% Medium window statistics
fprintf('\nMedium Window (15-60 sec):\n');
fprintf('Group\t\tMedian\t\tIQR\t\tStd Dev\n');
fprintf('18-34 yrs\t%.4f\t\t%.4f\t\t%.4f\n', median(young_speeds_medium), iqr(young_speeds_medium), std(young_speeds_medium));
fprintf('35-50 yrs\t%.4f\t\t%.4f\t\t%.4f\n', median(middle_speeds_medium), iqr(middle_speeds_medium), std(middle_speeds_medium));
fprintf('51-65 yrs\t%.4f\t\t%.4f\t\t%.4f\n', median(old_speeds_medium), iqr(old_speeds_medium), std(old_speeds_medium));
fprintf('66-88 yrs\t%.4f\t\t%.4f\t\t%.4f\n', median(very_old_speeds_medium), iqr(very_old_speeds_medium), std(very_old_speeds_medium));

% Long window statistics
fprintf('\nLong Window (60-210 sec):\n');
fprintf('Group\t\tMedian\t\tIQR\t\tStd Dev\n');
fprintf('18-34 yrs\t%.4f\t\t%.4f\t\t%.4f\n', median(young_speeds_long), iqr(young_speeds_long), std(young_speeds_long));
fprintf('35-50 yrs\t%.4f\t\t%.4f\t\t%.4f\n', median(middle_speeds_long), iqr(middle_speeds_long), std(middle_speeds_long));
fprintf('51-65 yrs\t%.4f\t\t%.4f\t\t%.4f\n', median(old_speeds_long), iqr(old_speeds_long), std(old_speeds_long));
fprintf('66-88 yrs\t%.4f\t\t%.4f\t\t%.4f\n', median(very_old_speeds_long), iqr(very_old_speeds_long), std(very_old_speeds_long));

%% Create summary statistics table and save to CSV
% Short window stats table
short_stats = table({'18-34 yrs'; '35-50 yrs'; '51-65 yrs'; '66-88 yrs'}, ...
    [median(young_speeds_short); median(middle_speeds_short); median(old_speeds_short); median(very_old_speeds_short)], ...
    [iqr(young_speeds_short); iqr(middle_speeds_short); iqr(old_speeds_short); iqr(very_old_speeds_short)], ...
    [std(young_speeds_short); std(middle_speeds_short); std(old_speeds_short); std(very_old_speeds_short)], ...
    'VariableNames', {'Age_Group', 'Median', 'IQR', 'Std_Dev'});

% Medium window stats table
medium_stats = table({'18-34 yrs'; '35-50 yrs'; '51-65 yrs'; '66-88 yrs'}, ...
    [median(young_speeds_medium); median(middle_speeds_medium); median(old_speeds_medium); median(very_old_speeds_medium)], ...
    [iqr(young_speeds_medium); iqr(middle_speeds_medium); iqr(old_speeds_medium); iqr(very_old_speeds_medium)], ...
    [std(young_speeds_medium); std(middle_speeds_medium); std(old_speeds_medium); std(very_old_speeds_medium)], ...
    'VariableNames', {'Age_Group', 'Median', 'IQR', 'Std_Dev'});

% Long window stats table
long_stats = table({'18-34 yrs'; '35-50 yrs'; '51-65 yrs'; '66-88 yrs'}, ...
    [median(young_speeds_long); median(middle_speeds_long); median(old_speeds_long); median(very_old_speeds_long)], ...
    [iqr(young_speeds_long); iqr(middle_speeds_long); iqr(old_speeds_long); iqr(very_old_speeds_long)], ...
    [std(young_speeds_long); std(middle_speeds_long); std(old_speeds_long); std(very_old_speeds_long)], ...
    'VariableNames', {'Age_Group', 'Median', 'IQR', 'Std_Dev'});

% Create combined summary statistics table
% Add window type column to each stats table
short_stats.Window_Type = repmat({'Short(6-15)'}, height(short_stats), 1);
medium_stats.Window_Type = repmat({'Medium(15-60)'}, height(medium_stats), 1);
long_stats.Window_Type = repmat({'Long(60-210)'}, height(long_stats), 1);

% Reorder columns to have Window_Type first
short_stats = short_stats(:, {'Window_Type', 'Age_Group', 'Median', 'IQR', 'Std_Dev'});
medium_stats = medium_stats(:, {'Window_Type', 'Age_Group', 'Median', 'IQR', 'Std_Dev'});
long_stats = long_stats(:, {'Window_Type', 'Age_Group', 'Median', 'IQR', 'Std_Dev'});

% Combine all tables
combined_stats = [short_stats; medium_stats; long_stats];

% Save combined statistics table
writetable(combined_stats, fullfile(output_dir, 'summary_stats_all_windows_movie.csv'));


%% 