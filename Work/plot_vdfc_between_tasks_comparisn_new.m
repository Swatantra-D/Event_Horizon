%% script for comparing between tasks vdfc distributions
clc; clear; close all;

%% 
movie_raw = load("C:\Datasets\Main\camcan_preproc_data_suman\movie_sorted.mat");
addpath('C:\Codes\Event_Horizon\dFCwalk-main');
age = movie_raw.movie_sorted(:,3); % age column
% convert age to numeric
age = cell2mat(age);


% Load vdFC data for all three tasks
rest_file = "C:\Datasets\Main\vdfc_variables\vdfc_results\vdFC_clear_run\vDFC_results_suman_rest_dtd_bp_6_20_095929012026.mat";
movie_file = "C:\Datasets\Main\vdfc_variables\vdfc_results\vdFC_clear_run\vDFC_results_suman_movie_dtd_bp_6_20_94629012026.mat";
smt_file = "C:\Datasets\Main\vdfc_variables\vdfc_results\vdFC_clear_run\vDFC_results_suman_smt_dtd_bp_6_20_101329012026.mat";

rest_vdfc = load(rest_file);
movie_vdfc = load(movie_file);
smt_vdfc = load(smt_file);

% Example: Define age groups if not already defined (3 groups)
young_mask = age >= 18 & age <= 44;
middle_mask = age >= 45 & age <= 65;
old_mask = age >= 66 & age <= 88;
disp('Data loaded and age groups defined.');

cd('C:\Datasets\Main\results\Final_results_for_paper');

% calculate mean vdFC speeds for each subject and task



% Extract median vdFC speeds for each task
% mean_speed_rest = rest_data.all_dfc_speeds; % or rest_data.all_dfc_speeds if you want mean instead of median
% mean_speed_movie = movie_data.all_dfc_speeds;
% mean_speed_smt = smt_data.all_dfc_speeds;

%% calculate mean vdFC speeds for each subject and task
n_subj = 645;
window = 6; % middle window
window_field = ['W' num2str(window)];

speeds_rest = rest_vdfc.all_speed_series.(window_field);
speeds_movie = movie_vdfc.all_speed_series.(window_field);
speeds_smt = smt_vdfc.all_speed_series.(window_field);
mean_speed_rest = zeros(n_subj, 1);
mean_speed_movie = zeros(n_subj, 1);
mean_speed_smt = zeros(n_subj, 1);

randsample_length = length(speeds_movie{1}); % Use the length of movie speeds for single subject as the sample size for random sampling

for subj = 1:n_subj
    mean_speed_rest(subj) = mean(randsample(speeds_rest{subj}, randsample_length, false));
    mean_speed_movie(subj) = mean(randsample(speeds_movie{subj}, randsample_length, false));
    mean_speed_smt(subj) = mean(randsample(speeds_smt{subj}, randsample_length, false));
end

% Organize data by age group and task
group_task_data = struct();
group_task_data.young.rest = mean_speed_rest(young_mask);
group_task_data.young.movie = mean_speed_movie(young_mask);
group_task_data.young.smt = mean_speed_smt(young_mask);

group_task_data.middle.rest = mean_speed_rest(middle_mask);
group_task_data.middle.movie = mean_speed_movie(middle_mask);
group_task_data.middle.smt = mean_speed_smt(middle_mask);

group_task_data.old.rest = mean_speed_rest(old_mask);
group_task_data.old.movie = mean_speed_movie(old_mask);
group_task_data.old.smt = mean_speed_smt(old_mask);

% Create figure for violin plots
figure('Position', [100, 100, 1400, 700]);

group_names = {'Young(18-44)', 'Middle(45-65)', 'Old(66-88)'};
task_names = {'Rest', 'Movie', 'SMT'};
task_colors = [0.2 0.6 0.8;    % Blue - Rest
               0.9 0.4 0.2;    % Orange - Movie  
               0.3 0.7 0.3];   % Green - SMT

age_groups = {'young', 'middle', 'old'};
n_groups = length(age_groups);
n_tasks = length(task_names);

hold on;

