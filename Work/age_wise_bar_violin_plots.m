%% Age-wise Bar + Violin Plots for V_dFC by Task
% Creates combined bar and violin plots showing vDFC across age groups for each task/condition
% Data organized by window sizes (Short, Medium, Long)

clear; clc; close all;

fprintf('=== Age-wise Bar + Violin Plots for V_dFC ===\n\n');

% ============================================================================
%% 1. LOAD DATA FROM CENTRAL TENDENCY CSV
% ============================================================================

fprintf('Loading central tendency CSV data...\n');

% Load the central tendency output CSV
% Expected columns: participant, age, sex, state, window, vdfc_mean, vdfc_median, vdfc_sd
csv_file = 'C:/Datasets/Main/vdfc_variables/vdfc_results/vdFC_clear_run/vdfc_central_tendency_all_data_120830032026.csv';

if ~isfile(csv_file)
    error('CSV file not found: %s', csv_file);
end

results_table = readtable(csv_file);
fprintf('  Loaded: %d rows × %d columns\n', height(results_table), width(results_table));
fprintf('  Columns: %s\n\n', strjoin(results_table.Properties.VariableNames, ', '));

% ============================================================================
%% 2. PREPARE DATA AND DEFINE AGE GROUPS
% ============================================================================

fprintf('Preparing data and defining age groups...\n');

% Create output directory with timestamp
timestamp = datestr(now, 'yyyymmdd_HHMMSS');
output_dir = fullfile('C:/Datasets/Main/results', [timestamp '_age_wise_bar_violin']);
if ~isdir(output_dir)
    mkdir(output_dir);
end

% Define age groups
young_mask = results_table.age >= 18 & results_table.age <= 44;
middle_mask = results_table.age >= 45 & results_table.age <= 65;
old_mask = results_table.age >= 66 & results_table.age <= 88;

% Get unique values
tasks = unique(results_table.condition, 'stable');
windows = unique(results_table.window, 'stable');

fprintf('  Tasks found: %s\n', strjoin(string(tasks), ', '));
fprintf('  Window types found: %s\n', strjoin(string(windows), ', '));
fprintf('  Age groups: Young (18-44), Middle (45-65), Old (66-88)\n\n');

% Define colors for age groups
age_group_colors = [
    0.1, 0.5, 0.9;    % Young - Blue
    0.8, 0.6, 0.2;    % Middle - Orange
    0.9, 0.2, 0.2     % Old - Red
];

age_group_labels = {'Young', 'Middle', 'Old'};

% ============================================================================
%% 3. CREATE BAR + VIOLIN PLOTS FOR EACH TASK
% ============================================================================

% fprintf('Creating bar + violin plots for each task...\n\n');

n_tasks = length(tasks);
n_windows = length(windows);

