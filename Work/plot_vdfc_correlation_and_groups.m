%% Plot vdFC Speed vs Age: Correlation and Group Comparisons
% This script creates two publication-quality plots:
% 1. Scatter plot with correlation line (vdFC speed vs age)
% 2. Violin/Box plot showing group differences with significance markers
clc; clear;
%% Load your data first
% Ensure you have the following variables loaded:
% - age: vector of ages
movie_raw = load("C:\Datasets\Main\camcan_preproc_data_suman\movie_sorted.mat");
age = movie_raw.movie_sorted(:,3); % age column
% convert age to numeric
age = cell2mat(age);
% - median_speed_rest: vector of vdFC speeds (or use median_speed_movie)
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


% vidfc
% movie_vdfc = load("C:\Datasets\Main\vdfc_variables\vdfc_results\vidFC_movie_suman.mat");
% movie_vdfc_speeds = movie_vdfc.vidFC_speeds_movie{2};
% ts_vdfc = load("C:\Datasets\Main\vdfc_variables\vdfc_results\vidFC_rest_suman.mat");
% ts_vdfc_speeds = ts_vdfc.vidFC_speeds_rest{2};
% smt_vdfc = load("C:\Datasets\Main\vdfc_variables\vdfc_results\vidFC_smt_suman.mat");
% smt_vdfc_speeds = smt_vdfc.vidFC_speeds_smt{2};
% movie_raw = load("C:\Datasets\Main\camcan_preproc_data_suman\movie_sorted.mat");

% median vdfc cell 1
% median_speed_movie = cell2mat(movie_vdfc.vidFC_speeds_movie{1});
% median_speed_rest = cell2mat(ts_vdfc.vidFC_speeds_rest{1});
% median_speed_smt = cell2mat(smt_vdfc.vidFC_speeds_smt{1});

% median_speed_rest = ts_vdfc.all_dfc_speeds.W12; % example assignment


% - young_mask, middle_mask, old_mask: logical masks for age groups

%%%%%%%%%%%%%%%% final TS vdfc results
ts_file = "C:\Datasets\Main\vdfc_variables\vdfc_results\vdFC_clear_run\vDFC_results_suman_movie_dtd_bp_6_20_94629012026.mat"; % movie
% ts_file = "C:\Datasets\Main\vdfc_variables\vdfc_results\vdFC_clear_run\vDFC_results_suman_smt_dtd_bp_6_20_101329012026.mat"; % smt
% ts_file = "C:\Datasets\Main\vdfc_variables\vdfc_results\vdFC_clear_run\vDFC_results_suman_rest_dtd_bp_6_20_095929012026.mat"; % rest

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


%% Example: Define age groups if not already defined (4 groups)
young_mask = age >= 18 & age <= 36;
young_middle_mask = age >= 37 & age <= 50;
middle_old_mask = age >= 51 & age <= 65;
old_mask = age >= 66 & age <= 79;
disp('Data loaded and age groups defined.');
% slider for age group count of subjects
num_young = sum(young_mask);
num_young_middle = sum(young_middle_mask);
num_middle_old = sum(middle_old_mask);
num_old = sum(old_mask);
fprintf('Number of subjects in each age group:\n');
fprintf('Young: %d\n', num_young);
fprintf('Young-Middle: %d\n', num_young_middle);
fprintf('Middle-Old: %d\n', num_middle_old);
fprintf('Old: %d\n', num_old);


%% window:
median_speed_rest = ts_vdfc.all_dfc_speeds.W18; % example assignment
% median_speed_rest = smt_vdfc.all_dfc_speeds_movie.W1; % example assignment
% median_speed_rest = ts_vdfc.all_dfc_speeds; % example assignment
% Create figure with two subplots side by side
figure('Position', [100, 100, 1600, 600]);

% PLOT 1: Scatter plot with Pearson correlation
subplot(1, 2, 1);
scatter(age, median_speed_rest, 100, 'filled', 'MarkerFaceColor', [0.5 0.5 0.5], ...
    'MarkerFaceAlpha', 0.6);
hold on;

% Add regression line
p = polyfit(age, median_speed_rest, 1);
yfit = polyval(p, age);
plot(age, yfit, 'Color', [0.3 0.3 0.3], 'LineWidth', 3);

% Calculate Pearson correlation
[r, pval] = corr(age, median_speed_rest, 'Type', 'Pearson');

% Labels and formatting
xlabel('Age', 'FontSize', 24, 'FontWeight', 'bold');
ylabel('vdFC Speed', 'FontSize', 24, 'FontWeight', 'bold');  
title('vdFC Speed vs Age', 'FontSize', 26, 'FontWeight', 'bold');
xlim([min(age)-5, max(age)+5]);
ylim([min(median_speed_rest)*0.95, max(median_speed_rest)*1.05]);

% Add correlation text
text(0.05, 0.95, sprintf('Pearson r = %.3f\np = %.2e', r, pval), ...
    'Units', 'normalized', 'FontSize', 20, 'FontWeight', 'bold', ...
    'VerticalAlignment', 'top');

set(gca, 'FontSize', 18, 'LineWidth', 1.5);
grid on;
hold off;

% PLOT 2: Violin/Box plot with significance markers

hold on;
subplot(1, 2, 2);

