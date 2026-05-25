%% Plot vdFC Speed vs Age: Correlation and Group Comparisons
% This script creates two publication-quality plots:
% 1. Scatter plot with correlation line (vdFC speed vs age)
% 2. Violin/Box plot showing group differences with significance markers
clc; clear; close all;
%% Load your data first
% Ensure you have the following variables loaded:
% - age: vector of ages
movie_raw = load("C:\Datasets\Main\camcan_preproc_data_suman\movie_sorted.mat");
addpath('C:\Codes\Event_Horizon\dFCwalk-main');
age = movie_raw.movie_sorted(:,3); % age column
% convert age to numeric
age = cell2mat(age);

%%%%%%%%%%%%%%%% final TS vdfc results
% ts_vdfc_e = "C:\Datasets\Main\vdfc_variables\vdfc_results\vdFC_clear_run\vDFC_results_suman_movie_dtd_bp_6_20_94629012026.mat"; % movie
% ts_vdfc_e = "C:\Datasets\Main\vdfc_variables\vdfc_results\vdFC_clear_run\vDFC_results_suman_smt_dtd_bp_6_20_101329012026.mat"; % smt
% ts_vdfc_e = "C:\Datasets\Main\vdfc_variables\vdfc_results\vdFC_clear_run\vDFC_results_suman_rest_dtd_bp_6_20_095929012026.mat"; % rest
%%% vdfc for all windows

% import the data
% Load data for Rest, Movie, and SMT conditions
ts_vdfc_rest = load("C:/Datasets/Main/vdfc_variables/vdfc_results/vdFC_clear_run/rest_vdfc_3_107_172228032026.mat");
ts_vdfc_movie = load("C:/Datasets/Main/vdfc_variables/vdfc_results/vdFC_clear_run/movie_vdfc_3_90_183727032026.mat");
ts_vdfc_smt = load("C:/Datasets/Main/vdfc_variables/vdfc_results/vdFC_clear_run/smt_vdfc_3_107_172228032026.mat");


% % find which task is it
% if contains(ts_file, 'movie')
%     task_name = 'movie';
%     short_window_range = 3:6;
%     window_range_label = 'w3-6';
% elseif contains(ts_file, 'smt')
%     task_name = 'smt';
%     short_window_range = 3:8;
%     window_range_label = 'w3-8';
% elseif contains(ts_file, 'rest')
%     task_name = 'rest';
%     short_window_range = 3:8;
%     window_range_label = 'w3-8';
% else 
%     task_name = 'unknown';
%     short_window_range = 3:8;
%     window_range_label = 'w3-8';
% end

% window bins
window_bins_smt_rst = {3:8, 8:30, 31:107}; % Define window bins 
window_bins_movie = {3:6, 7:24, 25:85}; % Define window bins for movie condition
window_bin_labels = {'Short', 'Medium', 'Long'}; % Corresponding labels for bins
conditions = {'rest', 'movie', 'smt'}; % Define conditions



% Example: Define age groups if not already defined (3 groups)
young_mask = age >= 18 & age <= 44;
middle_mask = age >= 45 & age <= 65;
old_mask = age >= 66 & age <= 88;
disp('Data loaded and age groups defined.');



%% merge speeds into single
n_subj = 645; % example subject count

% Extract speed data for each condition
speed_data_dist_rest = ts_vdfc_rest.all_speed_series;
speed_data_dist_movie = ts_vdfc_movie.all_speed_series;
speed_data_dist_smt = ts_vdfc_smt.all_speed_series;

% Define window ranges for each condition
window_range_rest = cell2mat(window_bins_smt_rst(3)); % Long window range for rest
window_range_movie = cell2mat(window_bins_movie(3)); % Long window range for movie
window_range_smt = cell2mat(window_bins_smt_rst(3)); % Long window range for smt

% Store in list with corresponding window ranges
speed_data_dist_list = {speed_data_dist_rest, speed_data_dist_movie, speed_data_dist_smt};
window_ranges = {window_range_rest, window_range_movie, window_range_smt};

