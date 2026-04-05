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
% ts_vdfc_e = load("C:/Datasets/Main/vdfc_variables/vdfc_results/vdFC_clear_run/rest_vdfc_3_107_172228032026.mat");
% ts_vdfc_e = load("C:/Datasets/Main/vdfc_variables/vdfc_results/vdFC_clear_run/movie_vdfc_3_90_183727032026.mat");
ts_vdfc_e = load("C:/Datasets/Main/vdfc_variables/vdfc_results/vdFC_clear_run/smt_vdfc_3_107_172228032026.mat");

ts_vdfc_pr_c = load("C:\Datasets\Main\vdfc_variables\vdfc_results\vdFC_clear_run\vDFC_results_suman_smt_dtd_bp_phase_rand_coherent_W3_107_185629032026.mat");
ts_vdfc_pr_i = load("C:\Datasets\Main\vdfc_variables\vdfc_results\vdFC_clear_run\vDFC_results_suman_smt_dtd_bp_phase_rand_incoherent_W3_107_182530032026.mat");
% ts_vdfc_pr_c = load("C:\Datasets\Main\vdfc_variables\vdfc_results\vdFC_clear_run\vDFC_results_suman_smt_dtd_bp_phase_rand_incoherent_W3_107_182530032026.mat");
% ts_vdfc_pr_c = load("C:\Datasets\Main\vdfc_variables\vdfc_results\vdFC_clear_run\vDFC_results_suman_rst_dtd_bp_phase_rand_incoherent_W3_107_161930032026.mat");
% ts_vdfc_pr_i = load("C:\Datasets\Main\vdfc_variables\vdfc_results\vdFC_clear_run\vDFC_results_suman_rst_dtd_bp_phase_rand_incoherent_W3_107_161930032026.mat");
% ts_vdfc_pr_i = load("C:\Datasets\Main\vdfc_variables\vdfc_results\vdFC_clear_run\vDFC_results_suman_movie_dtd_bp_phase_rand_coherent_W3_107_115330032026.mat");
% ts_vdfc_pr_i = load("C:\Datasets\Main\vdfc_variables\vdfc_results\vdFC_clear_run\vDFC_results_suman_rst_dtd_bp_phase_rand_coherent_W3_107_221729032026.mat");



% ts_file = "smt";
% ts_vdfc = ts_file_e;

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

% mean vdfc cell 1
% mean_speed_movie = cell2mat(movie_vdfc.vidFC_speeds_movie{1});
% mean_speed = cell2mat(ts_vdfc.vidFC_speeds_rest{1});
% mean_speed_smt = cell2mat(smt_vdfc.vidFC_speeds_smt{1});

% timestamp = datestr(now, 'yyyymmdd_HHMMSS');
% output_dir = fullfile('C:\Datasets\Main\results', [timestamp task_name '_vdfc_bin_result']);
% mkdir(output_dir);
% cd(output_dir);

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

%% Plot empirical, incoherent, and coherent distributions for short windows

condition_data = {ts_file_e, ts_file_pr_i, ts_file_pr_c};
condition_names = {'Empirical', 'Incoherent', 'Coherent'};
age_group_masks = {young_mask, middle_mask, old_mask};
age_group_names = {'Young (18-44)', 'Middle (45-65)', 'Old (66-88)'};
age_group_colors = [0.2 0.4 0.8; 0.9 0.6 0.2; 0.8 0.3 0.3];

figure('Color', 'w', 'Position', [80, 80, 1700, 520]);
tiledlayout(1, 3, 'Padding', 'compact', 'TileSpacing', 'compact');