% Prepare data by age groups
group_data = {
    median_speed_rest(young_mask),
    median_speed_rest(young_middle_mask),
    median_speed_rest(middle_old_mask),
    median_speed_rest(old_mask)
};
group_names = {'Young', 'Young-Middle', 'Middle-Older', 'Older'};
colors = [0.2 0.4 0.6; 0.8 0.6 0.2; 0.2 0.6 0.4; 0.6 0.2 0.4];

% Prepare data for boxchart
all_data = [];
all_groups = [];
for i = 1:4
    all_data = [all_data; group_data{i}(:)];
    all_groups = [all_groups; repmat(categorical(group_names(i)), length(group_data{i}), 1)];
end

% Create raincloud plot for each group
hold on;
for i = 1:4
    ydata = group_data{i};
    xpos = i;
    
    % Calculate quartiles and outliers first
    q25 = prctile(ydata, 25);
    q50 = median(ydata);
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
    % Median line
    plot([xpos+box_offset-box_width/2, xpos+box_offset+box_width/2], [q50, q50], 'k-', 'LineWidth', 2);
    
    % Overlay individual data points scattered on the right side with the boxplot
    xjitter = xpos + box_offset + (rand(length(ydata), 1) - 0.5) * 0.12;
    scatter(xjitter, ydata, 20, 'filled', 'MarkerFaceColor', colors(i,:), ...
        'MarkerFaceAlpha', 0.4, 'MarkerEdgeColor', 'none');
end

% Calculate significance and add markers
max_val = max(cellfun(@max, group_data));
y_levels = linspace(max_val*1.04, max_val*1.24, 4);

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
if p23 < 0.05
    plot([2, 3], [y_levels(level_idx), y_levels(level_idx)], 'k-', 'LineWidth', 2);
    text(2.5, y_levels(level_idx)*1.005, get_sig_marker(p23), ...
        'HorizontalAlignment', 'center', 'FontSize', 18, 'FontWeight', 'bold');
end

% Group 3 vs 4
[~, p34] = kstest2(group_data{3}, group_data{4});
if p34 < 0.05
    plot([3, 4], [y_levels(level_idx), y_levels(level_idx)], 'k-', 'LineWidth', 2);
    text(3.5, y_levels(level_idx)*1.005, get_sig_marker(p34), ...
        'HorizontalAlignment', 'center', 'FontSize', 18, 'FontWeight', 'bold');
end

% Skip-one comparisons (level 2)
level_idx = 2;
% Group 1 vs 3
[~, p13] = kstest2(group_data{1}, group_data{3});
if p13 < 0.05
    plot([1, 3], [y_levels(level_idx), y_levels(level_idx)], 'k-', 'LineWidth', 2);
    text(2, y_levels(level_idx)*1.005, get_sig_marker(p13), ...
        'HorizontalAlignment', 'center', 'FontSize', 18, 'FontWeight', 'bold');
end

% Group 2 vs 4
[~, p24] = kstest2(group_data{2}, group_data{4});
if p24 < 0.05
    plot([2, 4], [y_levels(level_idx), y_levels(level_idx)], 'k-', 'LineWidth', 2);
    text(3, y_levels(level_idx)*1.005, get_sig_marker(p24), ...
        'HorizontalAlignment', 'center', 'FontSize', 18, 'FontWeight', 'bold');
end

% Extreme comparisons (level 3)
level_idx = 3;
% Group 1 vs 4
[~, p14] = kstest2(group_data{1}, group_data{4});
if p14 < 0.05
    plot([1, 4], [y_levels(level_idx), y_levels(level_idx)], 'k-', 'LineWidth', 2);
    text(2.5, y_levels(level_idx)*1.005, get_sig_marker(p14), ...
        'HorizontalAlignment', 'center', 'FontSize', 18, 'FontWeight', 'bold');
end

% Labels and formatting
ylabel('vdFC Speed', 'FontSize', 24, 'FontWeight', 'bold');
xlabel('Age Group', 'FontSize', 24, 'FontWeight', 'bold');
title('vdFC Speed by Age Group', 'FontSize', 26, 'FontWeight', 'bold');
set(gca, 'FontSize', 20, 'LineWidth', 1.5);
xticks(1:4);
xticklabels(group_names);
xlim([0.5, 4.5]);
ylim([min(all_data)*0.95, y_levels(3)*1.03]);

hold off;

% Save combined figure
% saveas(gcf, 'vdfc_combined_analysis.png');
% saveas(gcf, 'vdfc_combined_analysis.fig');

%% Print statistics
fprintf('\n=== Correlation Analysis ===\n');
fprintf('Pearson correlation: r = %.3f, p = %.2e\n', r, pval);

fprintf('\n=== Group Comparisons (Kolmogorov-Smirnov test) ===\n');
fprintf('Group 1 vs 2: p = %.4f %s\n', p12, get_sig_marker(p12));
fprintf('Group 2 vs 3: p = %.4f %s\n', p23, get_sig_marker(p23));
fprintf('Group 3 vs 4: p = %.4f %s\n', p34, get_sig_marker(p34));
fprintf('Group 1 vs 3: p = %.4f %s\n', p13, get_sig_marker(p13));
fprintf('Group 2 vs 4: p = %.4f %s\n', p24, get_sig_marker(p24));
fprintf('Group 1 vs 4: p = %.4f %s\n', p14, get_sig_marker(p14));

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


% do a t test between all groups
