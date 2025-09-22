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

% movie watching data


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
output_dir = fullfile('C:\Datasets\Main\results', [timestamp 'rst_result'])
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
window_sizes = 4:107; % keep it 4-80 (9-200 Seconds approx)
lag = 1;               % stride
format = '3D';         % series of dfc mats

% Define group information
groups = {'young', 'middle', 'old', 'very_old'};
% groups = {'young', 'very_old'};
% time_series_data = {resting_schaefer.young_time_series, resting_schaefer.middle_time_series, resting_schaefer.old_time_series, resting_schaefer.very_old_time_series};
% n_subjects = [size(resting_schaefer.young_time_series, 1), size(resting_schaefer.middle_time_series, 1), size(resting_schaefer.old_time_series, 1), size(resting_schaefer.very_old_time_series, 1)];

time_series_data = {resting_desikan.young_time_series, resting_desikan.middle_time_series, resting_desikan.old_time_series, resting_desikan.very_old_time_series};
n_subjects = [size(resting_desikan.young_time_series, 1), size(resting_desikan.middle_time_series, 1), size(resting_desikan.old_time_series, 1), size(resting_desikan.very_old_time_series, 1)];

% Initialize storage for results across window sizes and groups
results_all_windows_schaefer = struct();
results_cell_schaefer = cell(length(window_sizes), 1);

results_all_windows = struct();
results_cell = cell(length(window_sizes), 1);

% Start parallel pool if not already running
% Close existing pool if it exists
if ~isempty(gcp('nocreate'))
    delete(gcp('nocreate'));
end

% Start a new parallel pool
parpool(8);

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
    % results_cell_schaefer{w_idx} = temp_results;
    results_cell{w_idx} = temp_results;

    
end

% Combine results from parallel processing
for w_idx = 1:length(window_sizes)
    W = window_sizes(w_idx);
    field_name = ['W' num2str(W)];
    % results_all_windows.(field_name) = results_cell_schaefer{w_idx};
    results_all_windows.(field_name) = results_cell{w_idx};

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
for w_idx = 1:length(window_sizes)
    W = window_sizes(w_idx);
    field_name = ['W' num2str(W)];
    for g = 1:length(group_names)
        group = group_names{g};
        speeds_field = [group '_dfc_speeds'];
        series_field = [group '_speed_series'];
        nan_subjects = subjects_to_remove.(group);
        if isfield(results_all_windows.(field_name), speeds_field)
            data = results_all_windows.(field_name).(speeds_field);
            data(nan_subjects,:) = []; % Remove rows for NaN subjects
            results_all_windows.(field_name).(speeds_field) = data;
        end

        if isfield(results_all_windows.(field_name), series_field)
            series_data = results_all_windows.(field_name).(series_field);
            series_data(nan_subjects,:) = []; % Remove rows for NaN subjects
            results_all_windows.(field_name).(series_field) = series_data;
        end
    end
end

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
% save the scefar_results value as a mat file
% Save the results_all_windows struct to a .mat file
% save(fullfile(output_dir, 'results_all_windows_schefar.mat'), 'results_all_windows');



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




%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%% A simple and robust way to test instead of relying heavily on LLMs
% 6-15 15-60 60-210 seconds window range
% get the all median dfc values for the three window bins
% % Ranges
% window_bin_ranges = {4:8, 9:30, 31:107}; % this one is specifically for resting state since the tr is 1970 milliseconds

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

% %% export this median data struct as a mat file
% % median_data_file = fullfile(output_dir, 'dfc_median_data.mat');
% % save(median_data_file, 'median_data');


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
window_bin_ranges = {4:8, 9:30, 31:107}; % this one is specifically for resting state since the tr is 1970 milliseconds

window_bin_ranges_type = {'short', 'medium', 'long'};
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
saveas(gcf, fullfile(output_dir, 'short_window_age_vs_vdfc_scatter_all_groups_scatter.png'));

% medium window
figure;
x = [young_sub_age; middle_sub_age; old_sub_age ; very_old_age];
y = [young_median_vdfc_medium; middle_median_vdfc_medium; old_median_vdfc_medium; very_old_median_vdfc_medium];
scatter(x,y)
xlabel("Age")
ylabel("vdFC")
saveas(gcf, fullfile(output_dir, 'medium_window_age_vs_vdfc_scatter_all_groups_scatter.png'));

% long window
figure;
x = [young_sub_age; middle_sub_age; old_sub_age ; very_old_age];
y = [young_median_vdfc_long; middle_median_vdfc_long; old_median_vdfc_long; very_old_median_vdfc_long];
scatter(x,y)
xlabel("Age")
ylabel("vdFC")
saveas(gcf, fullfile(output_dir, 'long_window_age_vs_vdfc_scatter_all_groups_scatter.png'));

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
title('Short Window (4-8): Age vs vdFC Speed')
text(mean(x), mean(y), ['p-value: ', num2str(pval_short, '%.4f')],'FontSize', 12, 'BackgroundColor', 'w')
saveas(gcf, fullfile(output_dir, 'short_window_age_vs_vdfc_fit_all_groups.png'))