for c = 1:numel(condition_data)
    nexttile;
    hold on;

    speed_data = condition_data{c}.all_speed_series;
    n_subj_local = numel(age);
    subject_short_speeds = cell(n_subj_local, 1);

    for subj = 1:n_subj_local
        subj_vals = [];
        for w = short_window_range
            field_name = ['W' num2str(w)];
            if isfield(speed_data, field_name) && subj <= numel(speed_data.(field_name)) && ~isempty(speed_data.(field_name){subj})
                subj_vals = [subj_vals; speed_data.(field_name){subj}];
            end
        end
        subject_short_speeds{subj} = subj_vals;
    end

    for g = 1:3
        group_cells = subject_short_speeds(age_group_masks{g});
        group_cells = group_cells(~cellfun(@isempty, group_cells));
        if isempty(group_cells)
            continue;
        end

        group_values = vertcat(group_cells{:});
        if numel(group_values) < 2
            continue;
        end

        [f, xi] = ksdensity(group_values);
        plot(xi, f, 'LineWidth', 2.2, 'Color', age_group_colors(g, :));
    end

    title([condition_names{c} ' (Short: ' upper(window_range_label) ')'], 'FontSize', 14, 'FontWeight', 'bold');
    xlabel('vdFC Speed', 'FontSize', 12, 'FontWeight', 'bold');
    ylabel('Density', 'FontSize', 12, 'FontWeight', 'bold');
    set(gca, 'FontSize', 11, 'LineWidth', 1.2);
    grid on;

    if c == 1
        legend(age_group_names, 'Location', 'best', 'Box', 'off');
    end
end

sgtitle('vdFC Distributions by Age Group for Short Windows', 'FontSize', 16, 'FontWeight', 'bold');
saveas(gcf, fullfile(output_dir, ['vdfc_short_window_distributions_empirical_incoherent_coherent_' task_name '.png']));
saveas(gcf, fullfile(output_dir, ['vdfc_short_window_distributions_empirical_incoherent_coherent_' task_name '.fig']));
disp('Short-window empirical/incoherent/coherent distribution plot saved.');

%% mean speed for subnetworks
% mean_speed = ts_vdfc.all_subnetworks_results.DMN.all_dfc_speeds.W12; % example assignment
%% median speed for vidfc
mean_speed = ts_vdfc.all_dfc_speeds;

%% merge speed series columns per subject
speed_series_merged = struct();
% Get the speed series data from ts_vdfc
all_speed_data = ts_vdfc.all_speed_series; % Your 645 subjects data
% Get number of subjects
n_subj = 645;
% Merge all columns per subject (concatenate all windows for each subject)
merged_data = cell(n_subj, 1);
for subj = 1:n_subj
    subject_speeds = [];
    % Concatenate speed series from all windows for the short window range
    for w = short_window_range
        field_name = ['W' num2str(w)];
        if isfield(all_speed_data, field_name) && ~isempty(all_speed_data.(field_name){subj})
            subject_speeds = [subject_speeds; all_speed_data.(field_name){subj}];
            % subject_speeds = randsample([subject_speeds; all_speed_data.(field_name){subj}],1288);
        end
    end
    merged_data{subj} = subject_speeds;
    % merged_data{subj} = randsample(merged_data{subj}, 1288, false); % sample with replacement to 1288 points
end
% Store merged data
speed_series_merged.all_windows = merged_data;
disp("Speed series merging completed - all windows combined per subject");

% median per subject
mean_speed = zeros(n_subj, 1);
for subj = 1:n_subj
    mean_speed(subj) = mean(speed_series_merged.all_windows{subj});
    % median_speed_rest(subj) = mean(randsample(speed_series_merged_rest.all_windows{subj}, 1288));
end

%% window:
% speed_rest = ts_vdfc.all_speed_series.W12; % example assignment


disp("single window median speeds extracted");
%
% mean_speed = smt_vdfc.all_dfc_speeds_movie.W1; % example assignment
% mean_speed = ts_vdfc.all_dfc_speeds; % example assignment
% Create figure with two subplots side by side
% age = age(:);
%

% PLOT 1: Violin/Box plot with significance markers

hold on;
subplot(1, 2, 2);

