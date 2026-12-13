clc;
clear;

movie_aal = load("C:\Datasets\Main\sumans_data\timeseries_115_suman_movie_dtd_bp_214928012026.mat");
rst_aal = load("C:\Datasets\Main\sumans_data\timeseries_115_suman_rst_dtd_bp_214928012026.mat");
smt_aal = load("C:\Datasets\Main\sumans_data\timeseries_115_suman_smt_dtd_bp_214928012026.mat");

movie_raw = load("C:\Datasets\Main\camcan_preproc_data_suman\movie_sorted.mat");
addpath('C:\Codes\Event_Horizon\dFCwalk-main');

% outpath
outpath = 'C:\Datasets\Main\vdfc_variables\vdfc_results';

% Extract subject IDs and age data from movie_raw
actual_subject_ids = movie_raw.movie_sorted(:, 1);  % Column 1: Subject IDs
age_data = movie_raw.movie_sorted(:, 3);             % Column 3: Age data

% Convert to numeric if needed
if iscell(actual_subject_ids)
    actual_subject_ids = cellfun(@num2str, actual_subject_ids, 'UniformOutput', false);
end
if iscell(age_data)
    age_data = cell2mat(age_data);
end

% Data dimensions: 645 subjects x 193 timepoints x 115 ROIs
% Extract the 3D arrays
movie_data = movie_aal.time_series_data_movie_dtd;  % 645 x 193 x 115
rst_data = rst_aal.time_series_data_rst_dtd;        % 645 x 193 x 115
smt_data = smt_aal.time_series_data_smt_dtd;        % 645 x 193 x 115

n_subjects = size(movie_data, 1);
n_timepoints = size(movie_data, 2);
n_rois = size(movie_data, 3);

%% Initialize output arrays
output_subject_ids = {};
output_ages = [];
task_types = {};
roi_indices = [];
rmsd_values = [];

% Calculate RMSD for each subject, task, and ROI
for s = 1:n_subjects
    % Extract subject data across all timepoints and ROIs
    movie_sub = squeeze(movie_data(s, :, :));      % 193 x 115
    rst_sub = squeeze(rst_data(s, :, :));          % 193 x 115
    smt_sub = squeeze(smt_data(s, :, :));          % 193 x 115
    
    % Calculate RMSD for each ROI
    for r = 1:n_rois
        % Get timeseries for this ROI
        movie_roi = movie_sub(:, r);  % 193 timepoints
        rst_roi = rst_sub(:, r);
        smt_roi = smt_sub(:, r);
        
        % Calculate RMSD for each task (sqrt of mean squared values)
        movie_rmsd = sqrt(mean(movie_roi.^2));
        rst_rmsd = sqrt(mean(rst_roi.^2));
        smt_rmsd = sqrt(mean(smt_roi.^2));
        
        % Append results for all three tasks
        output_subject_ids = [output_subject_ids; actual_subject_ids(s); actual_subject_ids(s); actual_subject_ids(s)];
        output_ages = [output_ages; age_data(s); age_data(s); age_data(s)];
        task_types = [task_types; 'movie'; 'rst'; 'smt'];
        roi_indices = [roi_indices; r; r; r];
        rmsd_values = [rmsd_values; movie_rmsd; rst_rmsd; smt_rmsd];
    end
    
    % Progress indicator
    if mod(s, 100) == 0
        fprintf('Processed %d/%d subjects\n', s, n_subjects);
    end
end

% Create output table with actual subject IDs and age
rmsd_results = table(output_subject_ids, output_ages, task_types, roi_indices, rmsd_values, ...
    'VariableNames', {'SubjectID', 'Age', 'TaskType', 'ROI', 'RMSD'});

% Write to CSV file in output directory
if ~isfolder(outpath)
    mkdir(outpath);
end
output_file = fullfile(outpath, 'rmsd_results.csv');
writetable(rmsd_results, output_file);
fprintf('RMSD results saved to %s\n', output_file);
fprintf('Calculated RMSD for %d subjects, 3 tasks, and %d ROIs\n', n_subjects, n_rois);
fprintf('Total rows in output: %d\n', height(rmsd_results));

%% import the data from the csv file and plot
rmsd_data = readtable(output_file);

% Create age group masks based on actual age data
young_mask = rmsd_data.Age >= 18 & rmsd_data.Age <= 44;
middle_mask = rmsd_data.Age >= 45 & rmsd_data.Age <= 65;
old_mask = rmsd_data.Age >= 66 & rmsd_data.Age <= 88;

% Filter for resting state (rst) data only
rst_mask = strcmp(rmsd_data.TaskType, 'rst');

% Select 5 random ROIs
n_rois_to_plot = 5;
random_rois = randperm(n_rois, n_rois_to_plot);

% Create figure with subplots for each ROI
figure('Position', [100 100 1200 800]);

