%% Plot vdFC Speed vs Age for ALL Subnetworks
% This script creates correlation and group comparison plots for all subnetworks
% Generates a separate figure for each subnetwork with two subplots:
% 1. Scatter plot with correlation line (vdFC speed vs age)
% 2. Violin/Box plot showing group differences with significance markers

%% Load data
clc;
clear;
movie_raw = load("C:\Datasets\Main\camcan_preproc_data_suman\movie_sorted.mat");
addpath('C:\Codes\Event_Horizon\dFCwalk-main');
age = movie_raw.movie_sorted(:,3);
age = cell2mat(age);
% Load vdFC results
% ts_vdfc = load("C:\Datasets\Main\vdfc_variables\vdfc_results\vdFC_clear_run\vDFC_results_suman_smt_dtd_bp_4_20_all_subnetworks_1318_29012026.mat") % smt
% ts_vdfc = load("C:\Datasets\Main\vdfc_variables\vdfc_results\vdFC_clear_run\vDFC_results_suman_movie_dtd_bp_4_20_all_subnetworks_1113_30012026.mat") % movie
ts_vdfc_file = "C:\Datasets\Main\vdfc_variables\vdfc_results\vdFC_clear_run\vDFC_results_suman_rst_dtd_bp_4_20_all_subnetworks_1104_30012026.mat"; % change file to switch condition
ts_vdfc = load(ts_vdfc_file);

% Toggle which bin to use: 1=Short, 2=Medium, 3=Long
active_window_bin = 1;
window_bin_labels = {'Short', 'Medium', 'Long'};

% Condition-specific window bins
window_bins_movie = {3:6, 7:24, 25:85};
window_bins_rest_smt = {3:8, 9:30, 31:107};

% Infer condition from selected file
if contains(lower(ts_vdfc_file), 'movie')
    task_name = 'movie';
    window_bins = window_bins_movie;
elseif contains(lower(ts_vdfc_file), 'smt')
    task_name = 'smt';
    window_bins = window_bins_rest_smt;
elseif contains(lower(ts_vdfc_file), 'rst') || contains(lower(ts_vdfc_file), 'rest')
    task_name = 'rest';
    window_bins = window_bins_rest_smt;
else
    task_name = 'unknown';
    window_bins = window_bins_rest_smt;
    warning('Could not infer condition from file name. Using rest/smt window bins.');
end

if active_window_bin < 1 || active_window_bin > numel(window_bins)
    error('active_window_bin must be 1 (Short), 2 (Medium), or 3 (Long).');
end

window_range = window_bins{active_window_bin};
window_label = window_bin_labels{active_window_bin};
fprintf('Condition: %s | Window bin: %s\n', task_name, window_label);


% Define age groups
young_mask = age >= 18 & age <= 44;
middle_mask = age >= 45 & age <= 65;
old_mask = age >= 66 & age <= 88;

% Get all subnetwork names
networks = fieldnames(ts_vdfc.all_subnetworks_results);
disp(['Found ' num2str(length(networks)) ' subnetworks: ' strjoin(networks, ', ')]);