% Prepare data by age groups
group_data = {
    mean_speed(young_mask),
    mean_speed(middle_mask),
    mean_speed(old_mask)
};
group_names = {'Young', 'Middle', 'Old'};
colors = [0.2 0.4 0.6; 0.8 0.6 0.2; 0.6 0.2 0.4];

% Prepare data for boxchart
all_data = [];
all_groups = [];
for i = 1:3
    all_data = [all_data; group_data{i}(:)];
    all_groups = [all_groups; repmat(categorical(group_names(i)), length(group_data{i}), 1)];
end

% Create raincloud plot for each group
hold on;
for i = 1:3
    ydata = group_data{i};
    xpos = i;
    
    % Calculate quartiles and outliers first
    q25 = prctile(ydata, 25);
    q50 = mean(ydata);
    q75 = prctile(ydata, 75);
    iqr = q75 - q25;
    
    % Calculate whiskers (1.5 * IQR)
    lower_whisker = q25 - 1.5*iqr;
    upper_whisker = q75 + 1.5*iqr;
    
    % Filter data to exclude outliers for violin plot
    ydata_no_outliers = ydata(ydata >= lower_whisker & ydata <= upper_whisker);
    
    % Calculate kernel density for half-violin (without outliers)
    [f, xi] = ksdensity(ydata_no_outliers);
    % Ensure column vectors
    f = f(:);
    xi = xi(:);
    % Normalize and scale the violin width
    f = f / max(f) * 0.4; % Width of half violin
    
    % Plot half-violin on the left side
    fill([xpos - f; flipud(xpos*ones(size(f)))], [xi; flipud(xi)], colors(i,:), ...
        'FaceAlpha', 0.5, 'EdgeColor', 'none');
    
    % Recalculate actual whiskers for display (min/max within bounds)
    lower_whisker = max(min(ydata), q25 - 1.5*iqr);
    upper_whisker = min(max(ydata), q75 + 1.5*iqr);
    
    box_width = 0.12;
    box_offset = 0.07;
    
    % Draw whiskers
    plot([xpos+box_offset, xpos+box_offset], [lower_whisker, q25], 'k-', 'LineWidth', 1.5);
    plot([xpos+box_offset, xpos+box_offset], [q75, upper_whisker], 'k-', 'LineWidth', 1.5);
    plot([xpos+box_offset-0.03, xpos+box_offset+0.03], [lower_whisker, lower_whisker], 'k-', 'LineWidth', 1.5);
    plot([xpos+box_offset-0.03, xpos+box_offset+0.03], [upper_whisker, upper_whisker], 'k-', 'LineWidth', 1.5);
    
    % Box
    rectangle('Position', [xpos+box_offset-box_width/2, q25, box_width, q75-q25], ...
        'FaceColor', [1 1 1], 'EdgeColor', 'k', 'LineWidth', 1.5);
    % mean line
    plot([xpos+box_offset-box_width/2, xpos+box_offset+box_width/2], [q50, q50], 'k-', 'LineWidth', 2);
    
    % Overlay individual data points scattered on the right side with the boxplot
    xjitter = xpos + box_offset + (rand(length(ydata), 1) - 0.5) * 0.12;
    scatter(xjitter, ydata, 20, 'filled', 'MarkerFaceColor', colors(i,:), ...
        'MarkerFaceAlpha', 0.4, 'MarkerEdgeColor', 'none');
end

% Calculate significance and add markers
max_val = max(cellfun(@max, group_data));
y_levels = linspace(max_val*1.07, max_val*1.02, 3);

% Adjacent group comparisons (level 1)
level_idx = 1;
% Group 1 vs 2
[~, p12] = kstest2(group_data{1}, group_data{2});
if p12 < 0.05
    plot([1, 2], [y_levels(level_idx), y_levels(level_idx)], 'k-', 'LineWidth', 2);
    text(1.5, y_levels(level_idx)*1.005, get_sig_marker(p12), ...
        'HorizontalAlignment', 'center', 'FontSize', 18, 'FontWeight', 'bold');
