%% Plot vdFC Speed vs Age: Correlation and Group Comparisons
% This script creates two publication-quality plots:
% 1. Scatter plot with correlation line (vdFC speed vs age)
% 2. Violin/Box plot showing group differences with significance markers
clc; clear;
%% Load your data first
% Ensure you have the following variables loaded:
% - age: vector of ages
movie_raw = load("C:\Datasets\Main\camcan_preproc_data_suman\movie_sorted.mat");
addpath('C:\Codes\Event_Horizon\dFCwalk-main');
age = movie_raw.movie_sorted(:,3); % age column
% convert age to numeric
age = cell2mat(age);
% - mean_speed: vector of vdFC speeds (or use mean_speed_movie)
% movie_vdfc = load("C:\Datasets\Main\vdfc_variables\vdfc_results\vdFC_clear_run\vDFC_results_suman_movie_dtd_std_bp_run2.mat");
% ts_vdfc = load("C:\Datasets\Main\vdfc_variables\vdfc_results\vdFC_clear_run\vDFC_results_suman_rst_dtd_std_bp_7_17_14457012026.mat");
% smt_vdfc = load("C:\Datasets\Main\vdfc_variables\vdfc_results\vdFC_clear_run\vDFC_results_suman_smt_dtd_std_bp_4_60.mat");
% movie_vdfc = load("C:\Datasets\Main\vdfc_variables\vdfc_results\vDFC_results_suman_movie_dtd.mat");
% ts_vdfc = load("C:\Datasets\Main\vdfc_variables\vdfc_results\vDFC_results_suman_rst_dtd.mat");
% smt_vdfc = load("C:\Datasets\Main\vdfc_variables\vdfc_results\vDFC_results_suman_smt_dtd.mat");
% ts_vdfc = load("C:\Datasets\Main\vdfc_variables\vdfc_results\vdFC_clear_run\vDFC_results_suman_rst_std_bp_dtd_8_14_003618012026.mat");
% ts_vdfc = load("C:\Datasets\Main\vdfc_variables\vdfc_results\vdFC_clear_run\vDFC_results_suman_rst_dtd_8_14_233517012026.mat");
% ts_vdfc = load("C:\Datasets\Main\vdfc_variables\vdfc_results\vdFC_clear_run\vDFC_results_suman_rst_bp_dtd_140818012026.mat");
% ts_vdfc = load("C:\Datasets\Main\vdfc_variables\vdfc_results\vdFC_clear_run\vDFC_results_suman_rst_bp_dtd_nonmean_141318012026.mat");
% ts_vdfc = load("C:\Datasets\Main\vdfc_variables\vdfc_results\vdFC_clear_run\vDFC_results_suman_rst_bp_dtd_140818012026.mat");
% ts_vdfc = load("C:\Datasets\Main\vdfc_variables\vdfc_results\vdFC_clear_run\vDFC_results_suman_movie_dtd_bp_4_20_all_subnetworks_2356_20012026.mat");
% ts_vdfc = load("C:\Datasets\Main\vdfc_variables\vdfc_results\vdFC_clear_run\vDFC_results_suman_movie_dtd_bp_4_20_175218012026.mat");
% ts_vdfc = load("C:\Datasets\Main\vdfc_variables\vdfc_results\vdFC_clear_run\vDFC_results_suman_rst_dtd_bp_7_17_233517012026.mat");
% ts_vdfc = load("C:\Datasets\Main\vdfc_variables\vdfc_results\vdFC_clear_run\vDFC_results_suman_rest_dtd_bp_6_20_101329012026.mat");
% ts_vdfc = load("C:\Datasets\Main\vdfc_variables\vdfc_results\vDFC_results_suman_rst_dtd.mat");


%%%%%%%%%%%%%%%% final TS vdfc results

