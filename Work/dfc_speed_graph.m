%% Setup and loading

% Script to generate dFC streams for all subjects
clear all; close all; clc;

% Add dFCwalk toolbox to path if not already added
addpath('c:\Codes\Event_Horizon\dFCwalk-main\');

% Define paths and load data
data_path = 'c:\Codes\Event_Horizon\Work\data\';


% % Load the data into structures
% load("C:\Codes\Event_Horizon\Work\data\young_time_series_desikan_all.mat")
% load("C:\Codes\Event_Horizon\Work\data\middle_time_series_desikan_all.mat")
% load("C:\Codes\Event_Horizon\Work\data\old_time_series_desikan_all.mat")

% load this data into structures for updated age groups:
%timeseries_data =
%load("C:\Datasets\Main\timeseries\all_groups_timeseries_desikan.mat"); %  movie watching
timeseries_data = load("C:\Datasets\Main\timeseries\all_groups_timeseries_resting_desikan.mat"); % resting state

% image out dir
output_dir = 'C:\Codes\Event_Horizon\Work\data\images\age_vs_vDFC';

% Access the variables loaded (assuming they are named consistently)

%% Get data dimensions for all groups
% [n_young_subjects, n_timepoints_young, n_regions_young] = size(young_time_series);
% [n_middle_subjects, n_timepoints_middle, n_regions_middle] = size(middle_time_series);
% [n_old_subjects, n_timepoints_old, n_regions_old] = size(old_time_series);

% updated:
[n_young_subjects, n_timepoints_young, n_regions_young] = size(timeseries_data.young_time_series);
[n_middle_subjects, n_timepoints_middle, n_regions_middle] = size(timeseries_data.middle_time_series);
[n_old_subjects, n_timepoints_old, n_regions_old] = size(timeseries_data.old_time_series);
[n_very_old_subjects, n_timepoints_very_old, n_regions_very_old] = size(timeseries_data.very_old_time_series);

% get all the timeseries into variables:

young_time_series = timeseries_data.young_time_series;
middle_time_series = timeseries_data.middle_time_series;
old_time_series = timeseries_data.old_time_series;
very_old_time_series = timeseries_data.very_old_time_series;

% import the subject ids and age data
sub_info = readtable("C:\Codes\Event_Horizon\Work\data\subjects_age_info.csv");
sub_info = readtable("C:\Codes\Event_Horizon\Work\data\subjects_resting_age_info.csv"); % for resting state 

% subject ages
young_sub_age = sub_info.age(1:n_young_subjects);
middle_sub_age = sub_info.age(n_young_subjects+1:n_young_subjects+n_middle_subjects);
old_sub_age = sub_info.age(n_young_subjects+n_middle_subjects+1:n_young_subjects+n_middle_subjects+n_old_subjects);
very_old_age = sub_info.age(n_young_subjects+n_middle_subjects+n_old_subjects+1:end);


% print the dimentions
fprintf('Data dimensions:\n');
fprintf('Young group: %d subjects, %d timepoints, %d regions\n', n_young_subjects, n_timepoints_young, n_regions_young);
fprintf('Middle group: %d subjects, %d timepoints, %d regions\n', n_middle_subjects, n_timepoints_middle, n_regions_middle);
fprintf('Old group: %d subjects, %d timepoints, %d regions\n', n_old_subjects, n_timepoints_old, n_regions_old);
fprintf('Very old group: %d subjects, %d timepoints, %d regions\n', n_very_old_subjects, n_timepoints_very_old, n_regions_very_old);

%% Loop for Multiple Window Sizes and Groups - Parallelized Version
% Define different window sizes to test
window_sizes = 4:80; % keep it 4-80 (9-200 Seconds approx)
lag = 1;               % stride
format = '3D';         % series of dfc mats

% Define group information
groups = {'young', 'middle', 'old', 'very_old'};
time_series_data = {young_time_series, middle_time_series, old_time_series, very_old_time_series};
n_subjects = [n_young_subjects, n_middle_subjects, n_old_subjects, n_very_old_subjects];

% Initialize storage for results across window sizes and groups
results_all_windows = struct();

% Start parallel pool if not already running
if isempty(gcp('nocreate'))
    parpool(6);
end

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
    results_cell{w_idx} = temp_results;
end

% Combine results from parallel processing
for w_idx = 1:length(window_sizes)
    W = window_sizes(w_idx);
    field_name = ['W' num2str(W)];
    results_all_windows.(field_name) = results_cell{w_idx};
end


%% Loop for Multiple Window Sizes and Groups to get the data
% Define different window sizes to test
% window_sizes = [3, 12, 40];
% lag = 1;       % Keep lag constant
% format = '3D'; % Keep format constant

% % Define group information
% groups = {'young', 'middle', 'old'};
% time_series_data = {young_time_series, middle_time_series, old_time_series};
% n_subjects = [n_young_subjects, n_middle_subjects, n_old_subjects];

% % Initialize storage for results across window sizes and groups
% results_all_windows = struct();

% for w_idx = 1:length(window_sizes)
%     W = window_sizes(w_idx);
%     fprintf('\n========== ANALYZING WINDOW SIZE W = %d ==========\n', W);
    
%     for g_idx = 1:length(groups)
%         group_name = groups{g_idx};
%         current_data = time_series_data{g_idx};
%         n_subj = n_subjects(g_idx);
        
%         fprintf('\nProcessing %s subjects (W=%d)...\n', group_name, W);
        
%         % Initialize storage for this group and window size
%         dfc_speeds = zeros(n_subj, 1);
%         speed_series = cell(n_subj, 1);
%         MC_streams = cell(n_subj, 1);
        
%         % Process each subject in current group
%         for subj = 1:n_subj
%             % Extract this subject's time series
%             subj_ts = squeeze(current_data(subj, :, :)); % Now [timepoints, regions]
            
%             % Create dFC stream and calculate speeds
%             dfc_stream = TS2dFCstream(subj_ts, W, lag, format);
%             [dfc_speeds(subj), speed_series{subj}] = dFC_Speeds(dfc_stream, 1);
            
%             % Calculate MC stream
%             MC_streams{subj} = dFCstream2MC(dfc_stream, 0);
            
%             % Display progress
%             if mod(subj, 10) == 0 || subj == n_subj
%                 fprintf('Processed %s subject %d/%d (speed = %.4f)\n', ...
%                     group_name, subj, n_subj, dfc_speeds(subj));
%             end
%         end
        
%         % Store results for this group and window size
%         field_name = ['W' num2str(W)];
%         results_all_windows.(field_name).([group_name '_dfc_speeds']) = dfc_speeds;
%         results_all_windows.(field_name).([group_name '_speed_series']) = speed_series;
%         results_all_windows.(field_name).([group_name '_MC_streams']) = MC_streams;
        
%         fprintf('Completed processing %s group for W = %d\n', group_name, W);
%     end
    
%     fprintf('\nCompleted all groups for W = %d\n', W);
% end

% %% Display Summary of Processed Data
% fprintf('\n========== PREPROCESSING SUMMARY ==========\n');
% for w_idx = 1:length(window_sizes)
%     W = window_sizes(w_idx);
%     field_name = ['W' num2str(W)];
    
%     fprintf('\nWindow Size %d:\n', W);
%     for g_idx = 1:length(groups)
%         group_name = groups{g_idx};
%         speeds = results_all_windows.(field_name).([group_name '_dfc_speeds']);
%         fprintf('  %s: %d subjects, mean speed = %.4f ± %.4f\n', ...
%             group_name, length(speeds), mean(speeds), std(speeds));
%     end
% end

% %% import age values 

% file_y = "C:\Codes\Event_Horizon\Work\data\young_subjects_age.csv";
% file_m = "C:\Codes\Event_Horizon\Work\data\middle_subjects_age.csv";
% file_o = "C:\Codes\Event_Horizon\Work\data\old_subjects_age.csv";

% % import the age values
% young_meta = readtable(file_y);
% young_ages = young_meta{:, 2};  % second column contains ages
% middle_meta = readtable(file_m);
% middle_ages = middle_meta{:, 2};  % second column contains ages
% old_meta = readtable(file_o);
% old_ages = old_meta{:, 2};  % second column contains ages

%% Find and replace NaN values in vDFC speeds for all window sizes
nan_report = {};
report_idx = 1;

for w_idx = 1:length(window_sizes)
    W = window_sizes(w_idx);
    field_name = ['W' num2str(W)];
    
    % Check and fix young group
    young_data = results_all_windows.(field_name).young_dfc_speeds;
    young_nan_idx = find(isnan(young_data));
    if ~isempty(young_nan_idx)
        nan_report{report_idx} = sprintf('Window %d - Young group: NaN at subjects %s', W, mat2str(young_nan_idx));
        report_idx = report_idx + 1;
        young_data(isnan(young_data)) = median(young_data(~isnan(young_data)));
        results_all_windows.(field_name).young_dfc_speeds = young_data;
    end
    
    % Check and fix middle group
    middle_data = results_all_windows.(field_name).middle_dfc_speeds;
    middle_nan_idx = find(isnan(middle_data));
    if ~isempty(middle_nan_idx)
        nan_report{report_idx} = sprintf('Window %d - Middle group: NaN at subjects %s', W, mat2str(middle_nan_idx));
        report_idx = report_idx + 1;
        middle_data(isnan(middle_data)) = median(middle_data(~isnan(middle_data)));
        results_all_windows.(field_name).middle_dfc_speeds = middle_data;
    end
    
    % Check and fix old group
    old_data = results_all_windows.(field_name).old_dfc_speeds;
    old_nan_idx = find(isnan(old_data));
    if ~isempty(old_nan_idx)
        nan_report{report_idx} = sprintf('Window %d - Old group: NaN at subjects %s', W, mat2str(old_nan_idx));
        report_idx = report_idx + 1;
        old_data(isnan(old_data)) = median(old_data(~isnan(old_data)));
        results_all_windows.(field_name).old_dfc_speeds = old_data;
    end

    % Check and fix very old group
    % Check and fix very old group
    very_old_data = results_all_windows.(field_name).very_old_dfc_speeds;
    very_old_nan_idx = find(isnan(very_old_data));
    if ~isempty(very_old_nan_idx)
        nan_report{report_idx} = sprintf('Window %d - Very Old group: NaN at subjects %s', W, mat2str(very_old_nan_idx));
        report_idx = report_idx + 1;
        very_old_data(isnan(very_old_data)) = median(very_old_data(~isnan(very_old_data)));
        results_all_windows.(field_name).very_old_dfc_speeds = very_old_data;
    end
end

% Display NaN report
fprintf('\n=== NaN VALUES DETECTED AND REPLACED ===\n');
if isempty(nan_report)
    fprintf('No NaN values found in any group or window size.\n');
else
    for i = 1:length(nan_report)
        fprintf('%s\n', nan_report{i});
    end
end

% Save NaN report
%save('nan_replacement_report.mat', 'nan_report');


%% Plot the vDFC histograms vs age

% % concatenate all ages
% all_ages = [young_ages; middle_ages; old_ages];
% 
% % remove the first two windows
% 
% % Create output directory if it doesn't exist
% 
% if ~exist(output_dir, 'dir')
%     mkdir(output_dir);
% end
% 
% % Loop through each window size
% for w_idx = 1:length(window_sizes)
%     W = window_sizes(w_idx);
%     field_name = ['W' num2str(W)];
% 
%     % concatenate all vDFCs for current window size
%     all_vdfc_speeds = [results_all_windows.(field_name).young_dfc_speeds; ...
%                        results_all_windows.(field_name).middle_dfc_speeds; ...
%                        results_all_windows.(field_name).old_dfc_speeds];
% 
%     % Create figure (but don't display)
%     fig = figure('Position', [100 + (w_idx-1)*300, 100, 800, 600], 'Visible', 'off');
% 
%     % plot vdfc (dfc_speeds) vs age
%     scatter(all_ages, all_vdfc_speeds, 20);
% 
%     % Add trend line
%     hold on;
%     p = polyfit(all_ages, all_vdfc_speeds, 1);  % Linear fit
%     age_range = linspace(min(all_ages), max(all_ages), 100);
%     trend_line = polyval(p, age_range);
%     plot(age_range, trend_line, 'r-', 'LineWidth', 2);
% 
%     % Calculate correlation
%     [r, p_corr] = corr(all_ages, all_vdfc_speeds);
% 
%     % Labels and title
%     xlabel('Age (years)');
%     ylabel('vDFC');
%     title(sprintf('vDFC vs Age (W=%d)\nr=%.3f, p=%.3f', W, r, p_corr));
%     grid on;
% 
%     % Add text with correlation info
%     text(0.05, 0.95, sprintf('r = %.3f\np = %.3f', r, p_corr), ...
%         'Units', 'normalized', 'VerticalAlignment', 'top', ...
%         'BackgroundColor', 'white', 'EdgeColor', 'black');
% 
%     hold off;
% 
%     % Save figure
%     saveas(fig, fullfile(output_dir, sprintf('vDFC_vs_age_W%d.png', W)));
%     close(fig);  % Close figure to avoid displaying
% end


%% Plot significance results from Kolmogorov-Smirnov tests
% Calculate KS test results for each window size
% ks_results = zeros(3, length(window_sizes)); % 3 comparisons x window sizes
% 
% for w_idx = 1:length(window_sizes)
%     W = window_sizes(w_idx);
%     field_name = ['W' num2str(W)];
%     % Get data for current window
%     young_data = results_all_windows.(field_name).young_dfc_speeds;
%     middle_data = results_all_windows.(field_name).middle_dfc_speeds;
%     old_data = results_all_windows.(field_name).old_dfc_speeds;
% 
%     % Perform KS tests
%     [~, p_ym] = kstest2(young_data, middle_data);
%     [~, p_mo] = kstest2(middle_data, old_data);
%     [~, p_yo] = kstest2(young_data, old_data);
% 
%     % Store significance (1 if p < 0.05, 0 otherwise)
%     ks_results(1, w_idx) = p_ym < 0.05; % Young vs Middle
%     ks_results(2, w_idx) = p_mo < 0.05; % Middle vs Old
%     ks_results(3, w_idx) = p_yo < 0.05; % Young vs Old
% end
% 
% % Create plot: 3 rows (comparisons) x window_sizes (columns)
% figure('Position', [100, 100, 1200, 300]);
% imagesc(ks_results);
% colormap([1 1 1; 0.2 0.6 1]); % White = not significant, blue = significant
% colorbar('Ticks',[0 1],'TickLabels',{'Not Sig','Significant'});
% xlabel('Window Size Index');
% ylabel('Group Comparison');
% yticks(1:3);
% yticklabels({'Young vs Middle','Middle vs Old','Young vs Old'});
% xticks(1:length(window_sizes));
% xticklabels(arrayfun(@num2str, window_sizes, 'UniformOutput', false));
% title('KS Test Significance Across Window Sizes');
% set(gca, 'FontSize', 12);

% Optionally, save the figure
% saveas(gcf, fullfile(output_dir, 'ks_significance_matrix.png'));


%% Kolmogorov-Smirnov for median dfc for three window bins and plot significance

% Define the window bins
window_bins = {'short', 'medium', 'long'};
window_bin_ranges = {4:7, 8:24, 25:90};

% Initialize a structure to store the binned results
binned_ks_results = struct();

fprintf('\n========== BINNED KS-TEST ANALYSIS ==========\n');
% Loop through each defined bin
for b_idx = 1:length(window_bins)
    bin_name = window_bins{b_idx};
    current_bin_windows = window_bin_ranges{b_idx};
    
    fprintf('\n--- Analyzing Window Bin: %s (W = %d to %d) ---\n', ...
        upper(bin_name), min(current_bin_windows), max(current_bin_windows));
    
    % --- Step 1: Aggregate all dFC speeds within the current bin ---
    young_binned_speeds = [];
    middle_binned_speeds = [];
    old_binned_speeds = [];
    very_old_binned_speeds = [];
    
    % Loop through window sizes in this bin
    for W = current_bin_windows
        if ismember(W, window_sizes)
            field_name = ['W' num2str(W)];
            young_binned_speeds     = [young_binned_speeds;     results_all_windows.(field_name).young_dfc_speeds];
            middle_binned_speeds    = [middle_binned_speeds;    results_all_windows.(field_name).middle_dfc_speeds];
            old_binned_speeds       = [old_binned_speeds;       results_all_windows.(field_name).old_dfc_speeds];
            very_old_binned_speeds  = [very_old_binned_speeds;  results_all_windows.(field_name).very_old_dfc_speeds];
        end
    end
    
    % --- Step 2: Perform KS tests on aggregated data ---
    if any([isempty(young_binned_speeds), isempty(middle_binned_speeds), ...
            isempty(old_binned_speeds), isempty(very_old_binned_speeds)])
        fprintf('  Skipping bin %s due to insufficient data.\n', bin_name);
        continue;
    end
    
    % Pairwise KS tests (6 combinations)
    [h_ym, p_ym] = kstest2(young_binned_speeds, middle_binned_speeds);
    [h_mo, p_mo] = kstest2(middle_binned_speeds, old_binned_speeds);
    [h_ov, p_ov] = kstest2(old_binned_speeds, very_old_binned_speeds);
    [h_yo, p_yo] = kstest2(young_binned_speeds, old_binned_speeds);
    [h_yv, p_yv] = kstest2(young_binned_speeds, very_old_binned_speeds);
    [h_mv, p_mv] = kstest2(middle_binned_speeds, very_old_binned_speeds);
    
    % --- Step 3: Store results ---
    binned_ks_results.(bin_name).p_young_vs_middle      = p_ym; binned_ks_results.(bin_name).h_young_vs_middle      = h_ym;
    binned_ks_results.(bin_name).p_middle_vs_old        = p_mo; binned_ks_results.(bin_name).h_middle_vs_old        = h_mo;
    binned_ks_results.(bin_name).p_old_vs_very_old      = p_ov; binned_ks_results.(bin_name).h_old_vs_very_old      = h_ov;
    binned_ks_results.(bin_name).p_young_vs_old         = p_yo; binned_ks_results.(bin_name).h_young_vs_old         = h_yo;
    binned_ks_results.(bin_name).p_young_vs_very_old    = p_yv; binned_ks_results.(bin_name).h_young_vs_very_old    = h_yv;
    binned_ks_results.(bin_name).p_middle_vs_very_old   = p_mv; binned_ks_results.(bin_name).h_middle_vs_very_old   = h_mv;
    
    % --- Step 4: Report (use age ranges instead of labels) ---
    fprintf('  18-34 vs 35-50:      p = %.6f, significant = %d\n', p_ym, h_ym);
    fprintf('  35-50 vs 51-65:      p = %.6f, significant = %d\n', p_mo, h_mo);
    fprintf('  51-65 vs 66-88:      p = %.6f, significant = %d\n', p_ov, h_ov);
    fprintf('  18-34 vs 51-65:      p = %.6f, significant = %d\n', p_yo, h_yo);
    fprintf('  18-34 vs 66-88:      p = %.6f, significant = %d\n', p_yv, h_yv);
    fprintf('  35-50 vs 66-88:      p = %.6f, significant = %d\n', p_mv, h_mv);
end

% --- Step 4: Create a summary table for better visualization (age ranges) ---
bin_names_col = window_bins';
p_18_34_vs_35_50 = cellfun(@(b) binned_ks_results.(b).p_young_vs_middle, window_bins)';
p_35_50_vs_51_65 = cellfun(@(b) binned_ks_results.(b).p_middle_vs_old, window_bins)';
p_18_34_vs_51_65 = cellfun(@(b) binned_ks_results.(b).p_young_vs_old, window_bins)';

summary_table = table( ...
    bin_names_col, ...
    p_18_34_vs_35_50, ...
    p_35_50_vs_51_65, ...
    p_18_34_vs_51_65, ...
    'VariableNames', { ...
        'WindowBin', ...
        'p_18_34_vs_35_50', ...
        'p_35_50_vs_51_65', ...
        'p_18_34_vs_51_65'});

fprintf('\n\n=== BINNED KS-TEST SUMMARY TABLE (AGE RANGES) ===\n');
disp(summary_table);

% % Create plot: 3 rows (comparisons) x window_sizes (columns)
% figure('Position', [100, 100, 1200, 300]);
% imagesc(ks_results);
% colormap([1 1 1; 0.2 0.6 1]); % White = not significant, blue = significant
% colorbar('Ticks',[0 1],'TickLabels',{'Not Sig','Significant'});
% xlabel('Window Size Index');
% ylabel('Group Comparison');
% yticks(1:3);
% yticklabels({'Young vs Middle','Middle vs Old','Young vs Old'});
% xticks(1:length(window_sizes));
% xticklabels(arrayfun(@num2str, window_sizes, 'UniformOutput', false));
% title('KS Test Significance Across Window Sizes');
% set(gca, 'FontSize', 12);

% Optionally, save the figure
% saveas(gcf, fullfile(output_dir, 'ks_significance_matrix.png'));

%% Kolmogorov-Smirnov of all dfc speed series for three window bins and plot significance

% Define the window bins
window_bins = {'short', 'medium', 'long'};
window_bin_ranges = {4:7, 8:24, 25:90};

% Initialize a structure to store the binned results
binned_ks_results = struct();

fprintf('\n========== BINNED KS-TEST ANALYSIS (4 AGE GROUPS) ==========\n');

% Loop through each defined bin
for b_idx = 1:length(window_bins)
    bin_name = window_bins{b_idx};
    current_bin_windows = window_bin_ranges{b_idx};
    
    fprintf('\n--- Analyzing Window Bin: %s (W = %d to %d) ---\n', ...
        upper(bin_name), min(current_bin_windows), max(current_bin_windows));
    
    % Aggregate all dFC speed SERIES values across all windows in this bin
    young_binned_speeds = [];
    middle_binned_speeds = [];
    old_binned_speeds = [];
    very_old_binned_speeds = [];
    
    for W = current_bin_windows
        if ismember(W, window_sizes)
            field_name = ['W' num2str(W)];
            % Concatenate all timepoints from all subjects
            young_binned_speeds    = [young_binned_speeds;    vertcat(results_all_windows.(field_name).young_speed_series{:})];
            middle_binned_speeds   = [middle_binned_speeds;   vertcat(results_all_windows.(field_name).middle_speed_series{:})];
            old_binned_speeds      = [old_binned_speeds;      vertcat(results_all_windows.(field_name).old_speed_series{:})];
            very_old_binned_speeds = [very_old_binned_speeds; vertcat(results_all_windows.(field_name).very_old_speed_series{:})];
        end
    end
    
    % Check data availability
    if any([isempty(young_binned_speeds), isempty(middle_binned_speeds), ...
            isempty(old_binned_speeds), isempty(very_old_binned_speeds)])
        fprintf('  Skipping bin %s due to insufficient data.\n', bin_name);
        continue;
    end
    
    % Pairwise KS tests (6 combinations)
    [h_ym, p_ym] = kstest2(young_binned_speeds, middle_binned_speeds);
    [h_yo, p_yo] = kstest2(young_binned_speeds, old_binned_speeds);
    [h_yv, p_yv] = kstest2(young_binned_speeds, very_old_binned_speeds);
    [h_mo, p_mo] = kstest2(middle_binned_speeds, old_binned_speeds);
    [h_mv, p_mv] = kstest2(middle_binned_speeds, very_old_binned_speeds);
    [h_ov, p_ov] = kstest2(old_binned_speeds, very_old_binned_speeds);
    
    % Store results
    binned_ks_results.(bin_name) = struct( ...
        'p_young_vs_middle', p_ym, 'h_young_vs_middle', h_ym, ...
        'p_young_vs_old', p_yo, 'h_young_vs_old', h_yo, ...
        'p_young_vs_very_old', p_yv, 'h_young_vs_very_old', h_yv, ...
        'p_middle_vs_old', p_mo, 'h_middle_vs_old', h_mo, ...
        'p_middle_vs_very_old', p_mv, 'h_middle_vs_very_old', h_mv, ...
        'p_old_vs_very_old', p_ov, 'h_old_vs_very_old', h_ov);
    
    % Display
    fprintf('  Young vs Middle:     p = %.6f, significant = %d\n', p_ym, h_ym);
    fprintf('  Young vs Old:        p = %.6f, significant = %d\n', p_yo, h_yo);
    fprintf('  Young vs Very Old:   p = %.6f, significant = %d\n', p_yv, h_yv);
    fprintf('  Middle vs Old:       p = %.6f, significant = %d\n', p_mo, h_mo);
    fprintf('  Middle vs Very Old:  p = %.6f, significant = %d\n', p_mv, h_mv);
    fprintf('  Old vs Very Old:     p = %.6f, significant = %d\n', p_ov, h_ov);
end

% Build summary table (fill NaN where missing)
n_bins = numel(window_bins);
p_ym_col = nan(n_bins,1); p_yo_col = nan(n_bins,1); p_yv_col = nan(n_bins,1);
p_mo_col = nan(n_bins,1); p_mv_col = nan(n_bins,1); p_ov_col = nan(n_bins,1);

for b_idx = 1:n_bins
    bname = window_bins{b_idx};
    if isfield(binned_ks_results, bname)
        r = binned_ks_results.(bname);
        p_ym_col(b_idx) = r.p_young_vs_middle;
        p_yo_col(b_idx) = r.p_young_vs_old;
        p_yv_col(b_idx) = r.p_young_vs_very_old;
        p_mo_col(b_idx) = r.p_middle_vs_old;
        p_mv_col(b_idx) = r.p_middle_vs_very_old;
        p_ov_col(b_idx) = r.p_old_vs_very_old;
    end
end

summary_table = table(window_bins', p_ym_col, p_yo_col, p_yv_col, p_mo_col, p_mv_col, p_ov_col, ...
    'VariableNames', {'WindowBin', ...
    'p_Young_vs_Middle','p_Young_vs_Old','p_Young_vs_VeryOld', ...
    'p_Middle_vs_Old','p_Middle_vs_VeryOld','p_Old_vs_VeryOld'});

fprintf('\n\n=== BINNED KS-TEST SUMMARY TABLE (4 GROUPS) ===\n');
disp(summary_table);

% % Create plot: 3 rows (comparisons) x window_sizes (columns)
% figure('Position', [100, 100, 1200, 300]);
% imagesc(ks_results);
% colormap([1 1 1; 0.2 0.6 1]); % White = not significant, blue = significant
% colorbar('Ticks',[0 1],'TickLabels',{'Not Sig','Significant'});
% xlabel('Window Size Index');
% ylabel('Group Comparison');
% yticks(1:3);
% yticklabels({'Young vs Middle','Middle vs Old','Young vs Old'});
% xticks(1:length(window_sizes));
% xticklabels(arrayfun(@num2str, window_sizes, 'UniformOutput', false));
% title('KS Test Significance Across Window Sizes');
% set(gca, 'FontSize', 12);

% Optionally, save the figure
% saveas(gcf, fullfile(output_dir, 'ks_significance_matrix.png'));
%% since there were some potential bugs we are retesting box plots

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
middle_median_vdfc_long = median(median_data.middle_long,2);
old_median_vdfc_long = median(median_data.old_long,2);
very_old_median_vdfc_long = median(median_data.very_old_long,2);

young_median_vdfc_medium = median(median_data.young_medium,2);
middle_median_vdfc_medium = median(median_data.middle_medium,2);
old_median_vdfc_medium = median(median_data.old_medium,2);
very_old_median_vdfc_medium = median(median_data.very_old_medium,2);

young_median_vdfc_short = median(median_data.young_short,2);
middle_median_vdfc_short = median(median_data.middle_short,2);
old_median_vdfc_short = median(median_data.old_short,2);
very_old_median_vdfc_short = median(median_data.very_old_short,2);
disp("median_calc_success")

%% check the size of all the median vector's lengths
% Check the size of all the median vector's lengths
young_sizes = [length(young_median_vdfc_long), length(young_median_vdfc_medium), length(young_median_vdfc_short)];
middle_sizes = [length(middle_median_vdfc_long), length(middle_median_vdfc_medium), length(middle_median_vdfc_short)];
old_sizes = [length(old_median_vdfc_long), length(old_median_vdfc_medium), length(old_median_vdfc_short)];
very_old_sizes = [length(very_old_median_vdfc_long), length(very_old_median_vdfc_medium), length(very_old_median_vdfc_short)];

disp('Sizes of median vectors:');
disp(['Young: ', num2str(young_sizes)]);
disp(['Middle: ', num2str(middle_sizes)]);
disp(['Old: ', num2str(old_sizes)]);
disp(['Very Old: ', num2str(very_old_sizes)]);


%%

% now we plot subject ages and median data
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


%% line with age young vs very old

x = [young_sub_age; very_old_age];
y = [young_median_vdfc_long; very_old_median_vdfc_long];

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





%%





%%





%% do a box plot for the young vs very old dfc speed median values 
% --- Box plots of dFC speed series (subject-level medians) for Young vs Very Old across window bins ---
window_bins = {'short','medium','long'};
window_bin_ranges = {4:7, 8:24, 25:90};   % adjust as needed
% Age range display labels
young_label = '18-35';
very_old_label = '66-88';

young_bin_values = cell(numel(window_bins),1);
very_old_bin_values = cell(numel(window_bins),1);

for b = 1:numel(window_bins)
    bin_windows = intersect(window_bin_ranges{b}, window_sizes); % only processed windows
    
    % Preallocate (subjects x windows_in_bin)
    Y_mat = nan(n_young_subjects, numel(bin_windows));
    V_mat = nan(n_very_old_subjects, numel(bin_windows));
    
    col = 1;
    for W = bin_windows
        field_name = ['W' num2str(W)];
        if ~isfield(results_all_windows, field_name); continue; end
        
        y_dfc = results_all_windows.(field_name).young_dfc_speeds;       % subject-level typical (median) speeds
        v_dfc = results_all_windows.(field_name).very_old_dfc_speeds;
        
        Y_mat(1:numel(y_dfc), col) = y_dfc(:);
        V_mat(1:numel(v_dfc), col) = v_dfc(:);
        col = col + 1;
    end
    
    % Reduce across windows in bin (median over windows, omit NaNs)
    young_bin_values{b}    = median(Y_mat, 2, 'omitnan');
    very_old_bin_values{b} = median(V_mat, 2, 'omitnan');
    
    % Remove NaNs (subjects missing all windows in bin)
    young_bin_values{b}(isnan(young_bin_values{b})) = [];
    very_old_bin_values{b}(isnan(very_old_bin_values{b})) = [];
end

fig = figure('Name','dFC Speeds (Typical per Window) : Young vs Very Old','Position',[100 100 1400 450],'Visible','on');
for b = 1:numel(window_bins)
    subplot(1,numel(window_bins),b);
    y_data = young_bin_values{b};
    v_data = very_old_bin_values{b};
    all_vals = [y_data; v_data];
    grp = [repmat({young_label}, numel(y_data),1); repmat({very_old_label}, numel(v_data),1)];
    
    if isempty(all_vals)
        title(sprintf('%s (no data)', window_bins{b}));
        continue;
    end
    
    boxplot(all_vals, grp, 'Labels', {young_label, very_old_label}, 'Symbol','k.');
    ylabel('Typical dFC Speed (per subject)');
    title(sprintf('%s windows', window_bins{b}));
    grid on;
    
    if ~isempty(y_data) && ~isempty(v_data)
        p_rs = ranksum(y_data, v_data);
        text(0.5,0.95,sprintf('p=%.3g',p_rs),'Units','normalized','HorizontalAlignment','center', ...
            'VerticalAlignment','top','BackgroundColor','w');
    end
end
sgtitle('Subject Typical dFC Speeds: Young vs Very Old Across Window Bins');

if ~exist(output_dir,'dir'); mkdir(output_dir); end
saveas(fig, fullfile(output_dir,'boxplots_young_vs_very_old_window_bins_dfc_speeds.png'));


%% box plot for young vs old
% --- Box plots of dFC speed series (subject-level medians) Young vs Old across window bins ---
window_bins = {'short','medium','long'};
window_bin_ranges = {4:7, 8:24, 25:90};   % adjust as needed
young_label = '18-35';
old_label = '51-65';

young_bin_medians_YO = cell(numel(window_bins),1);
old_bin_medians_YO   = cell(numel(window_bins),1);

for b = 1:numel(window_bins)
    bin_windows = intersect(window_bin_ranges{b}, window_sizes);
    young_subject_vals = cell(n_young_subjects,1);
    old_subject_vals   = cell(n_old_subjects,1);
    
    for W = bin_windows
        fname = ['W' num2str(W)];
        if ~isfield(results_all_windows, fname); continue; end
        y_series = results_all_windows.(fname).young_speed_series;
        o_series = results_all_windows.(fname).old_speed_series;
        for s = 1:min(numel(y_series), n_young_subjects)
            young_subject_vals{s} = [young_subject_vals{s}; y_series{s}(:)];
        end
        for s = 1:min(numel(o_series), n_old_subjects)
            old_subject_vals{s} = [old_subject_vals{s}; o_series{s}(:)];
        end
    end
    
    young_bin_medians_YO{b} = cellfun(@(x) median(x,'omitnan'), ...
        young_subject_vals(~cellfun('isempty',young_subject_vals)));
    old_bin_medians_YO{b} = cellfun(@(x) median(x,'omitnan'), ...
        old_subject_vals(~cellfun('isempty',old_subject_vals)));
end

figYO = figure('Name','dFC Speed Series Boxplots: Young vs Old','Position',[100 100 1400 450],'Visible','on');
for b = 1:numel(window_bins)
    subplot(1,numel(window_bins),b);
    y_data = young_bin_medians_YO{b};
    o_data = old_bin_medians_YO{b};
    all_vals = [y_data(:); o_data(:)];
    groups_bp = [repmat({young_label}, numel(y_data),1); repmat({old_label}, numel(o_data),1)];
    if isempty(all_vals)
        title(sprintf('%s (no data)', window_bins{b}));
        continue;
    end
    boxplot(all_vals, groups_bp, 'Labels', {young_label, old_label}, 'Symbol','k.');
    ylabel('Subject Median dFC Speed');
    title(sprintf('%s windows', window_bins{b}));
    grid on;
    if ~isempty(y_data) && ~isempty(o_data)
        p_rs = ranksum(y_data, o_data);
        text(0.5,0.95,sprintf('p=%.3g',p_rs),'Units','normalized','HorizontalAlignment','center', ...
            'VerticalAlignment','top','BackgroundColor','w');
    end
end
sgtitle('Subject-Level Median dFC Speeds: Young vs Old Across Window Bins');
if ~exist(output_dir,'dir'); mkdir(output_dir); end
saveas(figYO, fullfile(output_dir,'boxplots_young_vs_old_window_bins.png'));


%% Box plots: pooled whole speed series (all timepoints) Young vs Very Old
window_bins = {'short','medium','long'};
window_bin_ranges = {4:7, 8:24, 25:90};

young_pooled_bins = cell(numel(window_bins),1);
very_old_pooled_bins = cell(numel(window_bins),1);

for b = 1:numel(window_bins)
    bin_windows = intersect(window_bin_ranges{b}, window_sizes);
    y_all = [];
    v_all = [];
    for W = bin_windows
        fname = ['W' num2str(W)];
        if ~isfield(results_all_windows, fname), continue; end
        y_all = [y_all; vertcat(results_all_windows.(fname).young_speed_series{:})];
        v_all = [v_all; vertcat(results_all_windows.(fname).very_old_speed_series{:})];
    end
    young_pooled_bins{b} = y_all;
    very_old_pooled_bins{b} = v_all;
end

figWV = figure('Name','Whole Speed Series: Young vs Very Old','Position',[100 100 1400 450],'Visible','on');
for b = 1:numel(window_bins)
    subplot(1,numel(window_bins),b);
    y_data = young_pooled_bins{b};
    v_data = very_old_pooled_bins{b};
    if isempty(y_data) || isempty(v_data)
        title([window_bins{b} ' (no data)']); axis off; continue;
    end
    all_vals = [y_data; v_data];
    grp = [repmat({'18-35'}, numel(y_data),1); repmat({'66-88'}, numel(v_data),1)];
    boxplot(all_vals, grp, 'Labels', {'18-35','66-88'}, 'Symbol','k.');
    ylabel('dFC Speed');
    title(sprintf('%s windows', window_bins{b}));
    grid on;
    % Wilcoxon rank-sum on pooled distributions
    if ~isempty(y_data) && ~isempty(v_data)
        p_rs = ranksum(y_data, v_data);
        text(0.5,0.95,sprintf('p=%.3g',p_rs),'Units','normalized', ...
            'HorizontalAlignment','center','VerticalAlignment','top', ...
            'BackgroundColor','w');
    end
end
sgtitle('Whole dFC Speed Series (All Timepoints Pooled): Young vs Very Old');

% Overall pooled (all windows) box plot
all_young = [];
all_very_old = [];
for W = window_sizes
    fname = ['W' num2str(W)];
    if ~isfield(results_all_windows, fname), continue; end
    all_young = [all_young; vertcat(results_all_windows.(fname).young_speed_series{:})];
    all_very_old = [all_very_old; vertcat(results_all_windows.(fname).very_old_speed_series{:})];
end
figure('Name','Whole Speed Series Overall','Position',[100 600 450 450],'Visible','on');
boxplot([all_young; all_very_old], [repmat({'18-35'},numel(all_young),1); repmat({'66-88'},numel(all_very_old),1)], ...
    'Labels',{'18-35','66-88'}, 'Symbol','k.');
ylabel('dFC Speed'); title('All Windows Pooled');
grid on;
if ~isempty(all_young) && ~isempty(all_very_old)
    p_all = ranksum(all_young, all_very_old);
    text(1.5, max([all_young; all_very_old])*0.98, sprintf('p=%.3g', p_all), ...
        'HorizontalAlignment','center','BackgroundColor','w');
end

if ~exist(output_dir,'dir'); mkdir(output_dir); end
saveas(figWV, fullfile(output_dir,'boxplots_whole_speed_young_vs_very_old_bins.png'));
saveas(gcf, fullfile(output_dir,'boxplot_whole_speed_young_vs_very_old_allwindows.png'));

%% Plot vdFC values vs frequency for the three different window bins


% Define the window bins and plotting parameters
window_bins = {'short', 'medium', 'long'};
window_bin_ranges = {4:7, 8:24, 25:90};
colors = {[0.2 0.6 1], [0.2 0.8 0.2], [1 0.4 0.2]}; % Blue, Green, Orange for Young, Middle, Old
group_names = {'18-35', '35-50', '51-65'}; % display labels for age ranges

fprintf('\n========== PLOTTING SIMPLE BINNED HISTOGRAMS ==========\n');

% Loop through each defined bin to create a separate plot
bins = 25; % Number of bins for histogram

for b_idx = 1:length(window_bins)
    bin_name = window_bins{b_idx};
    current_bin_windows = window_bin_ranges{b_idx};

    fprintf('\n--- Aggregating data for bin: %s (W = %d to %d) ---\n', ...
        upper(bin_name), min(current_bin_windows), max(current_bin_windows));

    % --- Step 1: Aggregate all dFC speeds within the current bin ---
    young_binned_speeds = [];
    middle_binned_speeds = [];
    old_binned_speeds = [];

    for W = current_bin_windows
        if ismember(W, window_sizes)
            field_name = ['W' num2str(W)];
            young_binned_speeds = [young_binned_speeds; vertcat(results_all_windows.(field_name).young_speed_series{:})];
            middle_binned_speeds = [middle_binned_speeds; vertcat(results_all_windows.(field_name).middle_speed_series{:})];
            old_binned_speeds = [old_binned_speeds; vertcat(results_all_windows.(field_name).old_speed_series{:})];
        end
    end

    % Store aggregated data in a cell array for easier looping
    binned_data = {young_binned_speeds, middle_binned_speeds, old_binned_speeds};

    % --- Step 2: Create a single plot for the current bin ---
    fig = figure('Position', [100, 100, 800, 600], 'Visible', 'on');
    hold on;

    % --- Step 3: Plot histograms for each group using BuildSpeedHistogram ---
    for g_idx = 1:3
        group_speeds = binned_data{g_idx};
        if isempty(group_speeds)
            fprintf('  Skipping histogram for %s group (no data in this bin).\n', group_names{g_idx});
            continue;
        end

        histo = BuildSpeedHistogram(group_speeds, bins, 0);

        plot(histo.BinCenters, histo.BinCounts, 'Color', colors{g_idx}, ...
             'LineWidth', 2, 'DisplayName', group_names{g_idx});

        fill([histo.BinCenters, fliplr(histo.BinCenters)], ...
             [histo.BinCounts_low, fliplr(histo.Bincounts_high)], ...
             colors{g_idx}, 'FaceAlpha', 0.2, 'EdgeColor', 'none', ...
             'HandleVisibility', 'off');
    end

    % --- Step 4: Finalize and save the plot ---
    hold off;
    xlabel('vDFC Speed');
    ylabel('Probability');
    title(sprintf('vdFC Distribution for %s Windows (W = %d-%d)', ...
        bin_name, min(current_bin_windows), max(current_bin_windows)));
    legend('Location', 'northeast');
    grid on;

    % Save the figure
    if ~exist(output_dir, 'dir')
        mkdir(output_dir);
    end
    saveas(fig, fullfile(output_dir, sprintf('vdFC_distribution_windows_binned_%s.png', bin_name)));
end

%% Plot vDFC vs Frequency for all three groups with simple histogram for binned windows

% Define the window bins and plotting parameters
window_bins = {'short', 'medium', 'long'};
window_bin_ranges = {4:7, 8:24, 25:90};
colors = {[0.2 0.6 1], [0.2 0.8 0.2], [1 0.4 0.2]}; % Blue, Green, Orange for Young, Middle, Old
group_names = {'18-35', '35-50', '51-65'};

fprintf('\n========== PLOTTING SIMPLE BINNED HISTOGRAMS ==========\n');

% Loop through each defined bin to create a separate plot
for b_idx = 1:length(window_bins)
    bin_name = window_bins{b_idx};
    current_bin_windows = window_bin_ranges{b_idx};
    
    fprintf('\n--- Aggregating data for bin: %s (W = %d to %d) ---\n', ...
        upper(bin_name), min(current_bin_windows), max(current_bin_windows));
    
    % --- Step 1: Aggregate all dFC speed_series within the current bin ---
    young_binned_speeds = [];
    middle_binned_speeds = [];
    old_binned_speeds = [];
    
    for W = current_bin_windows
        if ismember(W, window_sizes)
            field_name = ['W' num2str(W)];
            
            % Append the full speed series for this window to the aggregate array.
            young_binned_speeds = [young_binned_speeds; vertcat(results_all_windows.(field_name).young_speed_series{:})];
            middle_binned_speeds = [middle_binned_speeds; vertcat(results_all_windows.(field_name).middle_speed_series{:})];
            old_binned_speeds = [old_binned_speeds; vertcat(results_all_windows.(field_name).old_speed_series{:})];
        end
    end
    
    % Store aggregated data in a cell array for easier looping
    binned_data = {young_binned_speeds, middle_binned_speeds, old_binned_speeds};
    
    % --- Step 2: Create a single plot for the current bin ---
    fig = figure('Position', [100, 100, 800, 600], 'Visible', 'on');
    hold on;
    
    % --- Step 3: Plot overlaid histograms for each age group ---
    for g_idx = 1:length(group_names)
        current_speeds = binned_data{g_idx};
        
        if isempty(current_speeds)
            fprintf('  Skipping histogram for %s group (no data in this bin).\n', group_names{g_idx});
            continue;
        end
        
        % Use MATLAB's built-in histogram function
        histogram(current_speeds, 'Normalization', 'probability', ...
                  'FaceColor', colors{g_idx}, 'FaceAlpha', 0.6, ...
                  'DisplayName', group_names{g_idx}, 'EdgeColor', 'none');
    end
    
    % --- Step 4: Finalize and save the plot ---
    hold off;
    xlabel('vDFC Speed');
    ylabel('Probability');
    title(sprintf('vdFC Distribution for %s Windows (W = %d-%d)', ...
        bin_name, min(current_bin_windows), max(current_bin_windows)));
    legend('Location', 'northeast');
    grid on;
    
    % Save the figure
    if ~exist(output_dir, 'dir')
        mkdir(output_dir);
    end
    % saveas(fig, fullfile(output_dir, sprintf('vDFC_simple_histogram_binned_%s.png', bin_name)));
    fprintf('  Saved plot to: vDFC_simple_histogram_binned_%s.png\n', bin_name);
    % close(fig); % Uncomment if you don't want the figures to remain open
end

fprintf('\nCompleted plotting simple histograms for all window bins.\n');

%% make a image_matrix for dfc_speed_series with dfc_speed series for a single sibject
fprintf('\n========== PLOTTING REPRESENTATIVE SUBJECT SELF-SIMILARITY MATRIX (W=21) ==========\n');

% --- Step 1: Define window and subject indices ---
W_rep = 21;
field_name_rep = ['W' num2str(W_rep)];

% Check if the specified window size exists in the results
if ~isfield(results_all_windows, field_name_rep)
    error('Results for window size W=%d not found. Please ensure it was processed.', W_rep);
end

% Define representative subject indices
young_subj_idx = 5;
middle_subj_idx = 8; % Middle subject
old_subj_idx = n_old_subjects - 4; % 5th from the end

fprintf('Selected representative subjects:\n');
fprintf('  Young: Subject %d\n', young_subj_idx);
fprintf('  Middle: Subject %d\n', middle_subj_idx);
fprintf('  Old: Subject %d\n', old_subj_idx);

% --- Step 2: Extract the speed series for these subjects ---
young_rep_series = results_all_windows.(field_name_rep).young_speed_series{young_subj_idx};
middle_rep_series = results_all_windows.(field_name_rep).middle_speed_series{middle_subj_idx};
old_rep_series = results_all_windows.(field_name_rep).old_speed_series{old_subj_idx};

% --- Step 3: Create the plot with 3 subplots ---
fig_img = figure('Position', [100, 100, 1800, 500], 'Visible', 'on');

% Store data in a cell array for easier looping
rep_data = {young_rep_series, middle_rep_series, old_rep_series};
rep_titles = {sprintf('18-35 Subject %d', young_subj_idx), ...
              sprintf('35-50 Subject %d', middle_subj_idx), ...
              sprintf('51-65 Subject %d', old_subj_idx)};

for i = 1:3
    subplot(1, 3, i);
    
    % Get the current subject's speed series
    current_series = rep_data{i};
    
    % --- Create the self-similarity (distance) matrix ---
    % This matrix shows the absolute difference in speed between every pair of timepoints.
    % Low values (dark colors) mean the speeds were similar at those two timepoints.
    % This is calculated efficiently using broadcasting.
    dist_matrix = abs(current_series(:) - current_series(:)');
    
    % Use imagesc to plot the matrix
    imagesc(dist_matrix);
    
    % Adjust plot aesthetics
    axis square;
    colormap('parula'); % A good colormap for this kind of data
    colorbar;
    xlabel('Timepoint');
    ylabel('Timepoint');
    title(rep_titles{i});
end

% Add a main title to the figure
sgtitle(sprintf('dFC Speed Self-Similarity Matrix (W=%d)', W_rep));

% --- Step 4: Finalize and save the plot ---
if ~exist(output_dir, 'dir')
    mkdir(output_dir);
end
saveas(fig_img, fullfile(output_dir, sprintf('vDFC_self_similarity_matrix_W%d.png', W_rep)));
fprintf('  Saved plot to: vDFC_self_similarity_matrix_W%d.png\n', W_rep);



%% Plot vDFC vs Frequency for all three groups using BuildSpeedHistogram

% Define common bins for all groups
bins = 25;

% Colors for each group
colors = {[0.2 0.6 1], [0.2 0.8 0.2], [1 0.4 0.2]};
group_names = {'18-35', '35-50', '51-65', '66-88'};

% Loop through window sizes
for w_idx = 1:length(window_sizes)
    W = window_sizes(w_idx);
    field_name = ['W' num2str(W)];
    
    % Create figure for each window size
    figure('Position', [100 + (w_idx-1)*300, 100, 1200, 600], 'Visible', 'off');
    hold on;
    
    % Plot histograms for each group
    for g_idx = 1:3
        group_speeds = results_all_windows.(field_name).([lower(group_names{g_idx}) '_dfc_speeds']);
        
        % Build histogram using BuildSpeedHistogram (suppress plotting)
        histo = BuildSpeedHistogram(group_speeds, bins, 0);
        
        % Plot histogram line
        plot(histo.BinCenters, histo.BinCounts, 'Color', colors{g_idx}, ...
             'LineWidth', 2, 'DisplayName', group_names{g_idx});
        
        % Add confidence intervals as shaded area
        fill([histo.BinCenters, fliplr(histo.BinCenters)], ...
             [histo.BinCounts_low, fliplr(histo.Bincounts_high)], ...
             colors{g_idx}, 'FaceAlpha', 0.2, 'EdgeColor', 'none', ...
             'HandleVisibility', 'off');
    end
    
    xlabel('vDFC Speed');
    ylabel('Frequency');
    title(sprintf('vDFC Speed Distribution (Window Size = %d)', W));
    legend('Location', 'best');
    grid on;
    hold off;
    
    % Save figure
    output_dir = 'C:\Codes\Event_Horizon\Work\data\images\';
    if ~exist(output_dir, 'dir')
        mkdir(output_dir);
    end
    saveas(gcf, fullfile(output_dir, sprintf('vdFC_histogram_W%d.png', W)));
    close(gcf);
end


%% Concatenate all group speed_series at each timepoint for all windows and plot + Kolmogorov-Smirnov

% Define common bins for all groups
bins = 25;

% Colors for each group
colors = {[0.2 0.6 1], [0.2 0.8 0.2], [1 0.4 0.2]};
group_names = {'18-35', '35-50', '51-65'};

% Loop through window sizes
for w_idx = 1:length(window_sizes)
    W = window_sizes(w_idx);
    field_name = ['W' num2str(W)];
    
    % Concatenate all speed_series across timepoints for each group
    young_all_speeds = vertcat(results_all_windows.(field_name).young_speed_series{:});
    middle_all_speeds = vertcat(results_all_windows.(field_name).middle_speed_series{:});
    old_all_speeds = vertcat(results_all_windows.(field_name).old_speed_series{:});
    
    % Create figure for histogram
    figure('Position', [100 + (w_idx-1)*300, 100, 1200, 600], 'Visible', 'off');
    hold on;
    
    % Plot histograms for each group using concatenated speed series
    for g_idx = 1:3
        if g_idx == 1
            group_speeds = young_all_speeds;
        elseif g_idx == 2
            group_speeds = middle_all_speeds;
        else
            group_speeds = old_all_speeds;
        end
        
        % Build histogram using BuildSpeedHistogram
        histo = BuildSpeedHistogram(group_speeds, bins, 0);
        
        % Plot histogram line
        plot(histo.BinCenters, histo.BinCounts, 'Color', colors{g_idx}, ...
             'LineWidth', 2, 'DisplayName', group_names{g_idx});
        
        % Add confidence intervals as shaded area
        fill([histo.BinCenters, fliplr(histo.BinCenters)], ...
             [histo.BinCounts_low, fliplr(histo.Bincounts_high)], ...
             colors{g_idx}, 'FaceAlpha', 0.2, 'EdgeColor', 'none', ...
             'HandleVisibility', 'off');
    end
    
    xlabel('vDFC Speed (All Timepoints)');
    ylabel('Frequency');
    title(sprintf('vDFC Speed Distribution - All Timepoints (Window Size = %d)', W));
    legend('Location', 'best');
    grid on;
    hold off;
    
    % Save histogram figure
    output_dir = 'C:\Codes\Event_Horizon\Work\data\images\age_vs_vDFC';
    if ~exist(output_dir, 'dir')
        mkdir(output_dir);
    end
    saveas(gcf, fullfile(output_dir, sprintf('vDFC_histogram_alltimepoints_W%d.png', W)));
    close(gcf);
    
    % Perform Kolmogorov-Smirnov tests on concatenated speed series
    fprintf('Window Size %d - Kolmogorov-Smirnov tests (concatenated speed series):\n', W);
    
    % Pairwise KS tests
    [h_ym, p_ym] = kstest2(young_all_speeds, middle_all_speeds);
    [h_yo, p_yo] = kstest2(young_all_speeds, old_all_speeds);
    [h_mo, p_mo] = kstest2(middle_all_speeds, old_all_speeds);
    
    fprintf('  18-35 vs 35-50: p = %.6f, h = %d\n', p_ym, h_ym);
    fprintf('  18-35 vs 51-65: p = %.6f, h = %d\n', p_yo, h_yo);
    fprintf('  35-50 vs 51-65: p = %.6f, h = %d\n', p_mo, h_mo);
end

fprintf('\nCompleted histogram plots and Kolmogorov-Smirnov tests')


%% Plot the significance graph:




%% Get the dFC speeds for during events and between events for each group

% the event files are in:
event_file = 'c:\Datasets\Main\EventsBYDCopy.csv';
% Import event file columns
event_data = readtable(event_file);
between_boundary_events = event_data.Between_boundary;  % Second last column
boundary_events = event_data.Event_windows;           %

% get vdfc data only at the events and between events
% Bin vDFC speed series values for between boundary and event boundary timepoints with length adjustment

% Get indices for event and between-event timepoints
event_indices = find(boundary_events == 1);
between_event_indices = find(between_boundary_events == 1);

% Initialize storage for binned values
for w_idx = 1:length(window_sizes)
    W = window_sizes(w_idx);
    field_name = ['W' num2str(W)];
    
    % Process each group
    for g_idx = 1:length(groups)
        group_name = groups{g_idx};
        speed_series = results_all_windows.(field_name).([group_name '_speed_series']);
        
        % Initialize storage for this group
        event_speeds = [];
        between_event_speeds = [];
        
        % Extract speeds for each subject
        for subj = 1:length(speed_series)
            subj_speeds = speed_series{subj};
            speed_series_length = length(subj_speeds);
            
            % Truncate event indices to match speed series length
            valid_event_indices = event_indices(event_indices <= speed_series_length);
            valid_between_event_indices = between_event_indices(between_event_indices <= speed_series_length);
            
            % Extract event boundary speeds (only valid indices)
            if ~isempty(valid_event_indices)
                event_speeds = [event_speeds; subj_speeds(valid_event_indices)];
            end
            
            % Extract between-event boundary speeds (only valid indices)
            if ~isempty(valid_between_event_indices)
                between_event_speeds = [between_event_speeds; subj_speeds(valid_between_event_indices)];
            end
        end
        
        % Store binned results
        results_all_windows.(field_name).([group_name '_event_speeds']) = event_speeds;
        results_all_windows.(field_name).([group_name '_between_event_speeds']) = between_event_speeds;
    end
end

fprintf('Completed binning vDFC speeds for event and between-event timepoints with length adjustment.\n');
% Plot event and between-event vDFC speeds for each group using BuildSpeedHistogram

%% plotting of events vs non-events distribution
% Define common bins for all groups
bins = 25;

% Colors for each group
colors = {[0.2 0.6 1], [0.2 0.8 0.2], [1 0.4 0.2]};
group_names = {'Young', 'Middle', 'Old'};

% Loop through window sizes
for w_idx = 1:length(window_sizes)
    W = window_sizes(w_idx);
    field_name = ['W' num2str(W)];
    
    % Create figure for event speeds
    figure('Position', [100 + (w_idx-1)*300, 100, 1200, 600], 'Visible', 'off');
    hold on;
    
    % Plot histograms for each group - EVENT SPEEDS
    for g_idx = 1:3
        group_name = lower(group_names{g_idx});
        event_speeds = results_all_windows.(field_name).([group_name '_event_speeds']);
        
        % Build histogram using BuildSpeedHistogram
        histo = BuildSpeedHistogram(event_speeds, bins, 0);
        
        % Plot histogram line
        plot(histo.BinCenters, histo.BinCounts, 'Color', colors{g_idx}, ...
             'LineWidth', 2, 'DisplayName', group_names{g_idx});
        
        % Ensure all vectors are row vectors before concatenation
 %       bin_centers = histo.BinCenters(:)';
 %       bin_low = histo.BinCounts_low(:)';
 %       bin_high = histo.Bincounts_high(:)';
        
 %       fill([bin_centers, fliplr(bin_centers)], ...
 %            [bin_low, fliplr(bin_high)], ...
 %            colors{g_idx}, 'FaceAlpha', 0.2, 'EdgeColor', 'none', ...
 %            'HandleVisibility', 'off');
    end
    
    xlabel('vDFC Speed (Event Boundaries)');
    ylabel('Frequency');
    title(sprintf('vDFC Speed Distribution - Event Boundaries (Window Size = %d)', W));
    legend('Location', 'best');
    grid on;
    hold off;
    
    % Save event figure
    output_dir = 'C:\Codes\Event_Horizon\Work\data\images\age_vs_vDFC';
    if ~exist(output_dir, 'dir')
        mkdir(output_dir);
    end
    saveas(gcf, fullfile(output_dir, sprintf('vDFC_histogram_events_W%d.png', W)));
    close(gcf);
    
    % Create figure for between-event speeds
    figure('Position', [100 + (w_idx-1)*300, 100, 1200, 600], 'Visible', 'off');
    hold on;
    
    % Plot histograms for each group - BETWEEN-EVENT SPEEDS
    for g_idx = 1:3
        group_name = lower(group_names{g_idx});
        between_event_speeds = results_all_windows.(field_name).([group_name '_between_event_speeds']);
        
        % Build histogram using BuildSpeedHistogram
        histo = BuildSpeedHistogram(between_event_speeds, bins, 0);
        
        % Plot histogram line
        plot(histo.BinCenters, histo.BinCounts, 'Color', colors{g_idx}, ...
             'LineWidth', 2, 'DisplayName', group_names{g_idx});
        
        % Add confidence intervals as shaded area
%        fill([histo.BinCenters, fliplr(histo.BinCenters)], ...
%             [histo.BinCounts_low, fliplr(histo.Bincounts_high)], ...
%             colors{g_idx}, 'FaceAlpha', 0.2, 'EdgeColor', 'none', ...
%             'HandleVisibility', 'off');
    end
    
    xlabel('vDFC Speed (Between Events)');
    ylabel('Frequency');
    title(sprintf('vDFC Speed Distribution - Between Events (Window Size = %d)', W));
    legend('Location', 'best');
    grid on;
    hold off;
    
    % Save between-event figure
    saveas(gcf, fullfile(output_dir, sprintf('vDFC_histogram_between_events_W%d.png', W)));
    close(gcf);
end

fprintf('Completed plotting event and between-event vDFC speed histograms for all')




%% Analysis 1: Directional Change of vDFC Distribution (Events vs Between-Events)

% Initialize storage for directional analysis
directional_results = struct();

for w_idx = 1:length(window_sizes)
    W = window_sizes(w_idx);
    field_name = ['W' num2str(W)];
    
    fprintf('Analyzing directional changes for Window Size %d\n', W);
    
    for g_idx = 1:length(groups)
        group_name = groups{g_idx};
        
        % Get event and between-event speeds
        event_speeds = results_all_windows.(field_name).([group_name '_event_speeds']);
        between_speeds = results_all_windows.(field_name).([group_name '_between_event_speeds']);
        
        % Calculate distributional measures
        event_mean = mean(event_speeds);
        between_mean = mean(between_speeds);
        
        event_median = median(event_speeds);
        between_median = median(between_speeds);
        
        event_std = std(event_speeds);
        between_std = std(between_speeds);
        
        % Directional analysis
        mean_shift = event_mean - between_mean;  % Positive = speeding up during events
        median_shift = event_median - between_median;
        variability_change = event_std - between_std;  % Positive = more variable during events
        
        % Effect size (Cohen's d)
        pooled_std = sqrt(((length(event_speeds)-1)*event_std^2 + (length(between_speeds)-1)*between_std^2) / ...
                         (length(event_speeds) + length(between_speeds) - 2));
        cohens_d = mean_shift / pooled_std;
        
        % Statistical tests
        [h_ttest, p_ttest] = ttest2(event_speeds, between_speeds);
        [p_ks, h_ks] = kstest2(event_speeds, between_speeds);
        [p_ranksum, h_ranksum] = ranksum(event_speeds, between_speeds);
        
        % Store results
        directional_results.(field_name).(group_name) = struct(...
            'mean_shift', mean_shift, ...
            'median_shift', median_shift, ...
            'variability_change', variability_change, ...
            'cohens_d', cohens_d, ...
            'ttest_p', p_ttest, ...
            'ks_p', p_ks, ...
            'ranksum_p', p_ranksum, ...
            'event_mean', event_mean, ...
            'between_mean', between_mean);
    end
end

% Visualize directional changes across window sizes
figure('Position', [100, 100, 1500, 500]);

subplot(1, 3, 1);
hold on;
for g_idx = 1:length(groups)
    group_name = groups{g_idx};
    mean_shifts = arrayfun(@(w) directional_results.(['W' num2str(window_sizes(w))]).(group_name).mean_shift, 1:length(window_sizes));
    plot(window_sizes, mean_shifts, 'o-', 'LineWidth', 2, 'DisplayName', group_names{g_idx}, 'Color', colors{g_idx});
end
axhline(0, '--k', 'Alpha', 0.5);
xlabel('Window Size');
ylabel('Mean Shift (Event - Between)');
title('Directional Change: Mean Speed');
legend('Location', 'best');
grid on;

subplot(1, 3, 2);
hold on;
for g_idx = 1:length(groups)
    group_name = groups{g_idx};
    cohens_d = arrayfun(@(w) directional_results.(['W' num2str(window_sizes(w))]).(group_name).cohens_d, 1:length(window_sizes));
    plot(window_sizes, cohens_d, 's-', 'LineWidth', 2, 'DisplayName', group_names{g_idx}, 'Color', colors{g_idx});
end
axhline(0, '--k', 'Alpha', 0.5);
xlabel('Window Size');
ylabel("Effect Size (Cohen's D)");
title('Effect Size: Events vs Between-Events');
legend('Location', 'best');
grid on;

subplot(1, 3, 3);
hold on;
for g_idx = 1:length(groups)
    group_name = groups{g_idx};
    var_changes = arrayfun(@(w) directional_results.(['W' num2str(window_sizes(w))]).(group_name).variability_change, 1:length(window_sizes));
    plot(window_sizes, var_changes, '^-', 'LineWidth', 2, 'DisplayName', group_names{g_idx}, 'Color', colors{g_idx});
end
axhline(0, '--k', 'Alpha', 0.5);
xlabel('Window Size');
ylabel('Variability Change (Event - Between)');
title('Variability Change');
legend('Location', 'best');
grid on;

saveas(gcf, fullfile(output_dir, 'directional_changes_analysis.png'));
close(gcf);


%% Summarize the results of the directional analysis
fprintf('\n========== DIRECTIONAL ANALYSIS SUMMARY ==========\n');

for w_idx = 1:length(window_sizes)
    W = window_sizes(w_idx);
    field_name = ['W' num2str(W)];
    
    fprintf('\nWindow Size %d Results:\n', W);
    fprintf('%-8s | %-12s | %-12s | %-12s | %-10s | %-10s\n', ...
        'Group', 'Event Mean', 'Between Mean', 'Mean Shift', 'Direction', 'Significant');
    fprintf('%s\n', repmat('-', 1, 80));
    
    for g_idx = 1:length(groups)
        group_name = groups{g_idx};
        result = directional_results.(field_name).(group_name);
        
        % Determine direction
        if result.mean_shift > 0
            direction = 'INCREASE';
        else
            direction = 'DECREASE';
        end
        
        % Determine significance
        if result.ttest_p < 0.05
            significant = 'YES';
        else
            significant = 'NO';
        end
        
        fprintf('%-8s | %-12.5f | %-12.5f | %-12.5f | %-10s | %-10s\n', ...
            upper(group_name), result.event_mean, result.between_mean, ...
            result.mean_shift, direction, significant);
    end
end

%% Create summary matrix for visualization
summary_matrix = zeros(length(window_sizes), length(groups));
significance_matrix = zeros(length(window_sizes), length(groups));

for w_idx = 1:length(window_sizes)
    W = window_sizes(w_idx);
    field_name = ['W' num2str(W)];
    
    for g_idx = 1:length(groups)
        group_name = groups{g_idx};
        result = directional_results.(field_name).(group_name);
        
        summary_matrix(w_idx, g_idx) = result.mean_shift;
        significance_matrix(w_idx, g_idx) = result.ttest_p < 0.05;
    end
end

%% Plot 1: Speed change direction across window sizes
figure('Position', [100, 100, 1200, 800]);

% Main heatmap
subplot(2, 2, [1, 2]);
imagesc(summary_matrix');
colorbar;
title('Mean Speed Change (Event - Between) Across Window Sizes and Groups');
xlabel('Window Size Index');
ylabel('Age Group');
yticks(1:length(groups));
yticklabels({'Young', 'Middle', 'Old'});
xticks(1:length(window_sizes));
xticklabels(arrayfun(@num2str, window_sizes, 'UniformOutput', false));

% Add significance markers
hold on;
[sig_rows, sig_cols] = find(significance_matrix');
for i = 1:length(sig_rows)
    plot(sig_cols(i), sig_rows(i), 'k*', 'MarkerSize', 15, 'LineWidth', 2);
end
hold off;

% Line plot showing trends
subplot(2, 2, 3);
hold on;
for g_idx = 1:length(groups)
    plot(window_sizes, summary_matrix(:, g_idx), 'o-', 'LineWidth', 2, ...
         'Color', colors{g_idx}, 'DisplayName', group_names{g_idx});
end
%axhline(0, '--k', 'LineWidth', 1);
xlabel('Window Size');
ylabel('Mean Speed Change');
title('Speed Change Trends by Window Size');
legend('Location', 'best');
grid on;

% Bar plot for overall effect
subplot(2, 2, 4);
overall_effects = mean(summary_matrix, 1);
bar(overall_effects, 'FaceColor', 'flat');
colormap(gca, [colors{1}; colors{2}; colors{3}]);
xlabel('Age Group');
ylabel('Average Speed Change');
title('Overall Speed Change by Group');
xticklabels({'Young', 'Middle', 'Old'});
grid on;

saveas(gcf, fullfile(output_dir, 'directional_analysis_summary.png'));

%% Plot 2: Histograms of speed increase/decrease for all analysis methods

%% Plot 2: Histograms of speed increase/decrease for all analysis methods (excluding first two windows)

% Collect all mean shifts across all conditions (excluding first two windows)
all_shifts_filtered = summary_matrix(3:end, :);  % Remove first two rows (windows)
all_shifts = all_shifts_filtered(:);
young_shifts = all_shifts_filtered(:, 1);
middle_shifts = all_shifts_filtered(:, 2);
old_shifts = all_shifts_filtered(:, 3);

figure('Position', [100, 100, 1500, 600]);

% Histogram 1: All shifts combined
subplot(1, 3, 1);
histogram(all_shifts, 15, 'Normalization', 'probability', 'FaceAlpha', 0.7);
yline(0, '--k', 'LineWidth', 2);
xlabel('Speed Change (Event - Between)');
ylabel('Probability');
title('Distribution of All Speed Changes');
grid on;

% Add statistics
mean_shift = mean(all_shifts);
median_shift = median(all_shifts);
text(0.05, 0.95, sprintf('Mean: %.4f\nMedian: %.4f', mean_shift, median_shift), ...
     'Units', 'normalized', 'VerticalAlignment', 'top', ...
     'BackgroundColor', 'white', 'EdgeColor', 'black');

% Histogram 2: By group
subplot(1, 3, 2);
hold on;
histogram(young_shifts, 10, 'Normalization', 'probability', 'FaceAlpha', 0.7, ...
          'FaceColor', colors{1}, 'DisplayName', 'Young');
histogram(middle_shifts, 10, 'Normalization', 'probability', 'FaceAlpha', 0.7, ...
          'FaceColor', colors{2}, 'DisplayName', 'Middle');
histogram(old_shifts, 10, 'Normalization', 'probability', 'FaceAlpha', 0.7, ...
          'FaceColor', colors{3}, 'DisplayName', 'Old');
yline(0, '--k', 'LineWidth', 2);
xlabel('Speed Change (Event - Between)');
ylabel('Probability');
title('Speed Changes by Age Group');
legend('Location', 'best');
grid on;

% Histogram 3: Effect sizes (Cohen's d) - excluding first two windows
subplot(1, 3, 3);
all_cohens_d = [];
for w_idx = 3:length(window_sizes)  % Start from 3rd window
    W = window_sizes(w_idx);
    field_name = ['W' num2str(W)];
    for g_idx = 1:length(groups)
        group_name = groups{g_idx};
        all_cohens_d = [all_cohens_d; directional_results.(field_name).(group_name).cohens_d];
    end
end

histogram(all_cohens_d, 15, 'Normalization', 'probability', 'FaceAlpha', 0.7, 'FaceColor', [0.5 0.5 0.5]);
yline(0, '--k', 'LineWidth', 2);
yline(0.2, '--r', 'LineWidth', 1);  % Small effect
yline(0.5, '--r', 'LineWidth', 1);  % Medium effect
yline(0.8, '--r', 'LineWidth', 1);  % Large effect
xlabel("Effect Size (Cohen's d)");
ylabel('Probability');
title('Distribution of Effect Sizes');
grid on;

% Add effect size interpretation
text(0.05, 0.95, 'Effect Size:\n0.2 = Small\n0.5 = Medium\n0.8 = Large', ...
     'Units', 'normalized', 'VerticalAlignment', 'top', ...
     'BackgroundColor', 'white', 'EdgeColor', 'black');

saveas(gcf, fullfile(output_dir, 'speed_change_histograms_filtered.png'));

%% test speed changes per age group



%% Update summary statistics (excluding first two windows)
fprintf('\nFiltered analysis (excluding first two windows W=3,12):\n');
fprintf('Summary: Speed changes range from %.4f to %.4f\n', min(all_shifts), max(all_shifts));
fprintf('Overall trend: %.1f%% of conditions show speed increase during events\n', ...
        100 * sum(all_shifts > 0) / length(all_shifts));
fprintf('Mean effectsize: %.4f\n', mean(all_cohens_d));
%% Export detailed directional results to .mat file
save(fullfile(output_dir, 'directional_analysis_detailed.mat'), ...
     'directional_results', 'summary_matrix', 'significance_matrix', ...
     'window_sizes', 'groups', 'group_names');

fprintf('\nDirectional analysis completed and saved.\n');
fprintf('Summary: Speed changes range from %.4f to %.4f\n', min(all_shifts), max(all_shifts));
fprintf('Overall trend: %.1f%% of conditions show speed increase during events\n', ...
        100 * sum(all_shifts > 0) / length(all_shifts));




%% Analysis 2: Age Effect on Event Processing Across Window Sizes

% Prepare age data
all_ages = [young_ages; middle_ages; old_ages];

% remove the first two windows
all_ages_filtered = all_ages(3:end, :);  % Remove first two windows

% Initialize storage for age analysis
age_analysis_results = struct();

for w_idx = 1:length(window_sizes)
    W = window_sizes(w_idx);
    field_name = ['W' num2str(W)];
    
    fprintf('Analyzing age effects for Window Size %d\n', W);
    
    % Calculate median event and between-event speeds for each group
    young_event_median = median(results_all_windows.(field_name).young_event_speeds);
    young_between_median = median(results_all_windows.(field_name).young_between_event_speeds);
    young_event_diff = young_event_median - young_between_median;

    middle_event_median = median(results_all_windows.(field_name).middle_event_speeds);
    middle_between_median = median(results_all_windows.(field_name).middle_between_event_speeds);
    middle_event_diff = middle_event_median - middle_between_median;

    old_event_median = median(results_all_windows.(field_name).old_event_speeds);
    old_between_median = median(results_all_windows.(field_name).old_between_event_speeds);
    old_event_diff = old_event_median - old_between_median;
    
    event_between_diff = [young_event_diff; middle_event_diff; old_event_diff];

    % test if the distribution of event_between_diff is significantly different across age groups
    [p_ym, h_ym] = kstest2(young_event_diff, middle_event_diff);
    [p_yo, h_yo] = kstest2(young_event_diff, old_event_diff);
    [p_mo, h_mo] = kstest2(middle_event_diff, old_event_diff);
    fprintf('  KS Test Results:\n');
    fprintf('    Young vs Middle: p = %.6f, h = %d\n', p_ym, h_ym);
    fprintf('    Young vs Old: p = %.6f, h = %d\n', p_yo, h_yo);
    fprintf('    Middle vs Old: p = %.6f, h = %d\n', p_mo, h_mo);



end

%% Visualize age effects across window sizes
figure('Position', [100, 100, 1800, 600]);

subplot(1, 3, 1);
hold on;
event_corrs = arrayfun(@(w) age_analysis_results.(['W' num2str(window_sizes(w))]).r_event_age, 1:length(window_sizes));
between_corrs = arrayfun(@(w) age_analysis_results.(['W' num2str(window_sizes(w))]).r_between_age, 1:length(window_sizes));
plot(window_sizes, event_corrs, 'ro-', 'LineWidth', 2, 'DisplayName', 'Event Speeds');
plot(window_sizes, between_corrs, 'bo-', 'LineWidth', 2, 'DisplayName', 'Between-Event Speeds');
yline(0, '--k', 'LineWidth', 1);
xlabel('Window Size');
ylabel('Correlation with Age');
title('Age Correlation: Speed vs Age');
legend('Location', 'best');
grid on;

subplot(1, 3, 2);
diff_corrs = arrayfun(@(w) age_analysis_results.(['W' num2str(window_sizes(w))]).r_diff_age, 1:length(window_sizes));
plot(window_sizes, diff_corrs, 'go-', 'LineWidth', 2, 'DisplayName', 'Event-Between Difference');
yline(0, '--k', 'LineWidth', 1);
xlabel('Window Size');
ylabel('Correlation with Age');
title('Age Effect on Event Processing Difference');
legend('Location', 'best');
grid on;

subplot(1, 3, 3);
hold on;
for w_idx = 1:length(window_sizes)
    W = window_sizes(w_idx);
    field_name = ['W' num2str(W)];
    group_ages = [mean(young_ages), mean(middle_ages), mean(old_ages)];
    diffs = age_analysis_results.(field_name).event_between_diff;
    scatter(group_ages, diffs, 100, 'filled', 'DisplayName', sprintf('W=%d', W));
end
xlabel('Age Group (Mean Age)');
ylabel('Event - Between Speed Difference');
title('Age vs Event Processing Difference');
legend('Location', 'best');
grid on;

saveas(gcf, fullfile(output_dir, 'age_effects_analysis.png'));
%%
% Visualize age effects - simplified to show dFC speed slowing with age
figure('Position', [100, 100, 1200, 400]);

% Plot 1: Event speeds by age group
subplot(1, 3, 1);
group_ages = [mean(young_ages), mean(middle_ages), mean(old_ages)];
event_means = [];
between_means = [];

for w_idx = 1:length(window_sizes)
    W = window_sizes(w_idx);
    field_name = ['W' num2str(W)];
    
    young_event = mean(results_all_windows.(field_name).young_event_speeds);
    middle_event = mean(results_all_windows.(field_name).middle_event_speeds);
    old_event = mean(results_all_windows.(field_name).old_event_speeds);
    
    event_means = [event_means; young_event, middle_event, old_event];
end

% Average across all windows
avg_event_means = mean(event_means, 1);
bar(avg_event_means, 'FaceColor', 'flat');
colormap(gca, [colors{1}; colors{2}; colors{3}]);
xlabel('Age Group');
ylabel('Average dFC Speed (Events)');
title('dFC Speed During Events');
xticklabels({'Young', 'Middle', 'Old'});
grid on;

% Plot 2: Between-event speeds by age group
subplot(1, 3, 2);
between_means = [];

for w_idx = 1:length(window_sizes)
    W = window_sizes(w_idx);
    field_name = ['W' num2str(W)];
    
    young_between = mean(results_all_windows.(field_name).young_between_event_speeds);
    middle_between = mean(results_all_windows.(field_name).middle_between_event_speeds);
    old_between = mean(results_all_windows.(field_name).old_between_event_speeds);
    
    between_means = [between_means; young_between, middle_between, old_between];
end

% Average across all windows
avg_between_means = mean(between_means, 1);
bar(avg_between_means, 'FaceColor', 'flat');
colormap(gca, [colors{1}; colors{2}; colors{3}]);
xlabel('Age Group');
ylabel('Average dFC Speed (Between Events)');
title('dFC Speed Between Events');
xticklabels({'Young', 'Middle', 'Old'});
grid on;

% Plot 3: Age vs dFC speed correlation
subplot(1, 3, 3);
all_event_speeds = [avg_event_means(1), avg_event_means(2), avg_event_means(3)];
all_between_speeds = [avg_between_means(1), avg_between_means(2), avg_between_means(3)];

plot(group_ages, all_event_speeds, 'ro-', 'LineWidth', 2, 'MarkerSize', 8, 'DisplayName', 'Events');
hold on;
plot(group_ages, all_between_speeds, 'bo-', 'LineWidth', 2, 'MarkerSize', 8, 'DisplayName', 'Between Events');

% Add trend lines
p_event = polyfit(group_ages, all_event_speeds, 1);
p_between = polyfit(group_ages, all_between_speeds, 1);
age_range = linspace(min(group_ages), max(group_ages), 100);
plot(age_range, polyval(p_event, age_range), 'r--', 'Alpha', 0.7);
plot(age_range, polyval(p_between, age_range), 'b--', 'Alpha', 0.7);

xlabel('Age (years)');
ylabel('dFC Speed');
title('dFC Speed vs Age');
legend('Location', 'best');
grid on;

% Calculate and display correlations
[r_event, p_event_corr] = corr(group_ages', all_event_speeds');
[r_between, p_between_corr] = corr(group_ages', all_between_speeds');

text(0.05, 0.95, sprintf('Events: r=%.3f, p=%.3f\nBetween: r=%.3f, p=%.3f', ...
    r_event, p_event_corr, r_between, p_between_corr), ...
    'Units', 'normalized', 'VerticalAlignment', 'top', ...
    'BackgroundColor', 'white', 'EdgeColor', 'black');

saveas(gcf, fullfile(output_dir, 'age_dfc_slowing_analysis.png'));

% Print summary
fprintf('\n=== AGE-RELATED dFC SLOWING ANALYSIS ===\n');
fprintf('Event speeds: Young=%.4f, Middle=%.4f, Old=%.4f\n', avg_event_means);
fprintf('Between speeds: Young=%.4f, Middle=%.4f, Old=%.4f\n', avg_between_means);
fprintf('Event correlation with age: r=%.3f, p=%.3f\n', r_event, p_event_corr);
fprintf('Between correlation with age: r=%.3f, p=%.3f\n', r_between, p_between_corr);

if r_event < 0 && p_event_corr < 0.05
    fprintf('Result: Significant dFC SLOWING during events with age\n');
elseif r_event > 0 && p_event_corr < 0.05
    fprintf('Result: Significant dFC SPEEDING during events with age\n');
else
end

%% median events - median between events diff significance accross age groups

% Initialize storage for individual subject differences
age_diff_analysis = struct();

for w_idx = 1:length(window_sizes)
    W = window_sizes(w_idx);
    field_name = ['W' num2str(W)];
    
    fprintf('\nAnalyzing individual subject differences for Window Size %d\n', W);
    
    % Get event and between-event indices
    event_indices = find(boundary_events == 1);
    between_event_indices = find(between_boundary_events == 1);
    
    % Process each group
    group_diffs = cell(3, 1);
    group_names_local = {'young', 'middle', 'old'};
    
    for g_idx = 1:3
        group_name = group_names_local{g_idx};
        speed_series = results_all_windows.(field_name).([group_name '_speed_series']);
        
        individual_diffs = [];
        
        % Calculate difference for each subject
        for subj = 1:length(speed_series)
            subj_speeds = speed_series{subj};
            speed_series_length = length(subj_speeds);
            
            % Get valid indices
            valid_event_indices = event_indices(event_indices <= speed_series_length);
            valid_between_indices = between_event_indices(between_event_indices <= speed_series_length);
            
            if ~isempty(valid_event_indices) && ~isempty(valid_between_indices)
                subj_event_median = median(subj_speeds(valid_event_indices));
                subj_between_median = median(subj_speeds(valid_between_indices));
                subj_diff = subj_event_median - subj_between_median;
                individual_diffs = [individual_diffs; subj_diff];
            end
        end
        
        group_diffs{g_idx} = individual_diffs;
    end
    
    % Store results
    age_diff_analysis.(field_name) = struct(...
        'young_diffs', group_diffs{1}, ...
        'middle_diffs', group_diffs{2}, ...
        'old_diffs', group_diffs{3});
    
    % Perform KS tests
    [h_yo, p_yo] = kstest2(group_diffs{1}, group_diffs{3});
    [h_mo, p_mo] = kstest2(group_diffs{2}, group_diffs{3});
    [h_ym, p_ym] = kstest2(group_diffs{1}, group_diffs{2});
    
    fprintf('Window %d - KS Test Young vs Old: p = %.6f, h = %d\n', W, p_yo, h_yo);
    fprintf('Window %d - KS Test Middle vs Old: p = %.6f, h = %d\n', W, p_mo, h_mo);
    fprintf('Window %d - KS Test Young vs Middle: p = %.6f, h = %d\n', W, p_ym, h_ym);
    
    % Store KS test results
    age_diff_analysis.(field_name).ks_young_old_p = p_yo;
    age_diff_analysis.(field_name).ks_young_old_h = h_yo;
    age_diff_analysis.(field_name).ks_middle_old_p = p_mo;
    age_diff_analysis.(field_name).ks_middle_old_h = h_mo;
    age_diff_analysis.(field_name).ks_young_middle_p = p_ym;
    age_diff_analysis.(field_name).ks_young_middle_h = h_ym;

end

%% Export KS test results to Excel file with Windows as rows and Analysis Statistics as columns

% Create a comprehensive table for KS test results
% Rows = Windows, Columns = Analysis Statistics
ks_results_table = table();

% Initialize the table with window sizes
ks_results_table.Window = window_sizes';

% Add columns for each comparison's p-values and significance
for w_idx = 1:length(window_sizes)
    W = window_sizes(w_idx);
    field_name = ['W' num2str(W)];
    
    % Get KS test results for this window
    ks_data = age_diff_analysis.(field_name);
    
    % Store results for this row (window)
    ks_results_table.Young_vs_Old_p(w_idx) = ks_data.ks_young_old_p;
    ks_results_table.Young_vs_Old_h(w_idx) = ks_data.ks_young_old_h;
    if ks_data.ks_young_old_h == 1
        ks_results_table.Young_vs_Old_sig{w_idx} = 'Yes';
    else
        ks_results_table.Young_vs_Old_sig{w_idx} = 'No';
    end
    
    ks_results_table.Middle_vs_Old_p(w_idx) = ks_data.ks_middle_old_p;
    ks_results_table.Middle_vs_Old_h(w_idx) = ks_data.ks_middle_old_h;
    if ks_data.ks_middle_old_h == 1
        ks_results_table.Middle_vs_Old_sig{w_idx} = 'Yes';
    else
        ks_results_table.Middle_vs_Old_sig{w_idx} = 'No';
    end
    
    ks_results_table.Young_vs_Middle_p(w_idx) = ks_data.ks_young_middle_p;
    ks_results_table.Young_vs_Middle_h(w_idx) = ks_data.ks_young_middle_h;
    if ks_data.ks_young_middle_h == 1
        ks_results_table.Young_vs_Middle_sig{w_idx} = 'Yes';
    else
        ks_results_table.Young_vs_Middle_sig{w_idx} = 'No';
    end
    
    % Add group means and standard deviations
    ks_results_table.Young_Mean(w_idx) = mean(age_diff_analysis.(field_name).young_diffs);
    ks_results_table.Young_Std(w_idx) = std(age_diff_analysis.(field_name).young_diffs);
    ks_results_table.Middle_Mean(w_idx) = mean(age_diff_analysis.(field_name).middle_diffs);
    ks_results_table.Middle_Std(w_idx) = std(age_diff_analysis.(field_name).middle_diffs);
    ks_results_table.Old_Mean(w_idx) = mean(age_diff_analysis.(field_name).old_diffs);
    ks_results_table.Old_Std(w_idx) = std(age_diff_analysis.(field_name).old_diffs);
end

% Display the table
fprintf('\n=== KS TEST RESULTS SUMMARY (Windows as Rows) ===\n');
disp(ks_results_table);

% Export to Excel file
excel_filename = fullfile(output_dir, 'KS_Test_Results_by_Window.xlsx');
writetable(ks_results_table, excel_filename);

fprintf('\nKS test results exported to: %s\n', excel_filename);
fprintf('Table structure: Rows = Window sizes, Columns = Analysis statistics\n');

% Print summary
fprintf('\n=== SUMMARY: Individual Median Differences ===\n');
for w_idx = 1:length(window_sizes)
    W = window_sizes(w_idx);
    field_name = ['W' num2str(W)];
    
    young_mean = mean(age_diff_analysis.(field_name).young_diffs);
    old_mean = mean(age_diff_analysis.(field_name).old_diffs);
    p_val = age_diff_analysis.(field_name).ks_young_old_p;
    
    fprintf('W=%d: Young=%.4f, Old=%.4f, p=%.4f\n', W, young_mean, old_mean, p_val);
end

% Save results
save(fullfile(output_dir, 'individual_median_differences.mat'), 'age_diff_analysis');

fprintf('\nStatistical analysis completed. No plots generated.\n');

%% Visualization and summary
figure('Position', [100, 100, 1200, 400]);

% Plot differences for each window
for w_idx = 1:length(window_sizes)
    W = window_sizes(w_idx);
    field_name = ['W' num2str(W)];
    
    subplot(1, 3, w_idx);
    
    young_diffs = age_diff_analysis.(field_name).young_diffs;
    old_diffs = age_diff_analysis.(field_name).old_diffs;
    
    % Box plot
    all_diffs = [young_diffs; old_diffs];
    group_labels = [repmat({'Young'}, length(young_diffs), 1); ...
                    repmat({'Old'}, length(old_diffs), 1)];
    
    boxplot(all_diffs, group_labels);
    yline(0, '--k', 'LineWidth', 1);
    ylabel('Event - Between Median Difference');
    title(sprintf('W=%d (p=%.3f)', W, age_diff_analysis.(field_name).ks_young_old_p));
    grid on;
end

saveas(gcf, fullfile(output_dir, 'individual_median_differences.png'));

% Print summary
fprintf('\n=== SUMMARY: Individual Median Differences ===\n');
for w_idx = 1:length(window_sizes)
    W = window_sizes(w_idx);
    field_name = ['W' num2str(W)];
    
    young_mean = mean(age_diff_analysis.(field_name).young_diffs);
    old_mean = mean(age_diff_analysis.(field_name).old_diffs);
    p_val = age_diff_analysis.(field_name).ks_young_old_p;
    
    fprintf('W=%d: Young=%.4f, Old=%.4f, p=%.4f\n', W, young_mean, old_mean, p_val);
end

% Save results
save(fullfile(output_dir, 'individual_median_differences.mat'), 'age_diff_analysis');



%% Analysis 3: Comprehensive Statistical Testing

% Create summary table
summary_table = table();
row_idx = 1;

for w_idx = 1:length(window_sizes)
    W = window_sizes(w_idx);
    field_name = ['W' num2str(W)];
    
    for g_idx = 1:length(groups)
        group_name = groups{g_idx};
        
        % Get results
        dir_result = directional_results.(field_name).(group_name);
        
        % Add to table
        summary_table.Window(row_idx) = W;
        summary_table.Group{row_idx} = group_names{g_idx};
        summary_table.MeanShift(row_idx) = dir_result.mean_shift;
        summary_table.CohensD(row_idx) = dir_result.cohens_d;
        summary_table.TTest_p(row_idx) = dir_result.ttest_p;
        summary_table.KS_p(row_idx) = dir_result.ks_p;
        summary_table.Significant(row_idx) = dir_result.ttest_p < 0.05;
        
        row_idx = row_idx + 1;
    end
end

% Display summary
fprintf('\n=== DIRECTIONAL CHANGE SUMMARY ===\n');
disp(summary_table);

% Save results
writetable(summary_table, fullfile(output_dir, 'directional_analysis_summary.csv'));

% Age analysis summary
age_summary = table();
for w_idx = 1:length(window_sizes)
    W = window_sizes(w_idx);
    field_name = ['W' num2str(W)];
    age_result = age_analysis_results.(field_name);
    
    age_summary.Window(w_idx) = W;
    age_summary.EventAge_r(w_idx) = age_result.r_event_age;
    age_summary.EventAge_p(w_idx) = age_result.p_event_age;
    age_summary.BetweenAge_r(w_idx) = age_result.r_between_age;
    age_summary.BetweenAge_p(w_idx) = age_result.p_between_age;
    age_summary.DiffAge_r(w_idx) = age_result.r_diff_age;
    age_summary.DiffAge_p(w_idx) = age_result.p_diff_age;
end

fprintf('\n=== AGE EFFECT SUMMARY ===\n');
disp(age_summary);

writetable(age_summary, fullfile(output_dir, 'age_analysis_summary.csv'));

fprintf('\nAnalysis completed. Results saved to output directory.\n');






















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
histogram(young_dfc_speeds, 'Normalization', 'probability', 'Alpha', 0.7, 'DisplayName', '18-35');
hold on;
histogram(old_dfc_speeds, 'Normalization', 'probability', 'Alpha', 0.7, 'DisplayName', '51-65');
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
series_len = min(cellfun(@length, young_speed_series));
speeds_mat = cell2mat(cellfun(@(x) x(1:series_len)', young_speed_series, 'UniformOutput', false));
mean_speed = mean(speeds_mat, 1);
std_speed = std(speeds_mat, 0, 1);

figure;
% Plot mean as a line, std as a thick, more opaque line
plot(1:series_len, mean_speed, '-b', 'LineWidth', 2); hold on;
plot(1:series_len, mean_speed + std_speed, '-', 'Color', [0 0 1 0.7], 'LineWidth', 4);
plot(1:series_len, mean_speed - std_speed, '-', 'Color', [0 0 1 0.7], 'LineWidth', 4);
xlabel('Timepoint');
ylabel('dFC Speed');
title('Mean dFC Speed Series (Young Group)');
grid on;


%% Plot the median vDFC value for each time point across all subjects per group and show the interqartile as a shaded area
% Calculate median and standard deviation for each time point
series_len = length(young_speed_series{1});
% Define your events
events = [ 11  15  19  27  36  74  83  86  98 103 108 125 128 134 138 145 169 177 185];

% Young group plot
figure('Position', [100, 100, 900, 500]);
hold on;
fill([1:series_len, fliplr(1:series_len)], ...
    [young_median + young_std, fliplr(young_median - young_std)], ...
    [0.2 0.6 1], 'FaceAlpha', 0.2, 'EdgeColor', 'none');
plot(1:series_len, young_median, 'Color', [0.2 0.6 1], 'LineWidth', 2, 'DisplayName', 'Young');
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
fill([1:series_len, fliplr(1:series_len)], ...
    [middle_median + middle_std, fliplr(middle_median - middle_std)], ...
    [0.2 0.8 0.2], 'FaceAlpha', 0.2, 'EdgeColor', 'none');
plot(1:series_len, middle_median, 'Color', [0.2 0.8 0.2], 'LineWidth', 2, 'DisplayName', 'Middle');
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
fill([1:series_len, fliplr(1:series_len)], ...
    [old_median + old_std, fliplr(old_median - old_std)], ...
    [1 0.4 0.2], 'FaceAlpha', 0.2, 'EdgeColor', 'none');
plot(1:series_len, old_median, 'Color', [1 0.4 0.2], 'LineWidth', 2, 'DisplayName', 'Old');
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
% Since all subjects have same length, no need for series_len calculation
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
% Define your events
events = [11 15 19 27 36 74 83 86 98 103 108 125 128 134 138 145 169 177 185];

% Plot for Young Group
figure;
fill([1:series_len, fliplr(1:series_len)], [young_q75, fliplr(young_q25)], [0.2 0.6 1], 'FaceAlpha', 0.2, 'EdgeColor', 'none');
hold on;
plot(1:series_len, young_median, 'Color', [0.2 0.6 1], 'LineWidth', 2);
xlim([1 series_len]);     % Set x-axis limits
ylim([0 0.13]);           % Set y-axis limits (adjust values as needed)
% Add event lines
for i = 1:length(events)
    xline(events(i), '--k', 'Color', [1 0 0], 'LineWidth', 0.5, 'Alpha', 0.5);
end
title('Young Group dFC Speed (Median & IQR)');
xlabel('Timepoint'); ylabel('dFC Speed');
grid on; hold off;

% Plot for Middle Group
figure;
fill([1:series_len, fliplr(1:series_len)], [middle_q75, fliplr(middle_q25)], [0.2 0.8 0.2], 'FaceAlpha', 0.2, 'EdgeColor', 'none');
hold on;
plot(1:series_len, middle_median, 'Color', [0.2 0.8 0.2], 'LineWidth', 2);
xlim([1 series_len]);     % Set x-axis limits
ylim([0 0.13]);           % Set y-axis limits (adjust values as needed)
% Add event lines
for i = 1:length(events)
    xline(events(i), '--k', 'Color', [1 0 0], 'LineWidth', 0.5, 'Alpha', 0.5);
end
title('Middle Group dFC Speed (Median & IQR)');
xlabel('Timepoint'); ylabel('dFC Speed');
grid on; hold off;

% Plot for Old Group
figure;
fill([1:series_len, fliplr(1:series_len)], [old_q75, fliplr(old_q25)], [1 0.4 0.2], 'FaceAlpha', 0.2, 'EdgeColor', 'none');
hold on;
plot(1:series_len, old_median, 'Color', [1 0.4 0.2], 'LineWidth', 2);
xlim([1 series_len]);     % Set x-axis limits
ylim([0 0.13]);           % Set y-axis limits (adjust values as needed)
% Add event lines
for i = 1:length(events)
    xline(events(i), '--k', 'Color', [1 0 0], 'LineWidth', 0.5, 'Alpha', 0.5);
end
title('Old Group dFC Speed (Median & IQR)');
xlabel('Timepoint'); ylabel('dFC Speed');
grid on; hold off;