% Create figure for each task
for task_idx = 1:n_tasks
    task_name = tasks(task_idx);
    
    % fprintf('Processing task: %s\n', task_name);

    
    % Filter data for this task (convert task_name to string for comparison)
    task_mask = results_table.condition == string(task_name);
    task_data = results_table(task_mask, :);
    
    % Create figure with subplots for each window
    % fig = figure('Name', sprintf('Age-wise V_dFC: %s', task_name), 'NumberTitle', 'off');
    fig.Position = [100, 100, 1400, 900];
    
    for window_idx = 1:n_windows
        window_name = windows(window_idx);
        
        % Filter data for this window
        window_mask = task_data.window == string(window_name);
        window_data = task_data(window_mask, :);
        
        % Extract data by age group
        young_idx = young_mask(task_mask);
        young_idx = young_idx(window_mask);
        middle_idx = middle_mask(task_mask);
        middle_idx = middle_idx(window_mask);
        old_idx = old_mask(task_mask);
        old_idx = old_idx(window_mask);
        
        young_speeds = window_data.vdfc_median(young_idx);
        middle_speeds = window_data.vdfc_median(middle_idx);
        old_speeds = window_data.vdfc_median(old_idx);
        
        % Create subplot
        subplot(2, 2, window_idx);
        hold on;
        
        % Prepare data for plotting
        all_speeds = [];
        all_ages = [];
        group_labels = {};
        
        if ~isempty(young_speeds)
            all_speeds = [all_speeds; young_speeds];
            all_ages = [all_ages; ones(length(young_speeds), 1)];
        end
        if ~isempty(middle_speeds)
            all_speeds = [all_speeds; middle_speeds];
            all_ages = [all_ages; 2*ones(length(middle_speeds), 1)];
        end
        if ~isempty(old_speeds)
            all_speeds = [all_speeds; old_speeds];
            all_ages = [all_ages; 3*ones(length(old_speeds), 1)];
        end
        
        % Plot bar chart (mean ± SD)
        x_pos = 1:3;
        bar_means = [];
        bar_sems = [];
        
        for age_group = 1:3
            group_mask = all_ages == age_group;
            if sum(group_mask) > 0
                group_data = all_speeds(group_mask);
                bar_means(age_group) = mean(group_data);
                bar_sems(age_group) = std(group_data) / sqrt(length(group_data));
            else
                bar_means(age_group) = Na
                N;
                bar_sems(age_group) = NaN;
            end
        end
        
        % Create bar plot
        bars = bar(x_pos, bar_means, 'FaceColor', 'flat', 'EdgeColor', 'black', 'LineWidth', 2);
        
        % Color each bar
        for i = 1:length(bars)
            bars(i).CData = age_group_colors(i, :);
            bars(i).FaceAlpha = 0.6;
        end
        
        % Add error bars
        errorbar(x_pos, bar_means, bar_sems, 'k.', 'LineWidth', 2, 'CapSize', 5);
        
        % Overlay violin plots
        if ~isempty(all_speeds)
            parts = violinplot(all_speeds, all_ages, 'ShowMean', false, 'ShowMedian', true, 'HalfViolin', 'right');
            
            % Color violins
            for i = 1:length(parts)
                parts(i).ViolinColor = age_group_colors(i, :);
                parts(i).ViolinAlpha = 0.3;
                parts(i).BoxColor = age_group_colors(i, :);
                parts(i).BoxAlpha = 0.5;
            end
        end
        
        % Labels and formatting
        set(gca, 'XTick', 1:3, 'XTickLabel', age_group_labels, 'FontSize', 11);
        ylabel('V_{dFC} Median', 'FontSize', 12, 'FontWeight', 'bold');
        xlabel('Age Group', 'FontSize', 12, 'FontWeight', 'bold');
        
        % Add sample size info
        n_young = sum(young_idx);
        n_middle = sum(middle_idx);
        n_old = sum(old_idx);
        
        % title(sprintf('%s: N = {%d, %d, %d}', window_name, n_young, n_middle, n_old), ...
        %     'FontSize', 11, 'FontWeight', 'bold');
        
        grid on;
        grid minor;
        box on;
        hold off;
    end
    
    % Overall title
    % sgtitle(sprintf('Age-wise V_{dFC} Distributions: %s Task', task_name), ...
    %     'FontSize', 14, 'FontWeight', 'bold');
    
    % Save figure
    % saveas(gcf, fullfile(output_dir, sprintf('age_wise_bar_violin_%s_%s.png', task_name, timestamp)));
    % saveas(gcf, fullfile(output_dir, sprintf('age_wise_bar_violin_%s_%s.fig', task_name, timestamp)));
    
    % fprintf('  ✓ Saved figure for: %s\n', task_name);
end

% ============================================================================
%% 4. CREATE COMBINED COMPARISON FIGURE ACROSS ALL TASKS
% ============================================================================

fprintf('\nCreating combined comparison figure across all tasks...\n');

fig_combined = figure('Name', 'All Tasks: Age-wise Comparison', 'NumberTitle', 'off');
fig_combined.Position = [100, 100, 1600, 1000];

subplot_idx = 1;