end

% Group 2 vs 3
[~, p23] = kstest2(group_data{2}, group_data{3});
level_idx = 2;
if p23 < 0.05
    plot([2, 3], [y_levels(level_idx), y_levels(level_idx)], 'k-', 'LineWidth', 2);
    text(2.5, y_levels(level_idx)*1.005, get_sig_marker(p23), ...
        'HorizontalAlignment', 'center', 'FontSize', 18, 'FontWeight', 'bold');
end

% Skip-one comparison (level 2)
level_idx = 3;
% Group 1 vs 3
[~, p13] = kstest2(group_data{1}, group_data{3});
if p13 < 0.05
    plot([1, 3], [y_levels(level_idx), y_levels(level_idx)], 'k-', 'LineWidth', 2);
    text(2, y_levels(level_idx)*1.005, get_sig_marker(p13), ...
        'HorizontalAlignment', 'center', 'FontSize', 18, 'FontWeight', 'bold');
end

% Labels and formatting
ylabel('mean vdFC Speed', 'FontSize', 24, 'FontWeight', 'bold');
xlabel('Age Group', 'FontSize', 24, 'FontWeight', 'bold');
% title('vdFC Speed by Age Group', 'FontSize', 26, 'FontWeight', 'bold');
set(gca, 'FontSize', 20, 'LineWidth', 1.5);
xticks(1:3);
xticklabels(group_names);
xlim([0.5, 3.5]);
ylim([min(all_data)*0.95, y_levels(2)*1.03]);


hold off;

% Save combined figure
saveas(gcf, fullfile(['vdfc_mean_vs_age'  'w6-11'   '.png']));
saveas(gcf, fullfile(['vdfc_mean_vs_age'  'w6-11'   '.fig']));


% Print statistics
fprintf('\n=== Correlation Analysis ===\n');
fprintf('Pearson correlation: r = %.3f, p = %.2e\n', r, pval);

fprintf('\n=== Group Comparisons (Kolmogorov-Smirnov test) ===\n');
fprintf('Young vs Middle: p = %.4f %s\n', p12, get_sig_marker(p12));
fprintf('Middle vs Old: p = %.4f %s\n', p23, get_sig_marker(p23));
fprintf('Young vs Old: p = %.4f %s\n', p13, get_sig_marker(p13));

% Helper function for significance markers
function marker = get_sig_marker(p)
    if p < 0.001
        marker = '***';
    elseif p < 0.01
        marker = '**';
    elseif p < 0.05
        marker = '*';
    else
        marker = 'ns';
    end
end

%% plot distribution 
% For short windows (W6-W11): empirical, incoherent, coherent

dist_conditions = {ts_file_e, ts_file_pr_i, ts_file_pr_c};
dist_names = {'empirical', 'incoherent', 'coherent'};
age_group_names = {'young', 'middle', 'old'};
age_group_masks = {young_mask, middle_mask, old_mask};
age_colors = [0.20 0.45 0.85; 0.95 0.60 0.15; 0.80 0.25 0.25];
condition_line_styles = {'-', '--', ':'};

figure('Color', 'w', 'Position', [120 120 1100 650]);
hold on;
legend_entries = {};