merged_data_dist_list = cell(1,3); % Initialize a cell array to hold merged data for each condition
for i = 1:3
    speed_data_dist = speed_data_dist_list{i}; % Extract the speed data for this condition
    window_range = window_ranges{i}; % Get the appropriate window range for this condition
    for subj = 1:n_subj
        subj_vals = [];
        for w = window_range
            field_name = ['W' num2str(w)];
            subj_vals = [subj_vals; speed_data_dist.(field_name){subj}];
        end
        merged_data_dist_list{i}{subj} = subj_vals;
    end
end
% Separate merged speeds into age groups for each condition
% Rest condition
young_speeds_rest = merged_data_dist_list{1}(young_mask);
middle_speeds_rest = merged_data_dist_list{1}(middle_mask);
old_speeds_rest = merged_data_dist_list{1}(old_mask);

% Movie condition
young_speeds_movie = merged_data_dist_list{2}(young_mask);
middle_speeds_movie = merged_data_dist_list{2}(middle_mask);
old_speeds_movie = merged_data_dist_list{2}(old_mask);

% SMT condition
young_speeds_smt = merged_data_dist_list{3}(young_mask);
middle_speeds_smt = merged_data_dist_list{3}(middle_mask);
old_speeds_smt = merged_data_dist_list{3}(old_mask);

% Convert to matrices
young_speeds_rest = vertcat(young_speeds_rest{:});
middle_speeds_rest = vertcat(middle_speeds_rest{:});
old_speeds_rest = vertcat(old_speeds_rest{:});

young_speeds_movie = vertcat(young_speeds_movie{:});
middle_speeds_movie = vertcat(middle_speeds_movie{:});
old_speeds_movie = vertcat(old_speeds_movie{:});

young_speeds_smt = vertcat(young_speeds_smt{:});
middle_speeds_smt = vertcat(middle_speeds_smt{:});
old_speeds_smt = vertcat(old_speeds_smt{:});

% Create speed cells for each condition
SpeedsCell_rest = {young_speeds_rest, middle_speeds_rest, old_speeds_rest};
SpeedsCell_movie = {young_speeds_movie, middle_speeds_movie, old_speeds_movie};
SpeedsCell_smt = {young_speeds_smt, middle_speeds_smt, old_speeds_smt};

[HistoYoung_rest, HistoMiddle_rest, HistoOld_rest, ks_stat_rest] = BuildAgeGroupHistograms_3Groups(SpeedsCell_rest, 50);
[HistoYoung_movie, HistoMiddle_movie, HistoOld_movie, ks_stat_movie] = BuildAgeGroupHistograms_3Groups(SpeedsCell_movie, 50);
[HistoYoung_smt, HistoMiddle_smt, HistoOld_smt, ks_stat_smt] = BuildAgeGroupHistograms_3Groups(SpeedsCell_smt, 50);

age_names = {'Young (18-44)', 'Middle (45-65)', 'Old (66-88)'};

% Define colors for age groups
colors = [
    0.20 0.45 0.85;    % Young (18-44) - Blue
    0.95 0.60 0.15;    % Middle (45-65) - Orange
    0.80 0.25 0.25     % Old (66-88) - Red
];

%% Plot all three age group histograms on the same plot
figure();
ylabels = {'Rest', 'Movie', 'SMT'};
hold on;
% Plot each condition
for i = 1:3
    if i == 1
        histos = {HistoYoung_rest, HistoMiddle_rest, HistoOld_rest};
    elseif i == 2
        histos = {HistoYoung_movie, HistoMiddle_movie, HistoOld_movie};
    else
        histos = {HistoYoung_smt, HistoMiddle_smt, HistoOld_smt};
    end
    
    subplot(3,1,i);
    for j = 1:3
        Histo = histos{j};
        % Extract data
        c = Histo.BinCenters;
        lo = Histo.BinCounts_low;
        hi = Histo.Bincounts_high;
    
        col = colors(j, :);  % Get color for this age group
        % Plot filled confidence area (more transparent)
        h = fill([c fliplr(c)], [lo fliplr(hi)], col);
        set(h, 'FaceAlpha', 0.25, 'EdgeColor', 'none', 'HandleVisibility', 'off');  % More transparent
        % Plot main histogram line
        plot(c, Histo.BinCounts, '-', 'Color', col, 'LineWidth', 4, ...
             'DisplayName', age_names{j});
             hold on;
        xlim([0 max(c)*1.05]);  % Add 5% padding on x-axis
        if i == 2
            ylabel(['Frequency'], 'FontSize', 15, 'FontWeight', 'bold');
        end
        text(0.50, 0.95, ylabels{i}, 'FontSize', 20, 'FontWeight', 'bold', ...
            'Units', 'normalized', 'VerticalAlignment', 'top', 'HorizontalAlignment', 'right');
        set(gca, 'FontSize', 20, 'FontWeight', 'bold');
    end
    % Set ylim once after all groups are plotted
    ylim([-0.5 max(ylim)*1.05]);  % 5% padding above max
    box off;