for i = 1:n_rois_to_plot
    roi = random_rois(i);
    
    % Get data for this ROI in resting state
    roi_mask = rmsd_data.ROI == roi & rst_mask;
    
    % Extract RMSD values for each age group
    young_rmsd = rmsd_data.RMSD(roi_mask & young_mask);
    middle_rmsd = rmsd_data.RMSD(roi_mask & middle_mask);
    old_rmsd = rmsd_data.RMSD(roi_mask & old_mask);
    
    % Create subplot
    subplot(2, 3, i);
    
    % Create box plot
    data_to_plot = [young_rmsd; middle_rmsd; old_rmsd];
    group = [ones(length(young_rmsd), 1); 2*ones(length(middle_rmsd), 1); 3*ones(length(old_rmsd), 1)];
    boxplot(data_to_plot, group, 'Labels', {'Young (18-44)', 'Middle (45-65)', 'Old (66-88)'});
    
    % Perform pairwise t-tests
    [~, p_young_middle] = ttest2(young_rmsd, middle_rmsd);
    [~, p_young_old] = ttest2(young_rmsd, old_rmsd);
    [~, p_middle_old] = ttest2(middle_rmsd, old_rmsd);
    
    % Get axis limits for positioning significance markers
    ylim_vals = ylim;
    y_range = ylim_vals(2) - ylim_vals(1);
    y_base = ylim_vals(2) - 0.2 * y_range;
    
    % Function to get significance markers
    get_sig_marker = @(p) char(string(double(p < 0.001)*"*" + double(p < 0.01 & p >= 0.001)*"**" + double(p < 0.05 & p >= 0.01)*"***" + double(p >= 0.05)*"ns"));
    
    % Draw significance lines and markers
    hold on;
    
    % Young vs Middle (positions 1-2)
    if p_young_middle < 0.05
        if p_young_middle < 0.001
            sig_marker = '*';
        elseif p_young_middle < 0.01
            sig_marker = '**';
        else
            sig_marker = '***';
        end
        plot([1, 2], [y_base, y_base], 'k-', 'LineWidth', 1);
        text(1.5, y_base + 0.02 * y_range, sig_marker, 'HorizontalAlignment', 'center', 'FontSize', 10, 'FontWeight', 'bold');
    end
    
    % Young vs Old (positions 1-3)
    if p_young_old < 0.05
        if p_young_old < 0.001
            sig_marker = '*';
        elseif p_young_old < 0.01
            sig_marker = '**';
        else
            sig_marker = '***';
        end
        plot([1, 3], [y_base + 0.08 * y_range, y_base + 0.08 * y_range], 'k-', 'LineWidth', 1);
        text(2, y_base + 0.1 * y_range, sig_marker, 'HorizontalAlignment', 'center', 'FontSize', 10, 'FontWeight', 'bold');
    end
    
    % Middle vs Old (positions 2-3)
    if p_middle_old < 0.05
        if p_middle_old < 0.001
            sig_marker = '*';
        elseif p_middle_old < 0.01
            sig_marker = '**';
        else
            sig_marker = '***';
        end
        plot([2, 3], [y_base, y_base], 'k-', 'LineWidth', 1);
        text(2.5, y_base + 0.02 * y_range, sig_marker, 'HorizontalAlignment', 'center', 'FontSize', 10, 'FontWeight', 'bold');
    end
    
    hold off;
    
    ylabel('RMSD');
    xlabel('Age Group');
    title(sprintf('ROI %d - Resting State', roi));
    grid on;
end

% Add overall title
% sgtitle('RMSD Values by Age Group - Resting State Task');

fprintf('\nPlotting completed for %d random ROIs\n', n_rois_to_plot);
fprintf('Age groups: Young (18-44), Middle (45-65), Old (66-88)\n');
fprintf('Pairwise t-tests performed with significance markers:\n');
fprintf('  * : p < 0.001\n');
fprintf('  ** : p < 0.01\n');
fprintf('  *** : p < 0.05\n');
fprintf('  ns : not significant\n');

%% Calculate global signal absolute mean from averaging all ROIs per subject
fprintf('\n--- Calculating Global Signal Absolute Mean ---\n');

% Initialize output arrays
global_subject_ids = {};
global_ages = [];
global_task_types = {};
global_signal_absolute_mean = [];

% Calculate global signal absolute mean for each subject and task
for s = 1:n_subjects
    % Extract subject data across all timepoints and ROIs
    movie_sub = squeeze(movie_data(s, :, :));      % 193 x 115
    rst_sub = squeeze(rst_data(s, :, :));          % 193 x 115
    smt_sub = squeeze(smt_data(s, :, :));          % 193 x 115
    
    % Calculate global signal absolute mean for each task
    % (mean of absolute values across all timepoints and ROIs)
    movie_global_mean = mean(abs(movie_sub(:)));
    rst_global_mean = mean(abs(rst_sub(:)));
    smt_global_mean = mean(abs(smt_sub(:)));
    
    % Append results for all three tasks
    global_subject_ids = [global_subject_ids; actual_subject_ids(s); actual_subject_ids(s); actual_subject_ids(s)];
    global_ages = [global_ages; age_data(s); age_data(s); age_data(s)];
    global_task_types = [global_task_types; 'movie'; 'rst'; 'smt'];
    global_signal_absolute_mean = [global_signal_absolute_mean; movie_global_mean; rst_global_mean; smt_global_mean];
    
    % Progress indicator
    if mod(s, 100) == 0
        fprintf('Processed %d/%d subjects for global signal\n', s, n_subjects);
    end
end

% Create output table with global signal values
global_signal_results = table(global_subject_ids, global_ages, global_task_types, global_signal_absolute_mean, ...
    'VariableNames', {'SubjectID', 'Age', 'TaskType', 'GlobalSignalAbsoluteMean'});

% Write to CSV file
global_signal_file = fullfile(outpath, 'global_signal_absolute_mean.csv');
writetable(global_signal_results, global_signal_file);
fprintf('Global signal absolute mean results saved to %s\n', global_signal_file);
fprintf('Calculated global signal for %d subjects and 3 tasks\n', n_subjects);
fprintf('Total rows in output: %d\n', height(global_signal_results));