for d = 1:numel(dist_conditions)
    speed_data_dist = dist_conditions{d}.all_speed_series;
    merged_data_dist = cell(n_subj, 1);

    if conditions{d} == "movie"
        short_window_range = 3:6;
        window_range_label = 'Short';
    else
        short_window_range = 3:8;
        window_range_label = 'Short';
    end


    for subj = 1:n_subj
        subj_vals = [];
        for w = short_window_range
            field_name = ['W' num2str(w)];
            if isfield(speed_data_dist, field_name) && ~isempty(speed_data_dist.(field_name){subj})
                subj_vals = [subj_vals; speed_data_dist.(field_name){subj}];
            end
        end
        merged_data_dist{subj} = subj_vals;
    end

    young_speeds = merged_data_dist(young_mask);
    middle_speeds = merged_data_dist(middle_mask);
    old_speeds = merged_data_dist(old_mask);

    % merge speeds into single arrays per group
    young_speeds = vertcat(young_speeds{:});
    middle_speeds = vertcat(middle_speeds{:});
    old_speeds = vertcat(old_speeds{:});

    SpeedsCell = {young_speeds, middle_speeds, old_speeds};

    % for g = 1:3
    %     group_vals = SpeedsCell{g};
    %     if numel(group_vals) < 2
    %         continue;
    %     end
    %     [f, xi] = ksdensity(group_vals);
    %     plot(xi, f, 'Color', age_colors(g, :), 'LineStyle', condition_line_styles{d}, 'LineWidth', 2.2);
    %     legend_entries{end+1} = [upper(dist_names{d}) ' - ' upper(age_group_names{g})]; %#ok<SAGROW>
    % end

    [Hist_young, Hist_middle, Hist_old, ks_stat] = BuildAgeGroupHistograms_3Groups(SpeedsCell, 50);
    % plot 3 histograms in rows
    subplot(1, 3, d);
    PlotAgeGroupsHistograms_3Groups(Hist_young, Hist_middle, Hist_old);

    % save ks test results as csv
    csv_filename = fullfile(output_dir, ['ks_test_results_' dist_names{d} '_' task_name '_window_' window_range_label '.csv']);
    csv_data = {'Group Comparison', 'p-value'; ...
        'Young vs Middle', ks_stat.Young_vs_Middle; ...
        'Middle vs Old', ks_stat.Middle_vs_Old; ...
        'Young vs Old', ks_stat.Young_vs_Old};
    writecell(csv_data, csv_filename);
end

% title(['vdFC Speed Distributions (' upper(window_range_label) '): Empirical, Incoherent, Coherent'], 'FontSize', 15, 'FontWeight', 'bold');
xlabel('vdFC Speed', 'FontSize', 13, 'FontWeight', 'bold');
ylabel('Density', 'FontSize', 13, 'FontWeight', 'bold');
set(gca, 'FontSize', 12, 'LineWidth', 1.3);
grid on;
legend(legend_entries, 'Location', 'bestoutside', 'Box', 'off');
hold off;

saveas(gcf, fullfile(output_dir, ['vdfc_speed_distribution_all_conditions_' window_range_label '_' task_name '.png']));
saveas(gcf, fullfile(output_dir, ['vdfc_speed_distribution_all_conditions_' window_range_label '_' task_name '.fig']));




%% merge speeds into single
n_subj = 645; % example subject count

speed_data_dist = ts_vdfc_e.all_speed_series; % example assignment
% speed_data_dist = ts_vdfc_pr_i.all_speed_series; % example assignment
% speed_data_dist = ts_vdfc_pr_c.all_speed_series; % example assignment
short_window_range = 3:8; % example window range for merging
% short_window_range = 3:6; % example window range for movie condition

for subj = 1:n_subj
    subj_vals = [];
    for w = short_window_range
        field_name = ['W' num2str(w)];
            subj_vals = [subj_vals; speed_data_dist.(field_name){subj}];
    end
    merged_data_dist{subj} = subj_vals;
end

young_speeds = vertcat(young_speeds{:});
middle_speeds = vertcat(middle_speeds{:});
old_speeds = vertcat(old_speeds{:});

SpeedsCell = {young_speeds, middle_speeds, old_speeds};

[HistoYoung, HistoMiddle, HistoOld, ks_stat] = BuildAgeGroupHistograms_3Groups(SpeedsCell, 20);
PlotAgeGroupsHistograms_3Groups(HistoYoung, HistoMiddle, HistoOld);

disp(ks_stat);