% Plot violins for each age group and task
for g = 1:n_groups
    group_name = age_groups{g};
    
    for t = 1:n_tasks
        task = lower(task_names{t});
        
        % Get data for this group and task
        ydata = group_task_data.(group_name).(task);
        
        % Position calculation: groups are separated, tasks within group are close
        xpos = (g-1)*4 + t;  % 4 units per group (3 tasks + 1 gap)
        
        % Calculate quartiles for violin
        q25 = prctile(ydata, 25);
        q50 = mean(ydata);
        q75 = prctile(ydata, 75);
        iqr = q75 - q25;
        
        % Calculate whiskers
        lower_whisker = q25 - 1.5*iqr;
        upper_whisker = q75 + 1.5*iqr;
        
        % Filter data to exclude outliers for violin plot
        ydata_no_outliers = ydata(ydata >= lower_whisker & ydata <= upper_whisker);
        
        % Calculate kernel density
        [f, xi] = ksdensity(ydata_no_outliers);
        f = f(:);
        xi = xi(:);
        f = f / max(f) * 0.35;  % Width of half violin
        
        % Plot half-violin on left
        fill([xpos - f; flipud(xpos*ones(size(f)))], [xi; flipud(xi)], task_colors(t,:), ...
            'FaceAlpha', 0.5, 'EdgeColor', 'none');
        
        % Recalculate actual whiskers for display
        lower_whisker = max(min(ydata), q25 - 1.5*iqr);
        upper_whisker = min(max(ydata), q75 + 1.5*iqr);
        
        box_width = 0.1;
        box_offset = 0.05;
        
        % Draw whiskers
        plot([xpos+box_offset, xpos+box_offset], [lower_whisker, q25], 'k-', 'LineWidth', 2.5);
        plot([xpos+box_offset, xpos+box_offset], [q75, upper_whisker], 'k-', 'LineWidth', 2.5);
        plot([xpos+box_offset-0.025, xpos+box_offset+0.025], [lower_whisker, lower_whisker], 'k-', 'LineWidth', 2.5);
        plot([xpos+box_offset-0.025, xpos+box_offset+0.025], [upper_whisker, upper_whisker], 'k-', 'LineWidth', 2.5);
        
        % Draw box
        rectangle('Position', [xpos+box_offset-box_width/2, q25, box_width, q75-q25], ...
            'FaceColor', [1 1 1], 'EdgeColor', 'k', 'LineWidth', 2.5);
        
        % Draw mean line
        plot([xpos+box_offset-box_width/2, xpos+box_offset+box_width/2], [q50, q50], 'k-', 'LineWidth', 2.5);
        
        % Overlay individual data points
        xjitter = xpos + box_offset + (rand(length(ydata), 1) - 0.5) * 0.08;
        scatter(xjitter, ydata, 15, 'filled', 'MarkerFaceColor', task_colors(t,:), ...
            'MarkerFaceAlpha', 0.3, 'MarkerEdgeColor', 'none');
    end
end


% Perform t-tests (uncorrected)
fprintf('\n=== Task Comparisons (Two-sample t-tests, uncorrected) ===\n');

% Use standard alpha threshold
alpha = 0.05;
fprintf('\nAlpha threshold: %.4f\n', alpha);