% Medium window
figure;
x = [young_sub_age; middle_sub_age; old_sub_age ; very_old_age];
y = [young_median_vdfc_medium; middle_median_vdfc_medium; old_median_vdfc_medium; very_old_median_vdfc_medium];
mdl_medium = fitlm(x, y);
pval_medium = mdl_medium.Coefficients.pValue(2);
plot(mdl_medium)
xlabel('Age (years)')
ylabel('vdFC Speed')
title('Medium Window (9-30): Age vs vdFC Speed')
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
title('Long Window (31-107): Age vs vdFC Speed')
text(mean(x), mean(y), ['p-value: ', num2str(pval_long, '%.4f')],'FontSize', 12, 'BackgroundColor', 'w')
saveas(gcf, fullfile(output_dir, 'long_window_age_vs_vdfc_fit_all_groups.png'))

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
fprintf('Short window (4-8 TR):   r = %.4f, p = %.4f\n', corr_short, pval_corr_short);
fprintf('Medium window (9-30 TR): r = %.4f, p = %.4f\n', corr_medium, pval_corr_medium);
fprintf('Long window (31-107 TR): r = %.4f, p = %.4f\n', corr_long, pval_corr_long);

% Create a summary table
correlation_summary = table({'Short (4-8)'; 'Medium (9-30)'; 'Long (31-107)'}, ...
                           [corr_short; corr_medium; corr_long], ...
                           [pval_corr_short; pval_corr_medium; pval_corr_long], ...
                           'VariableNames', {'Window_Range', 'Correlation_r', 'P_Value'});

fprintf('\n=== CORRELATION SUMMARY TABLE ===\n');
disp(correlation_summary);

%% export the correlation summary table to a CSV file
correlation_summary_file = fullfile(output_dir, 'correlation_summary_resting.csv');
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
fprintf('Short window (4-8 TR):   r = %.4f, p = %.4f\n', corr_short, pval_corr_short);
fprintf('Medium window (9-30 TR): r = %.4f, p = %.4f\n', corr_medium, pval_corr_medium);
fprintf('Long window (31-107 TR): r = %.4f, p = %.4f\n', corr_long, pval_corr_long);

% Create a summary table
correlation_summary = table({'Short (4-8)'; 'Medium (9-30)'; 'Long (31-107)'}, ...
                           [corr_short; corr_medium; corr_long], ...
                           [pval_corr_short; pval_corr_medium; pval_corr_long], ...
                           'VariableNames', {'Window_Range', 'Correlation_r', 'P_Value'});

fprintf('\n=== CORRELATION SUMMARY TABLE (Young vs Very Old) ===\n');
disp(correlation_summary);
%% export the correlation summary table to a CSV file
correlation_summary_file = fullfile(output_dir, 'correlation_summary_young_vs_very_old_resting.csv');
writetable(correlation_summary, correlation_summary_file);

%% plot young and very old only for all three window bins age vs vdfc

% Short window
figure;
scatter(x_short, y_short)
xlabel('Age (years)')
ylabel('vdFC Speed')
title('Short Window (4-8): Age vs vdFC Speed (Young vs Very Old)')
text(mean(x_short), mean(y_short), ['r: ', num2str(corr_short, '%.4f') ', p: ' num2str(pval_corr_short, '%.4f')],'FontSize', 12, 'BackgroundColor', 'w')
saveas(gcf, 'C:\Codes\Event_Horizon\Work\data\images\20250921_184500_result\medium_window_age_vs_vdfc_fit_all_young_very_old.png')


% Medium window
figure;
scatter(x_medium, y_medium)
xlabel('Age (years)')
ylabel('vdFC Speed')
title('Medium Window (9-30): Age vs vdFC Speed (Young vs Very Old)')
text(mean(x_medium), mean(y_medium), ['r: ', num2str(corr_medium, '%.4f') ', p: ' num2str(pval_corr_medium, '%.4f')],'FontSize', 12, 'BackgroundColor', 'w')
saveas(gcf, 'C:\Codes\Event_Horizon\Work\data\images\20250921_184500_result\medium_window_age_vs_vdfc_fit_young_very_old.png')


% Long window
figure;
scatter(x_long, y_long)
xlabel('Age (years)')
ylabel('vdFC Speed')
title('Long Window (31-107): Age vs vdFC Speed (Young vs Very Old)')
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
title('Short Window (4-8): Age vs vdFC Speed (Young vs Very Old)')
text(mean(x_short), mean(y_short), ['p-value: ', num2str(mdl_young_vs_old_short.Coefficients.pValue(2), '%.4f')],'FontSize', 12, 'BackgroundColor', 'w')
saveas(gcf, 'C:\Codes\Event_Horizon\Work\data\images\20250921_184500_result\short_window_fit_young_vs_very_old.png')
hold off