ts_file = "C:\Datasets\Main\vdfc_variables\vdfc_results\vdFC_clear_run\vDFC_results_suman_rest_dtd_bp_6_20_095929012026.mat"; % rest
% ts_file = "C:\Datasets\Main\vdfc_variables\vdfc_results\vdFC_clear_run\vDFC_results_suman_movie_dtd_bp_6_20_94629012026.mat"; % movie
% ts_file = "C:\Datasets\Main\vdfc_variables\vdfc_results\vdFC_clear_run\vDFC_results_suman_smt_dtd_bp_6_20_101329012026.mat"; % smt


ts_vdfc = load(ts_file); % movie
% ts_vdfc = load(ts_file); % smt
% ts_vdfc = load(ts_file); % rest

% find which task is it
if contains(ts_file, 'movie')
    task_name = 'movie';
elseif contains(ts_file, 'smt')
    task_name = 'smt';
elseif contains(ts_file, 'rest')
    task_name = 'rest';
else 
    task_name = 'unknown';
end
% vidfc
% movie_vdfc = load("C:\Datasets\Main\vdfc_variables\vdfc_results\vidFC_movie_suman.mat");
% movie_vdfc_speeds = movie_vdfc.vidFC_speeds_movie{2};
% ts_vdfc = load("C:\Datasets\Main\vdfc_variables\vdfc_results\vidFC_rest_suman.mat");
% ts_vdfc_speeds = ts_vdfc.vidFC_speeds_rest{2};l
% smt_vdfc = load("C:\Datasets\Main\vdfc_variables\vdfc_results\vidFC_smt_suman.mat");
% smt_vdfc_speeds = smt_vdfc.vidFC_speeds_smt{2};
% movie_raw = load("C:\Datasets\Main\camcan_preproc_data_suman\movie_sorted.mat");

% mean vdfc cell 1
% mean_speed_movie = cell2mat(movie_vdfc.vidFC_speeds_movie{1});
% mean_speed = cell2mat(ts_vdfc.vidFC_speeds_rest{1});
% mean_speed_smt = cell2mat(smt_vdfc.vidFC_speeds_smt{1});

% mean_speed = ts_vdfc.all_dfc_speeds.W12; % example assignment


% - young_mask, middle_mask, old_mask: logical masks for age groups


% image out dir
% timestamp = datestr(now, 'yyyymmdd_HHMMSS');
% output_dir = fullfile('C:\Datasets\Main\results', [timestamp task_name 'vdfc_result']);
% mkdir(output_dir);
% cd(output_dir);


% Example: Define age groups if not already defined (3 groups)
young_mask = age >= 18 & age <= 44;
middle_mask = age >= 45 & age <= 65;
old_mask = age >= 66 & age <= 88;
disp('Data loaded and age groups defined.');

cd('C:\Datasets\Main\results\Final_results_for_paper');

%% mean speed for subnetworks
% mean_speed = ts_vdfc.all_subnetworks_results.DMN.all_dfc_speeds.W12; % example assignment
%% median speed for vidfc
mean_speed = ts_vdfc.all_dfc_speeds;

%% window:
% speed_rest = ts_vdfc.all_speed_series.W12; % example assignment
%% mean values per window
n_subj = 645;
window = 6; % middle window
window_field = ['W' num2str(window)];
% speeds_rest = ts_vdfc.all_speed_series.(window_field);
speeds_rest = ts_vdfc.all_speed_series.(window_field);
mean_speed = zeros(n_subj, 1);

for subj = 1:n_subj
    mean_speed(subj) = mean(speeds_rest{subj});
end

disp("single window median speeds extracted");
%
% mean_speed = smt_vdfc.all_dfc_speeds_movie.W1; % example assignment
% mean_speed = ts_vdfc.all_dfc_speeds; % example assignment
% Create figure with two subplots side by side
% age = age(:);
%%
% PLOT 1: Scatter plot with Pearson correlation
figure('Position', [100, 100, 1800, 600]);
subplot(1, 2, 1);
scatter(age, mean_speed, 100, 'filled', 'MarkerFaceColor', [0.5 0.5 0.5], ...
    'MarkerFaceAlpha', 0.6);
hold on;