for g = 1:n_groups
    group_name = age_groups{g};
    fprintf('\n%s Group:\n', group_names{g});
    
    % Get data for this group across all tasks
    rest_data_g = group_task_data.(group_name).rest;
    movie_data_g = group_task_data.(group_name).movie;
    smt_data_g = group_task_data.(group_name).smt;
    
    % Perform t-tests for this group
    [~, p_rest_movie] = ttest2(rest_data_g, movie_data_g);
    [~, p_rest_smt] = ttest2(rest_data_g, smt_data_g);
    [~, p_movie_smt] = ttest2(movie_data_g, smt_data_g);
    
    % Calculate max value for positioning significance markers
    max_val = max([max(rest_data_g), max(movie_data_g), max(smt_data_g)]);
    
    % Base x position for this group
    base_x = (g-1)*4;
    
    % Report results
    fprintf('  Rest vs Movie: p = %.4f %s\n', p_rest_movie, get_sig_marker_ttests(p_rest_movie));
    fprintf('  Rest vs SMT: p = %.4f %s\n', p_rest_smt, get_sig_marker_ttests(p_rest_smt));
    fprintf('  Movie vs SMT: p = %.4f %s\n', p_movie_smt, get_sig_marker_ttests(p_movie_smt));
    
    % Add significance markers above violins
    y_level_1 = max_val * 1.05;
    y_level_2 = max_val * 1.12;
    y_level_3 = max_val * 1.19;
    
    % Rest vs Movie (level 1)
    if p_rest_movie < alpha
        plot([base_x+1, base_x+2], [y_level_1, y_level_1], 'k-', 'LineWidth', 2);
        text((base_x+1+base_x+2)/2, y_level_1*1.002, get_sig_marker_ttests(p_rest_movie), ...
            'HorizontalAlignment', 'center', 'FontSize', 16, 'FontWeight', 'bold');
    end
    
    % Rest vs SMT (level 2)
    if p_rest_smt < alpha
        plot([base_x+1, base_x+3], [y_level_2, y_level_2], 'k-', 'LineWidth', 2);
        text((base_x+1+base_x+3)/2, y_level_2*1.002, get_sig_marker_ttests(p_rest_smt), ...
            'HorizontalAlignment', 'center', 'FontSize', 16, 'FontWeight', 'bold');
    end
    
    % Movie vs SMT (level 3)
    if p_movie_smt < alpha
        plot([base_x+2, base_x+3], [y_level_3, y_level_3], 'k-', 'LineWidth', 2);
        text((base_x+2+base_x+3)/2, y_level_3*1.002, get_sig_marker_ttests(p_movie_smt), ...
            'HorizontalAlignment', 'center', 'FontSize', 16, 'FontWeight', 'bold');
    end
end

% Format plot
ylabel('Mean vdFC', 'FontSize', 28, 'FontWeight', 'bold');
xlabel('Age Group', 'FontSize', 28, 'FontWeight', 'bold');

% Set x-axis with group labels at center of each group
group_centers = [2, 6, 10];  % Center of each 3-task cluster
xticks(group_centers);
xticklabels(group_names);
xlim([0, 12]);

% Add legend
legend_handles = [];
for t = 1:n_tasks
    h = patch(NaN, NaN, task_colors(t,:), 'FaceAlpha', 0.5, 'EdgeColor', 'none');
    legend_handles = [legend_handles, h];
end
legend(legend_handles, task_names, 'Location', 'northeast', 'FontSize', 20);

set(gca, 'FontSize', 24, 'LineWidth', 3, 'FontWeight', 'bold');
box off;
hold off;

% Helper function for t-test significance markers
function marker = get_sig_marker_ttests(p)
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

% Save figure
% print(gcf, 'vdfc_task_comparison_violin', '-dsvg', '-r600');
% print(gcf, 'vdfc_task_comparison_violin', '-dpng', '-r600');
% saveas(gcf, 'vdfc_task_comparison_violin.fig');

%% do a kolmogorov-smirnov test to compare distributions between tasks for each age group and plot as violin plot with significance markers

% Create new figure for KS test violin plots
figure('Position', [100, 100, 1400, 700]);

dist_speed_rest = rest_vdfc.all_speed_series.(window_field);
dist_speed_movie = movie_vdfc.all_speed_series.(window_field);
dist_speed_smt = smt_vdfc.all_speed_series.(window_field);

% Organize data by age group and task
group_task_dist = struct();

dist_young_rest = dist_speed_rest(young_mask);
group_task_dist.young.rest = vertcat(dist_young_rest{:});
dist_young_movie = dist_speed_movie(young_mask);
group_task_dist.young.movie = vertcat(dist_young_movie{:});
dist_young_smt = dist_speed_smt(young_mask);
group_task_dist.young.smt = vertcat(dist_young_smt{:});

dist_middle_rest = dist_speed_rest(middle_mask);
group_task_dist.middle.rest = vertcat(dist_middle_rest{:});
dist_middle_movie = dist_speed_movie(middle_mask);
group_task_dist.middle.movie = vertcat(dist_middle_movie{:});
dist_middle_smt = dist_speed_smt(middle_mask);
group_task_dist.middle.smt = vertcat(dist_middle_smt{:});