for task_idx = 1:n_tasks
    for window_idx = 1:n_windows
        task_name = tasks(task_idx);
        window_name = windows(window_idx);
        
        % Filter data
        task_mask = results_table.condition == string(task_name);
        window_mask = results_table.window == string(window_name);
        combined_mask = task_mask & window_mask;
        
        subplot_data = results_table(combined_mask, :);
        
        % Extract age groups
        subplot_young = subplot_data.vdfc_median(subplot_data.age >= 18 & subplot_data.age <= 44);
        subplot_middle = subplot_data.vdfc_median(subplot_data.age >= 45 & subplot_data.age <= 65);
        subplot_old = subplot_data.vdfc_median(subplot_data.age >= 66 & subplot_data.age <= 88);
        
        % Prepare for plotting
        plot_data = [];
        plot_ages = [];
        
        if ~isempty(subplot_young)
            plot_data = [plot_data; subplot_young];
            plot_ages = [plot_ages; ones(length(subplot_young), 1)];
        end
        if ~isempty(subplot_middle)
            plot_data = [plot_data; subplot_middle];
            plot_ages = [plot_ages; 2*ones(length(subplot_middle), 1)];
        end
        if ~isempty(subplot_old)
            plot_data = [plot_data; subplot_old];
            plot_ages = [plot_ages; 3*ones(length(subplot_old), 1)];
        end
        
        subplot(n_tasks, n_windows, subplot_idx);
        hold on;
        
        % Bar chart with SEM
        bar_x = 1:3;
        bar_means_sub = [mean(subplot_young), mean(subplot_middle), mean(subplot_old)];
        bar_sems_sub = [std(subplot_young)/sqrt(max(1,length(subplot_young))), ...
                        std(subplot_middle)/sqrt(max(1,length(subplot_middle))), ...
                        std(subplot_old)/sqrt(max(1,length(subplot_old)))];
        
        bars_sub = bar(bar_x, bar_means_sub, 'FaceColor', 'flat', 'EdgeColor', 'black', 'LineWidth', 1.5);
        for i = 1:length(bars_sub)
            bars_sub(i).CData = age_group_colors(i, :);
            bars_sub(i).FaceAlpha = 0.6;
        end
        
        errorbar(bar_x, bar_means_sub, bar_sems_sub, 'k.', 'LineWidth', 1.5, 'CapSize', 3);
        
        % Violin overlay
        if ~isempty(plot_data)
            parts_combined = violinplot(plot_data, plot_ages, 'ShowMean', false, 'ShowMedian', true, 'HalfViolin', 'right');
            for i = 1:length(parts_combined)
                parts_combined(i).ViolinColor = age_group_colors(i, :);
                parts_combined(i).ViolinAlpha = 0.25;
                parts_combined(i).BoxColor = age_group_colors(i, :);
                parts_combined(i).BoxAlpha = 0.4;
            end
        end
        
        set(gca, 'XTick', 1:3, 'XTickLabel', age_group_labels, 'FontSize', 10);
        
        if window_idx == 1
            ylabel('V_{dFC} Median', 'FontSize', 10, 'FontWeight', 'bold');
        end
        
        title(sprintf('%s / %s', task_name, window_name), 'FontSize', 10, 'FontWeight', 'bold');
        
        grid on;
        grid minor;
        box on;
        hold off;
        
        subplot_idx = subplot_idx + 1;
    end
end

sgtitle('Age-wise V_{dFC}: All Tasks and Window Sizes', 'FontSize', 14, 'FontWeight', 'bold');

% Save combined figure
saveas(fig_combined, fullfile(output_dir, sprintf('combined_age_wise_comparison_%s.png', timestamp)));
saveas(fig_combined, fullfile(output_dir, sprintf('combined_age_wise_comparison_%s.fig', timestamp)));

fprintf('✓ Saved combined comparison figure\n');

% ============================================================================
%% 5. SUMMARY STATISTICS
% ============================================================================

fprintf('\n=== Summary Statistics by Age Group ===\n\n');

for task_idx = 1:n_tasks
    task_name = tasks(task_idx);
    fprintf('TASK: %s\n', task_name);
    fprintf('─────────────────────────────────────────\n');
    
    task_mask = results_table.condition == string(task_name);
    task_data = results_table(task_mask, :);
    
    for window_idx = 1:n_windows
        window_name = windows(window_idx);
        
        window_mask = task_data.window == string(window_name);
        window_data = task_data(window_mask, :);
        
        young_data = window_data.vdfc_median(window_data.age >= 18 & window_data.age <= 44);
        middle_data = window_data.vdfc_median(window_data.age >= 45 & window_data.age <= 65);
        old_data = window_data.vdfc_median(window_data.age >= 66 & window_data.age <= 88);
        
        fprintf('\n  Window: %s\n', window_name);
        fprintf('    Young  (18-44): Mean=%.4f, SD=%.4f, N=%d\n', ...
            mean(young_data), std(young_data), length(young_data));
        fprintf('    Middle (45-65): Mean=%.4f, SD=%.4f, N=%d\n', ...
            mean(middle_data), std(middle_data), length(middle_data));
        fprintf('    Old    (66-88): Mean=%.4f, SD=%.4f, N=%d\n', ...
            mean(old_data), std(old_data), length(old_data));
    end
    fprintf('\n');
end

fprintf('\n=== Analysis Complete ===\n');
fprintf('Figures saved to: %s\n', output_dir);
fprintf('Timestamp: %s\n', timestamp);