% Add regression line
p = polyfit(age, mean_speed, 1);
yfit = polyval(p, age);
plot(age, yfit, 'Color', [0.3 0.3 0.3], 'LineWidth', 5);


% Calculate Pearson correlation
[r, pval] = corr(age, mean_speed, 'Type', 'Pearson');

% Labels and formatting
% xlabel('Age', 'FontSize', 24, 'FontWeight', 'bold');
ylabel('mean vdFC', 'FontSize', 24, 'FontWeight', 'bold');  
% title('vdFC Speed vs Age', 'FontSize', 26, 'FontWeight', 'bold');
xlim([min(age)-5, 94]);
ylim([min(mean_speed)*0.95, max(mean_speed)*1.05]);

% Add correlation text
text(0.05, 0.95, sprintf('Pearson r = %.3f\np = %.2e', r, pval), ...
    'Units', 'normalized', 'FontSize', 34, 'FontWeight', 'bold', ...
    'VerticalAlignment', 'top');

set(gca, 'FontSize', 34, 'LineWidth', 3.5, 'FontWeight', 'bold');
grid on;
hold off;

% PLOT 2: Violin/Box plot with significance markers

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
    plot([xpos+box_offset, xpos+box_offset], [lower_whisker, q25], 'k-', 'LineWidth', 3.5);
    plot([xpos+box_offset, xpos+box_offset], [q75, upper_whisker], 'k-', 'LineWidth', 3.5);
    plot([xpos+box_offset-0.03, xpos+box_offset+0.03], [lower_whisker, lower_whisker], 'k-', 'LineWidth', 3.5);
    plot([xpos+box_offset-0.03, xpos+box_offset+0.03], [upper_whisker, upper_whisker], 'k-', 'LineWidth', 3.5);
    
    % Box
    rectangle('Position', [xpos+box_offset-box_width/2, q25, box_width, q75-q25], ...
        'FaceColor', [1 1 1], 'EdgeColor', 'k', 'LineWidth', 3.5);
    % mean line
    plot([xpos+box_offset-box_width/2, xpos+box_offset+box_width/2], [q50, q50], 'k-', 'LineWidth', 3.5);
    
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
    plot([1, 2], [y_levels(level_idx), y_levels(level_idx)], 'k-', 'LineWidth', 3);
    text(1.5, y_levels(level_idx)*1.005, get_sig_marker(p12), ...
        'HorizontalAlignment', 'center', 'FontSize', 18, 'FontWeight', 'bold');
end

% Group 2 vs 3
[~, p23] = kstest2(group_data{2}, group_data{3});
level_idx = 2;
if p23 < 0.05
    plot([2, 3], [y_levels(level_idx), y_levels(level_idx)], 'k-', 'LineWidth', 3);
    text(2.5, y_levels(level_idx)*1.005, get_sig_marker(p23), ...
        'HorizontalAlignment', 'center', 'FontSize', 18, 'FontWeight', 'bold');
end

% Skip-one comparison (level 2)
level_idx = 3;
% Group 1 vs 3
[~, p13] = kstest2(group_data{1}, group_data{3});
if p13 < 0.05
    plot([1, 3], [y_levels(level_idx), y_levels(level_idx)], 'k-', 'LineWidth', 3);
    text(2, y_levels(level_idx)*1.005, get_sig_marker(p13), ...
        'HorizontalAlignment', 'center', 'FontSize', 18, 'FontWeight', 'bold');
end

% Labels and formatting
% ylabel('mean vdFC Speed', 'FontSize', 24, 'FontWeight', 'bold');
% xlabel('Age Group');
% title('vdFC Speed by Age Group', 'FontSize', 26, 'FontWeight', 'bold');
set(gca, 'FontSize', 34, 'LineWidth', 3.5, 'FontWeight', 'bold', 'LineWidth', 3.5);
xticks(1:3);
xticklabels(group_names);
xlim([0.5, 3.5]);
ylim([min(all_data)*0.95, y_levels(2)*1.03]);

% grid on;
hold off;