dist_old_rest = dist_speed_rest(old_mask);
group_task_dist.old.rest = vertcat(dist_old_rest{:});
dist_old_movie = dist_speed_movie(old_mask);
group_task_dist.old.movie = vertcat(dist_old_movie{:});
dist_old_smt = dist_speed_smt(old_mask);
group_task_dist.old.smt = vertcat(dist_old_smt{:});

% cap all distribution count to the number of samples for movie task to ensure fair comparison



hold on;

% Plot simple violins for each age group and task
for g = 1:n_groups
    group_name = age_groups{g};
    
    for t = 1:n_tasks
        task = lower(task_names{t});
        
        % Get data for this group and task
        ydata = group_task_dist.(group_name).(task);
        
        % Position calculation: groups are separated, tasks within group are close
        xpos = (g-1)*4 + t;  % 4 units per group (3 tasks + 1 gap)
        
        % Calculate kernel density
        [f, xi] = ksdensity(ydata);
        f = f(:);
        xi = xi(:);
        f = f / max(f) * 0.4;  % Width of half violin
        
        % Plot symmetric violin
        fill([xpos - f; flipud(xpos + f)], [xi; flipud(xi)], task_colors(t,:), ...
            'FaceAlpha', 0.6, 'EdgeColor', task_colors(t,:), 'LineWidth', 1.5);
        
        % Add median line
        median_val = median(ydata);
        plot([xpos - 0.4, xpos + 0.4], [median_val, median_val], '-', 'Color', [0.5 0.5 0.5], 'LineWidth', 1.5);
    end
end

% Perform Kolmogorov-Smirnov tests with Bonferroni correction for multiple comparisons
fprintf('\n=== Task Comparisons (Kolmogorov-Smirnov tests with Bonferroni correction) ===\n');

% Collect all p-values and KS statistics first
all_pvalues_ks = [];
all_ks_stats = [];
for g = 1:n_groups
    group_name = age_groups{g};
    rest_data_g = group_task_dist.(group_name).rest;
    movie_data_g = group_task_dist.(group_name).movie;
    smt_data_g = group_task_dist.(group_name).smt;
    
    [~, p_rm, ks_rm] = kstest2(rest_data_g, movie_data_g);
    [~, p_rs, ks_rs] = kstest2(rest_data_g, smt_data_g);
    [~, p_ms, ks_ms] = kstest2(movie_data_g, smt_data_g);
    
    all_pvalues_ks = [all_pvalues_ks, p_rm, p_rs, p_ms];
    all_ks_stats = [all_ks_stats, ks_rm, ks_rs, ks_ms];
end

% Apply Bonferroni correction
n_comparisons = length(all_pvalues_ks);
alpha = 0.05;
alpha_corrected = alpha / n_comparisons;
fprintf('\nNumber of comparisons: %d\n', n_comparisons);
fprintf('Bonferroni corrected alpha: %.4f\n', alpha_corrected);