% Plot for Medium window
figure;


plot(mdl_young_vs_old_medium)
xlabel('Age (years)')
ylabel('vdFC Speed')
title('Medium Window (9-30): Age vs vdFC Speed (Young vs Very Old)')
text(mean(x_medium), mean(y_medium), ['p-value: ', num2str(mdl_young_vs_old_medium.Coefficients.pValue(2), '%.4f')],'FontSize', 12, 'BackgroundColor', 'w')
saveas(gcf, 'C:\Codes\Event_Horizon\Work\data\images\20250921_184500_result\medium_window_fit_young_vs_very_old.png')
hold off

% Plot for Long window
figure;

plot(mdl_young_vs_old_long)
xlabel('Age (years)')
ylabel('vdFC Speed')
title('Long Window (31-107): Age vs vdFC Speed (Young vs Very Old)')
text(mean(x_long), mean(y_long), ['p-value: ', num2str(mdl_young_vs_old_long.Coefficients.pValue(2), '%.4f')],'FontSize', 12, 'BackgroundColor', 'w')
saveas(gcf, 'C:\Codes\Event_Horizon\Work\data\images\20250921_184500_result\long_window_fit_young_vs_very_old.png')
hold off


%% vdfc distributions

% merging all subject's values to make a vector
young_vdfc_long = vertcat(speed_series_merged.young_long{:});
young_vdfc_middle = vertcat(speed_series_merged.young_medium{:});
young_vdfc_short = vertcat(speed_series_merged.young_short{:});
very_old_vdfc_long = vertcat(speed_series_merged.very_old_long{:});
very_old_vdfc_middle = vertcat(speed_series_merged.very_old_medium{:});
very_old_vdfc_short = vertcat(speed_series_merged.very_old_short{:});
old_vdfc_long = vertcat(speed_series_merged.old_long{:});
old_vdfc_middle = vertcat(speed_series_merged.old_medium{:});
old_vdfc_short = vertcat(speed_series_merged.old_short{:});
middle_vdfc_long = vertcat(speed_series_merged.middle_long{:});
middle_vdfc_middle = vertcat(speed_series_merged.middle_medium{:});
middle_vdfc_short = vertcat(speed_series_merged.middle_short{:});

%% long windows 
% Plotting as histograms

% Plotting histograms for long vdfc values of the four age groups
figure;
hold on;
histogram(young_vdfc_long, 50, 'FaceColor', 'y', 'FaceAlpha', 0.3, 'DisplayName', 'Young');
histogram(very_old_vdfc_long, 50, 'FaceColor', 'b', 'FaceAlpha', 0.3, 'DisplayName', 'Very Old');
histogram(old_vdfc_long, 50, 'FaceColor', 'g', 'FaceAlpha', 0.3, 'DisplayName', 'Old');
histogram(middle_vdfc_long, 50, 'FaceColor', 'm', 'FaceAlpha', 0.3, 'DisplayName', 'Middle');
xlabel('vdFC Speed');
ylabel('Frequency');
title('Histogram of Long vdFC Values for Different Age Groups');
legend('show');
hold off;

%% middle windows 
figure;
hold on;
histogram(young_vdfc_middle, 50, 'FaceColor', 'y', 'FaceAlpha', 0.1, 'DisplayName', 'Young');
% histogram(very_old_vdfc_middle, 50, 'FaceColor', 'b', 'FaceAlpha', 0.1, 'DisplayName', 'Very Old');
% histogram(old_vdfc_middle, 50, 'FaceColor', 'g', 'FaceAlpha', 0.1, 'DisplayName', 'Old');
histogram(middle_vdfc_middle, 50, 'FaceColor', 'm', 'FaceAlpha', 0.1, 'DisplayName', 'Middle');
xlabel('vdFC Speed');
ylabel('Frequency');
title('Histogram of Medium vdFC Values for Different Age Groups');
legend('show');
hold off;


%% short windows

%% 
figure;
hold on;
histogram([young_vdfc_middle; middle_vdfc_middle], 50, 'FaceColor', 'y', 'FaceAlpha', 0.1, 'DisplayName', 'Young');
histogram([old_vdfc_middle; very_old_vdfc_middle], 50, 'FaceColor', 'b', 'FaceAlpha', 0.1, 'DisplayName', '');
% histogram(old_vdfc_middle, 50, 'FaceColor', 'g', 'FaceAlpha', 0.1, 'DisplayName', 'Old');
% histogram(middle_vdfc_middle, 50, 'FaceColor', 'm', 'FaceAlpha', 0.1, 'DisplayName', 'Middle');
xlabel('vdFC Speed');
ylabel('Frequency');
title('Histogram of Medium vdFC Values for Different Age Groups');
legend('show');
hold off;