% Save combined figure as SVG with 600 DPI
% print(gcf, fullfile(['vdfc_mean_vs_age' num2str(window)]), '-dsvg', '-r600');
% print(gcf, fullfile(['vdfc_mean_vs_age' num2str(window)]), '-dpng', '-r600');
% saveas(gcf, fullfile(['vdfc_mean_vs_age' num2str(window) '.fig']));
% saveas(gcf, fullfile(['vdfc_mean_vs_age'  num2str(window)   '.fig']));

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


%% plot violin plots for mean vdfc values for subject groups and tasks next and compare between tasks with t-tests



%% plot distribution 
% For single window

window = 12; % example window number
field_name = ['W' num2str(window)];

young_speeds = ts_vdfc.all_speed_series.(field_name)(young_mask);
middle_speeds = ts_vdfc.all_speed_series.(field_name)(middle_mask);
old_speeds = ts_vdfc.all_speed_series.(field_name)(old_mask);

%
% young_speeds = ts_vdfc.all_speed_series(young_mask);
% middle_speeds = ts_vdfc.all_speed_series(middle_mask);
% old_speeds = ts_vdfc.all_speed_series(old_mask);


% merge speeds into single arrays per group
young_speeds = vertcat(young_speeds{:});
middle_speeds = vertcat(middle_speeds{:});
old_speeds = vertcat(old_speeds{:});

SpeedsCell = {young_speeds, middle_speeds, old_speeds};

[HistoYoung, HistoMiddle, HistoOld, ks_stat] = BuildAgeGroupHistograms_3Groups(SpeedsCell, 50);
PlotAgeGroupsHistograms_3Groups(HistoYoung, HistoMiddle, HistoOld);
hold on;

hold off;
% disp(ks_stat);
% % save distribution plots
% saveas(gcf, fullfile(['vdfc_speed_distribution_'  num2str(window)   '.png']));
% saveas(gcf, fullfile(['vdfc_speed_distribution_'  num2str(window)   '.fig']));
% % save ks test results as csv
% csv_filename = fullfile(output_dir, ['ks_test_results_' task_name '_window_' num2str(window) '.csv']);
% csv_data = {'Group Comparison', 'p-value'; ...
%     'Young vs Middle', ks_stat.Young_vs_Middle; ...
%     'Middle vs Old', ks_stat.Middle_vs_Old; ...
%     'Young vs Old', ks_stat.Young_vs_Old};
% writecell(csv_data, csv_filename);



%% testing the scatter for different age groups
% figure('Position', [100, 100, 1800, 600]);

% age_g = age(645-179:645);
% mean_speed_g = mean_speed(645-179:645);


% scatter(age_g, mean_speed_g, 100, 'filled', 'MarkerFaceColor', [0.5 0.5 0.5], ...
%     'MarkerFaceAlpha', 0.6);
% hold on;

% % Add regression line
% p = polyfit(age_g, mean_speed_g, 2);
% yfit = polyval(p, age_g);
% plot(age_g, yfit, 'Color', [0.3 0.3 0.3], 'LineWidth', 3);

% % Calculate Pearson correlation
% [r, pval] = corr(age_g, mean_speed_g, 'Type', 'Pearson');

% % Labels and formatting
% xlabel('Age', 'FontSize', 24, 'FontWeight', 'bold');
% ylabel('vdFC Speed', 'FontSize', 24, 'FontWeight', 'bold');  
% % title('vdFC Speed vs Age', 'FontSize', 26, 'FontWeight', 'bold');
% xlim([min(age_g)-5, max(age_g)+5]);
% ylim([min(mean_speed_g)*0.95, max(mean_speed_g)*1.05]);

% % Add correlation text
% text(0.05, 0.95, sprintf('Pearson r = %.3f\np = %.2e', r, pval), ...
%     'Units', 'normalized', 'FontSize', 20, 'FontWeight', 'bold', ...
%     'VerticalAlignment', 'top');

% set(gca, 'FontSize', 18, 'LineWidth', 1.5);
% grid on;
% title("Movie: window " + num2str(8));