%% Create output directory for figures
output_dir = ['C:\Datasets\Main\results\subnet_results\' task_name '_w_bin_' lower(window_label) '_' datestr(now, 'yyyymmdd_HHMMSS')];
if ~exist(output_dir, 'dir')
    mkdir(output_dir);
end

%% Loop through all subnetworks
for net_idx = 1:length(networks)
    network_name = networks{net_idx};
    fprintf('\n=== Processing %s (%d/%d) ===\n', network_name, net_idx, length(networks));
    
    % % Extract median speed for this subnetwork
    % try
    %     median_speed = ts_vdfc.all_subnetworks_results.(network_name).all_dfc_speeds.(field_name);
    % catch
    %     fprintf('Warning: Could not load data for %s, skipping...\n', network_name);
    %     continue;
    % end
    
    n_subj = 645;
    % Merge all columns per subject (concatenate all windows for each subject)
    merged_data = cell(n_subj, 1);
    for subj = 1:n_subj
        subject_speeds = [];
        % Concatenate speed series from selected bin window list
        for w = window_range
            field_name = ['W' num2str(w)];
            if isfield(ts_vdfc.all_subnetworks_results.(network_name).all_speed_series, field_name) && ~isempty(ts_vdfc.all_subnetworks_results.(network_name).all_speed_series.(field_name){subj})
                subject_speeds = [subject_speeds; ts_vdfc.all_subnetworks_results.(network_name).all_speed_series.(field_name){subj}];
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
        % median_speed(subj) = mean(randsample(speed_series_merged_rest.all_windows{subj}, 1288));
    end

    median_speed = mean_speed; % Use mean speed for correlation and group comparison

    % Create figure
    fig = figure('Position', [100, 100, 1600, 600]);
    
    % PLOT 1: Scatter plot with Pearson correlation
    subplot(1, 2, 1);
    scatter(age, median_speed, 100, 'filled', 'MarkerFaceColor', [0.5 0.5 0.5], ...
        'MarkerFaceAlpha', 0.6);
    hold on;
    
    % Add regression line
    p = polyfit(age, median_speed, 1);
    yfit = polyval(p, age);
    plot(age, yfit, 'Color', [0.3 0.3 0.3], 'LineWidth', 3);
    
    % Calculate Pearson correlation
    [r, pval] = corr(age, median_speed, 'Type', 'Pearson');
    
    % Labels and formatting
    xlabel('Age', 'FontSize', 24, 'FontWeight', 'bold');
    ylabel('vdFC Speed', 'FontSize', 24, 'FontWeight', 'bold');
    title(sprintf('%s: vdFC Speed vs Age', network_name), 'FontSize', 26, 'FontWeight', 'bold');
    xlim([min(age)-5, max(age)+5]);
    ylim([min(median_speed)*0.95, max(median_speed)*1.05]);
    
    % Add correlation text
    text(0.05, 0.95, sprintf('Pearson r = %.3f\np = %.2e', r, pval), ...
        'Units', 'normalized', 'FontSize', 20, 'FontWeight', 'bold', ...
        'VerticalAlignment', 'top');
    
    set(gca, 'FontSize', 18, 'LineWidth', 1.5);
    grid on;
    hold off;
    
    % PLOT 2: Violin/Box plot with significance markers
    subplot(1, 2, 2);
    
    % Prepare data by age groups
    group_data = {
        median_speed(young_mask),
        median_speed(middle_mask),
        median_speed(old_mask)
    };
    group_names = {'Young', 'Middle', 'Old'};
    colors = [0.2 0.4 0.6; 0.8 0.6 0.2; 0.6 0.2 0.4];
    
    % Prepare data for plotting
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
        
        % Calculate quartiles and outliers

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
        f = f(:);
        xi = xi(:);
        f = f / max(f) * 0.4; % Width of half violin
        
        % Plot half-violin on the left side
        fill([xpos - f; flipud(xpos*ones(size(f)))], [xi; flipud(xi)], colors(i,:), ...
            'FaceAlpha', 0.5, 'EdgeColor', 'none');
        
        % Recalculate actual whiskers for display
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
        
        % Overlay individual data points
        xjitter = xpos + box_offset + (rand(length(ydata), 1) - 0.5) * 0.12;
        scatter(xjitter, ydata, 20, 'filled', 'MarkerFaceColor', colors(i,:), ...
            'MarkerFaceAlpha', 0.4, 'MarkerEdgeColor', 'none');
    end
    
    % Calculate significance and add markers
    max_val = max(cellfun(@max, group_data));
    y_levels = linspace(max_val*1.0, max_val*1.1, 3);
    
    % Adjacent group comparisons
    level_idx = 1;
    [~, p12] = kstest2(group_data{1}, group_data{2});
    if p12 < 0.05
        plot([1, 2], [y_levels(level_idx), y_levels(level_idx)], 'k-', 'LineWidth', 2);
        text(1.5, y_levels(level_idx)*1.005, get_sig_marker(p12), ...
            'HorizontalAlignment', 'center', 'FontSize', 18, 'FontWeight', 'bold');
    end
    
    level_idx = 2;
    [~, p23] = kstest2(group_data{2}, group_data{3});
    if p23 < 0.05
        plot([2, 3], [y_levels(level_idx), y_levels(level_idx)], 'k-', 'LineWidth', 2);
        text(2.5, y_levels(level_idx)*1.005, get_sig_marker(p23), ...
            'HorizontalAlignment', 'center', 'FontSize', 18, 'FontWeight', 'bold');
    end
    
    level_idx = 3;
    [~, p13] = kstest2(group_data{1}, group_data{3});
    if p13 < 0.05
        plot([1, 3], [y_levels(level_idx), y_levels(level_idx)], 'k-', 'LineWidth', 2);
        text(2, y_levels(level_idx)*1.005, get_sig_marker(p13), ...
            'HorizontalAlignment', 'center', 'FontSize', 18, 'FontWeight', 'bold');
    end
    
    % Labels and formatting
    ylabel('vdFC Speed', 'FontSize', 24, 'FontWeight', 'bold');
    xlabel('Age Group', 'FontSize', 24, 'FontWeight', 'bold');
    title(sprintf('%s: vdFC Speed by Age Group (%s)', network_name, window_label), 'FontSize', 26, 'FontWeight', 'bold');
    set(gca, 'FontSize', 20, 'LineWidth', 1.5);
    xticks(1:3);
    xticklabels(group_names);
    xlim([0.5, 3.5]);
    ylim([min(all_data)*0.95, y_levels(3)*1.03]);
    
    hold off;
    
    % Save figure
    saveas(fig, fullfile(output_dir, sprintf('vdfc_%s_vs_mean_age.png', network_name)));
    saveas(fig, fullfile(output_dir, sprintf('vdfc_%s_vs_mean_age.fig', network_name)));
    
    % Print statistics
    fprintf('Correlation: r = %.3f, p = %.2e\n', r, pval);
    fprintf('Young vs Middle: p = %.4f %s\n', p12, get_sig_marker(p12));
    fprintf('Middle vs Old: p = %.4f %s\n', p23, get_sig_marker(p23));
    fprintf('Young vs Old: p = %.4f %s\n', p13, get_sig_marker(p13));
    
    close(fig); % Close to save memory
    
   % PLOT 3: Distribution histograms for age groups
    fprintf('Plotting distribution for %s...\n', network_name);
    
    try
        % Extract speed series for this window and network
        
        young_speeds = merged_data(young_mask);
        middle_speeds = merged_data(middle_mask);
        old_speeds = merged_data(old_mask);
        
        % Merge speeds into single arrays per group
        young_speeds = vertcat(young_speeds{:});
        middle_speeds = vertcat(middle_speeds{:});
        old_speeds = vertcat(old_speeds{:});
        
        SpeedsCell = {young_speeds, middle_speeds, old_speeds};
        
        % Build and plot histograms
        [HistoYoung, HistoMiddle, HistoOld, ks_stat] = BuildAgeGroupHistograms_3Groups(SpeedsCell, 30);
        fig_dist = PlotAgeGroupsHistograms_3Groups(HistoYoung, HistoMiddle, HistoOld);
        
        % Update title to include network name
        sgtitle(sprintf('%s: vdFC Speed Distribution by Age Group', network_name), ...
            'FontSize', 26, 'FontWeight', 'bold');

            
        % Save distribution figure
        saveas(fig_dist, fullfile(output_dir, sprintf('vdfc_%s_distribution.png', network_name)));
        saveas(fig_dist, fullfile(output_dir, sprintf('vdfc_%s_distribution.fig', network_name)));
        
        fprintf('Distribution KS stats:\n');

        disp(ks_stat);
        % save distribution plots
        saveas(gcf, fullfile(['vdfc_speed_distribution_' network_name '_' lower(window_label) '.png']));
        saveas(gcf, fullfile(['vdfc_speed_distribution_' network_name '_' lower(window_label) '.fig']));
        % save ks test results as csv
        csv_filename = fullfile(output_dir, ['ks_test_results_' task_name '_' network_name '_' lower(window_label) '.csv']);
        csv_data = {'Group Comparison', 'p-value'; ...
            'Young vs Middle', ks_stat.Young_vs_Middle; ...
            'Middle vs Old', ks_stat.Middle_vs_Old; ...
            'Young vs Old', ks_stat.Young_vs_Old};
        writecell(csv_data, csv_filename);
        close(fig_dist); % Close to save memory
    catch ME
        fprintf('Warning: Could not plot distribution for %s: %s\n', network_name, ME.message);
    end
end

fprintf('\n=== All plots saved to: %s ===\n', output_dir);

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