end
% set(gca, 'FontSize', 30, 'FontWeight', 'bold', 'LineWidth', 3);
xlabel('vdFC', 'FontSize', 20, 'FontWeight', 'bold');
% Add figure-level ylabel in the middle
% annotation('textbox', [0.02 0.35 0.05 0.3], 'String', 'Frequency', ...
%     'FontSize', 20, 'FontWeight', 'bold', 'Rotation', 90, ...
%     'HorizontalAlignment', 'center', 'VerticalAlignment', 'middle', ...
%     'EdgeColor', 'none', 'BackgroundColor', 'none');
% ylim([-0.5 max(ylim)*1.05]);  % 5% padding above max
legend('show', 'Location', 'northeast');
% grid on;
hold on;
disp(ks_stat_rest);
disp(ks_stat_movie);
disp(ks_stat_smt);

%% KS Statistics Comparison
fprintf('\n========== KS STATISTICS COMPARISON ==========\n');
fprintf('%-20s | %15s | %15s | %15s\n', 'Comparison', 'Empirical', 'Coherent', 'Incoherent');
fprintf('%-20s | %15s | %15s | %15s\n', repmat('-', 1, 20), repmat('-', 1, 15), repmat('-', 1, 15), repmat('-', 1, 15));
fprintf('%-20s | %15.4e | %15.4e | %15.4e\n', 'Young vs Middle', ks_stat_e.Young_vs_Middle, ks_stat_c.Young_vs_Middle, ks_stat_i.Young_vs_Middle);
fprintf('%-20s | %15.4e | %15.4e | %15.4e\n', 'Middle vs Old', ks_stat_e.Middle_vs_Old, ks_stat_c.Middle_vs_Old, ks_stat_i.Middle_vs_Old);
fprintf('%-20s | %15.4e | %15.4e | %15.4e\n', 'Young vs Old', ks_stat_e.Young_vs_Old, ks_stat_c.Young_vs_Old, ks_stat_i.Young_vs_Old);
fprintf('\nInterpretation:\n');
fprintf('- All p-values < 0.05 (highly significant)\n');
fprintf('- Empirical p-values range: %.2e to %.2e\n', min([ks_stat_e.Young_vs_Middle, ks_stat_e.Middle_vs_Old, ks_stat_e.Young_vs_Old]), max([ks_stat_e.Young_vs_Middle, ks_stat_e.Middle_vs_Old, ks_stat_e.Young_vs_Old]));
fprintf('- Coherent shows MUCH stronger age separation (lower p-values)\n');
fprintf('- Incoherent shows even stronger age separation (p-values near zero/underflow)\n');
fprintf('=============================================\n\n');


%% export image
timestamp = datestr(now, 'yyyymmdd_HHMMSS');
outdir = 'C:\Datasets\Main\results\Final_results_for_paper';
saveas(gcf, fullfile(outdir, ['AgeGroupHistograms_all_tasks_long' timestamp '.png']));
saveas(gcf, fullfile(outdir, ['AgeGroupHistograms_all_tasks_long' timestamp '.fig']));
saveas(gcf, fullfile(outdir, ['AgeGroupHistograms_all_tasks_long' timestamp '.svg']));
fprintf('Plots saved to: %s\n', outdir);