% Now plot and report with corrected threshold
comp_idx = 1;
for g = 1:n_groups
    group_name = age_groups{g};
    fprintf('\n%s Group:\n', group_names{g});
    
    % Get data for this group across all tasks
    rest_data_g = group_task_dist.(group_name).rest;
    movie_data_g = group_task_dist.(group_name).movie;
    smt_data_g = group_task_dist.(group_name).smt;
    
    % Calculate max value for positioning significance markers
    max_val = max([max(rest_data_g), max(movie_data_g), max(smt_data_g)]);
    
    % Base x position for this group
    base_x = (g-1)*4;
    
    % Rest vs Movie - KS test
    p_rest_movie = all_pvalues_ks(comp_idx);
    ks_stat_rm = all_ks_stats(comp_idx);
    comp_idx = comp_idx + 1;
    fprintf('  Rest vs Movie: p = %.4f (corrected: %.4f), KS stat = %.4f %s\n', ...
        p_rest_movie, min(p_rest_movie * n_comparisons, 1), ks_stat_rm, ...
        get_sig_marker_bonf(p_rest_movie, alpha_corrected));
    
    % Rest vs SMT - KS test
    p_rest_smt = all_pvalues_ks(comp_idx);
    ks_stat_rs = all_ks_stats(comp_idx);
    comp_idx = comp_idx + 1;
    fprintf('  Rest vs SMT: p = %.4f (corrected: %.4f), KS stat = %.4f %s\n', ...
        p_rest_smt, min(p_rest_smt * n_comparisons, 1), ks_stat_rs, ...
        get_sig_marker_bonf(p_rest_smt, alpha_corrected));
    
    % Movie vs SMT - KS test
    p_movie_smt = all_pvalues_ks(comp_idx);
    ks_stat_ms = all_ks_stats(comp_idx);
    comp_idx = comp_idx + 1;
    fprintf('  Movie vs SMT: p = %.4f (corrected: %.4f), KS stat = %.4f %s\n', ...
        p_movie_smt, min(p_movie_smt * n_comparisons, 1), ks_stat_ms, ...
        get_sig_marker_bonf(p_movie_smt, alpha_corrected));
    
    % Add significance markers above violins (using Bonferroni corrected threshold)
    y_level_1 = max_val * 1.05;
    y_level_2 = max_val * 1.12;
    y_level_3 = max_val * 1.19;
    
    % Rest vs Movie (level 1)
    if p_rest_movie < alpha_corrected
        plot([base_x+1, base_x+2], [y_level_1, y_level_1], 'k-', 'LineWidth', 2);
        text((base_x+1+base_x+2)/2, y_level_1*1.002, get_sig_marker_bonf(p_rest_movie, alpha_corrected), ...
            'HorizontalAlignment', 'center', 'FontSize', 16, 'FontWeight', 'bold');
    end
    
    % Rest vs SMT (level 2)
    if p_rest_smt < alpha_corrected
        plot([base_x+1, base_x+3], [y_level_2, y_level_2], 'k-', 'LineWidth', 2);
        text((base_x+1+base_x+3)/2, y_level_2*1.002, get_sig_marker_bonf(p_rest_smt, alpha_corrected), ...
            'HorizontalAlignment', 'center', 'FontSize', 16, 'FontWeight', 'bold');
    end
    
    % Movie vs SMT (level 3)
    if p_movie_smt < alpha_corrected
        plot([base_x+2, base_x+3], [y_level_3, y_level_3], 'k-', 'LineWidth', 2);
        text((base_x+2+base_x+3)/2, y_level_3*1.002, get_sig_marker_bonf(p_movie_smt, alpha_corrected), ...
            'HorizontalAlignment', 'center', 'FontSize', 16, 'FontWeight', 'bold');
    end
end

% Format plot
ylabel('Mean vdFC', 'FontSize', 28, 'FontWeight', 'bold');
xlabel('Age Group', 'FontSize', 28, 'FontWeight', 'bold');
title('Kolmogorov-Smirnov Test Comparisons', 'FontSize', 28, 'FontWeight', 'bold');

% Set x-axis with group labels at center of each group
group_centers = [2, 6, 10];  % Center of each 3-task cluster
xticks(group_centers);
xticklabels(group_names);
xlim([0, 12]);

% Add legend
legend_handles = [];
for t = 1:n_tasks
    h = patch(NaN, NaN, task_colors(t,:), 'FaceAlpha', 0.5, 'EdgeColor', 'none');
    legend_handles = [legend_handles, h];
end
legend(legend_handles, task_names, 'Location', 'northeast', 'FontSize', 20);

set(gca, 'FontSize', 24, 'LineWidth', 3, 'FontWeight', 'bold');
box off;
hold off;

% Helper function for KS test significance markers
function marker = get_sig_marker_ks(p)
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

% Helper function for Bonferroni corrected significance markers
function marker = get_sig_marker_bonf(p, alpha_corrected)
    if p < alpha_corrected / 10  % Very strong
        marker = '***';
    elseif p < alpha_corrected / 2  % Strong
        marker = '**';
    elseif p < alpha_corrected  % Significant
        marker = '*';
    else
        marker = 'ns';
    end
end

% Save figure
% print(gcf, 'vdfc_task_comparison_violin_ks', '-dsvg', '-r600');
% print(gcf, 'vdfc_task_comparison_violin_ks', '-dpng', '-r600');
% saveas(gcf, 'vdfc_task_comparison_violin_ks.fig');
