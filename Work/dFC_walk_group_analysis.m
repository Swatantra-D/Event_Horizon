%% dFC Walk Analysis for Three Age Groups
% This script calculates dFC walk (speeds) per subject and performs
% group-based statistical analysis for young, middle, and old age groups

clear all; close all; clc;

% Add dFCwalk toolbox to path
addpath('c:\Codes\Event_Horizon\dFCwalk-main\');

% Define data paths
data_path = 'c:\Codes\Event_Horizon\Work\data\';
young_file = fullfile(data_path, 'young_dfc.mat');
middle_file = fullfile(data_path, 'middle_dfc.mat');
old_file = fullfile(data_path, 'old_dfc.mat');

% Parameters for dFC speed calculation
vstep = 1; % Step size for speed calculation (default = 1 for consecutive windows)

%% Load and process each age group
fprintf('Loading dFC data for all age groups...\n');

% Initialize storage for results
young_speeds = {};
middle_speeds = {};
old_speeds = {};

young_typ_speeds = [];
middle_typ_speeds = [];
old_typ_speeds = [];

%% Process Young Group
fprintf('Processing Young group...\n');
if exist(young_file, 'file')
    young_data = load(young_file);
    young_field = fieldnames(young_data);
    young_dfc_stream = young_data.(young_field{1}); % Get the dFC stream data
    
    % Check data dimensions
    fprintf('Young group dFC stream dimensions: %s\n', mat2str(size(young_dfc_stream)));
    
    % If data is 4D, determine the correct dimensions and process each subject
    if ndims(young_dfc_stream) == 4
        data_dims = size(young_dfc_stream);
        fprintf('Data dimensions: %s\n', mat2str(data_dims));
        
        % Check if data is [subjects, timepoints, regions, regions] or [subjects, regions, regions, timepoints]
        if data_dims(3) == data_dims(4) && data_dims(3) < data_dims(2)
            % Format: [subjects, timepoints, regions, regions]
            n_subjects_young = data_dims(1);
            n_timepoints = data_dims(2);
            n_regions = data_dims(3);
            fprintf('Detected format: [subjects=%d, timepoints=%d, regions=%d, regions=%d]\n', ...
                n_subjects_young, n_timepoints, n_regions, n_regions);
            
            for subj = 1:n_subjects_young
                % Extract subject's dFC stream and transpose to (regions x regions x time)
                subj_dfc_temp = squeeze(young_dfc_stream(subj, :, :, :)); % (timepoints x regions x regions)
                subj_dfc = permute(subj_dfc_temp, [2, 3, 1]); % (regions x regions x timepoints)
                
                % Calculate dFC speeds for this subject
                [typ_speed, speeds] = dFC_Speeds(subj_dfc, vstep);
                
                young_speeds{subj} = speeds;
                young_typ_speeds(subj) = typ_speed;
                
                fprintf('Young subject %d: typical speed = %.4f\n', subj, typ_speed);
            end
            
        elseif data_dims(2) == data_dims(3) && data_dims(2) < data_dims(4)
            % Format: [subjects, regions, regions, timepoints]
            n_subjects_young = data_dims(1);
            n_regions = data_dims(2);
            n_timepoints = data_dims(4);
            fprintf('Detected format: [subjects=%d, regions=%d, regions=%d, timepoints=%d]\n', ...
                n_subjects_young, n_regions, n_regions, n_timepoints);
            
            for subj = 1:n_subjects_young
                % Extract subject's dFC stream (regions x regions x time)
                subj_dfc = squeeze(young_dfc_stream(subj, :, :, :));
                
                % Calculate dFC speeds for this subject
                [typ_speed, speeds] = dFC_Speeds(subj_dfc, vstep);
                
                young_speeds{subj} = speeds;
                young_typ_speeds(subj) = typ_speed;
                
                fprintf('Young subject %d: typical speed = %.4f\n', subj, typ_speed);
            end
            
        else
            error('Cannot determine the correct data format from dimensions: %s', mat2str(data_dims));
        end
        
    elseif ndims(young_dfc_stream) == 3
        % Single subject or already processed data
        [typ_speed, speeds] = dFC_Speeds(young_dfc_stream, vstep);
        young_speeds{1} = speeds;
        young_typ_speeds(1) = typ_speed;
        n_subjects_young = 1;
    end
else
    fprintf('Warning: Young dFC file not found!\n');
    n_subjects_young = 0;
end

%% Process Middle Group
fprintf('\nProcessing Middle group...\n');
if exist(middle_file, 'file')
    middle_data = load(middle_file);
    middle_field = fieldnames(middle_data);
    middle_dfc_stream = middle_data.(middle_field{1});
    
    fprintf('Middle group dFC stream dimensions: %s\n', mat2str(size(middle_dfc_stream)));
    
    if ndims(middle_dfc_stream) == 4
        data_dims = size(middle_dfc_stream);
        
        if data_dims(3) == data_dims(4) && data_dims(3) < data_dims(2)
            % Format: [subjects, timepoints, regions, regions]
            n_subjects_middle = data_dims(1);
            fprintf('Number of middle subjects: %d\n', n_subjects_middle);
            
            for subj = 1:n_subjects_middle
                subj_dfc_temp = squeeze(middle_dfc_stream(subj, :, :, :));
                subj_dfc = permute(subj_dfc_temp, [2, 3, 1]);
                [typ_speed, speeds] = dFC_Speeds(subj_dfc, vstep);
                
                middle_speeds{subj} = speeds;
                middle_typ_speeds(subj) = typ_speed;
                
                fprintf('Middle subject %d: typical speed = %.4f\n', subj, typ_speed);
            end
            
        elseif data_dims(2) == data_dims(3) && data_dims(2) < data_dims(4)
            % Format: [subjects, regions, regions, timepoints]
            n_subjects_middle = data_dims(1);
            fprintf('Number of middle subjects: %d\n', n_subjects_middle);
            
            for subj = 1:n_subjects_middle
                subj_dfc = squeeze(middle_dfc_stream(subj, :, :, :));
                [typ_speed, speeds] = dFC_Speeds(subj_dfc, vstep);
                
                middle_speeds{subj} = speeds;
                middle_typ_speeds(subj) = typ_speed;
                
                fprintf('Middle subject %d: typical speed = %.4f\n', subj, typ_speed);
            end
        else
            error('Cannot determine the correct data format for middle group');
        end
        
    elseif ndims(middle_dfc_stream) == 3
        [typ_speed, speeds] = dFC_Speeds(middle_dfc_stream, vstep);
        middle_speeds{1} = speeds;
        middle_typ_speeds(1) = typ_speed;
        n_subjects_middle = 1;
    end
else
    fprintf('Warning: Middle dFC file not found!\n');
    n_subjects_middle = 0;
end

%% Process Old Group
fprintf('\nProcessing Old group...\n');
if exist(old_file, 'file')
    old_data = load(old_file);
    old_field = fieldnames(old_data);
    old_dfc_stream = old_data.(old_field{1});
    
    fprintf('Old group dFC stream dimensions: %s\n', mat2str(size(old_dfc_stream)));
    
    if ndims(old_dfc_stream) == 4
        data_dims = size(old_dfc_stream);
        
        if data_dims(3) == data_dims(4) && data_dims(3) < data_dims(2)
            % Format: [subjects, timepoints, regions, regions]
            n_subjects_old = data_dims(1);
            fprintf('Number of old subjects: %d\n', n_subjects_old);
            
            for subj = 1:n_subjects_old
                subj_dfc_temp = squeeze(old_dfc_stream(subj, :, :, :));
                subj_dfc = permute(subj_dfc_temp, [2, 3, 1]);
                [typ_speed, speeds] = dFC_Speeds(subj_dfc, vstep);
                
                old_speeds{subj} = speeds;
                old_typ_speeds(subj) = typ_speed;
                
                fprintf('Old subject %d: typical speed = %.4f\n', subj, typ_speed);
            end
            
        elseif data_dims(2) == data_dims(3) && data_dims(2) < data_dims(4)
            % Format: [subjects, regions, regions, timepoints]
            n_subjects_old = data_dims(1);
            fprintf('Number of old subjects: %d\n', n_subjects_old);
            
            for subj = 1:n_subjects_old
                subj_dfc = squeeze(old_dfc_stream(subj, :, :, :));
                [typ_speed, speeds] = dFC_Speeds(subj_dfc, vstep);
                
                old_speeds{subj} = speeds;
                old_typ_speeds(subj) = typ_speed;
                
                fprintf('Old subject %d: typical speed = %.4f\n', subj, typ_speed);
            end
        else
            error('Cannot determine the correct data format for old group');
        end
        
    elseif ndims(old_dfc_stream) == 3
        [typ_speed, speeds] = dFC_Speeds(old_dfc_stream, vstep);
        old_speeds{1} = speeds;
        old_typ_speeds(1) = typ_speed;
        n_subjects_old = 1;
    end
else
    fprintf('Warning: Old dFC file not found!\n');
    n_subjects_old = 0;
end

%% Group-based Statistical Analysis
fprintf('\n=== GROUP-BASED STATISTICAL ANALYSIS ===\n');

% Combine data for analysis
all_typ_speeds = [];
group_labels = [];

if n_subjects_young > 0
    all_typ_speeds = [all_typ_speeds, young_typ_speeds];
    group_labels = [group_labels, ones(1, n_subjects_young)]; % 1 = Young
end

if n_subjects_middle > 0
    all_typ_speeds = [all_typ_speeds, middle_typ_speeds];
    group_labels = [group_labels, 2*ones(1, n_subjects_middle)]; % 2 = Middle
end

if n_subjects_old > 0
    all_typ_speeds = [all_typ_speeds, old_typ_speeds];
    group_labels = [group_labels, 3*ones(1, n_subjects_old)]; % 3 = Old
end

% Descriptive statistics
fprintf('\nDescriptive Statistics:\n');
if n_subjects_young > 0
    fprintf('Young group (n=%d): Mean=%.4f, Std=%.4f, Median=%.4f\n', ...
        n_subjects_young, mean(young_typ_speeds), std(young_typ_speeds), median(young_typ_speeds));
end

if n_subjects_middle > 0
    fprintf('Middle group (n=%d): Mean=%.4f, Std=%.4f, Median=%.4f\n', ...
        n_subjects_middle, mean(middle_typ_speeds), std(middle_typ_speeds), median(middle_typ_speeds));
end

if n_subjects_old > 0
    fprintf('Old group (n=%d): Mean=%.4f, Std=%.4f, Median=%.4f\n', ...
        n_subjects_old, mean(old_typ_speeds), std(old_typ_speeds), median(old_typ_speeds));
end

%% Statistical Tests
fprintf('\nStatistical Tests:\n');

% One-way ANOVA (if we have all three groups)
if n_subjects_young > 0 && n_subjects_middle > 0 && n_subjects_old > 0
    [p_anova, tbl, stats] = anova1(all_typ_speeds, group_labels, 'off');
    fprintf('One-way ANOVA: F(2,%d) = %.4f, p = %.6f\n', ...
        length(all_typ_speeds)-3, tbl{2,5}, p_anova);
    
    if p_anova < 0.05
        fprintf('Significant group differences detected!\n');
        
        % Post-hoc tests (Tukey HSD)
        c = multcompare(stats, 'Display', 'off');
        fprintf('\nPost-hoc comparisons (Tukey HSD):\n');
        group_names = {'Young', 'Middle', 'Old'};
        for i = 1:size(c,1)
            fprintf('%s vs %s: p = %.6f\n', ...
                group_names{c(i,1)}, group_names{c(i,2)}, c(i,6));
        end
    end
end

% Pairwise t-tests
if n_subjects_young > 0 && n_subjects_middle > 0
    [~, p_young_middle] = ttest2(young_typ_speeds, middle_typ_speeds);
    fprintf('Young vs Middle: t-test p = %.6f\n', p_young_middle);
end

if n_subjects_young > 0 && n_subjects_old > 0
    [~, p_young_old] = ttest2(young_typ_speeds, old_typ_speeds);
    fprintf('Young vs Old: t-test p = %.6f\n', p_young_old);
end

if n_subjects_middle > 0 && n_subjects_old > 0
    [~, p_middle_old] = ttest2(middle_typ_speeds, old_typ_speeds);
    fprintf('Middle vs Old: t-test p = %.6f\n', p_middle_old);
end

%% Visualization
fprintf('\nCreating visualizations...\n');

% Figure 1: Box plot of typical speeds by group
figure('Position', [100, 100, 800, 600]);

subplot(2,2,1);
group_data = {};
group_names = {};
if n_subjects_young > 0
    group_data{end+1} = young_typ_speeds;
    group_names{end+1} = 'Young';
end
if n_subjects_middle > 0
    group_data{end+1} = middle_typ_speeds;
    group_names{end+1} = 'Middle';
end
if n_subjects_old > 0
    group_data{end+1} = old_typ_speeds;
    group_names{end+1} = 'Old';
end

boxplot([group_data{:}], 'Labels', group_names);
ylabel('Typical dFC Speed');
title('dFC Walk Speeds by Age Group');
grid on;

% Figure 2: Individual speed time series (first few subjects per group)
subplot(2,2,2);
hold on;
colors = {'b', 'r', 'g'};
legend_entries = {};

if n_subjects_young > 0 && ~isempty(young_speeds{1})
    plot(young_speeds{1}, 'Color', colors{1}, 'LineWidth', 1.5);
    legend_entries{end+1} = 'Young (Subj 1)';
end

if n_subjects_middle > 0 && ~isempty(middle_speeds{1})
    plot(middle_speeds{1}, 'Color', colors{2}, 'LineWidth', 1.5);
    legend_entries{end+1} = 'Middle (Subj 1)';
end

if n_subjects_old > 0 && ~isempty(old_speeds{1})
    plot(old_speeds{1}, 'Color', colors{3}, 'LineWidth', 1.5);
    legend_entries{end+1} = 'Old (Subj 1)';
end

xlabel('Time Window');
ylabel('dFC Speed');
title('Example Speed Time Series');
legend(legend_entries, 'Location', 'best');
grid on;

% Figure 3: Histogram of typical speeds
subplot(2,2,3);
hold on;
if n_subjects_young > 0
    histogram(young_typ_speeds, 'FaceColor', colors{1}, 'FaceAlpha', 0.5, 'EdgeColor', 'none');
end
if n_subjects_middle > 0
    histogram(middle_typ_speeds, 'FaceColor', colors{2}, 'FaceAlpha', 0.5, 'EdgeColor', 'none');
end
if n_subjects_old > 0
    histogram(old_typ_speeds, 'FaceColor', colors{3}, 'FaceAlpha', 0.5, 'EdgeColor', 'none');
end
xlabel('Typical dFC Speed');
ylabel('Frequency');
title('Distribution of Typical Speeds');
legend(group_names, 'Location', 'best');
grid on;

% Figure 4: Mean and SEM across groups
subplot(2,2,4);
mean_speeds = [];
sem_speeds = [];
x_labels = {};

if n_subjects_young > 0
    mean_speeds(end+1) = mean(young_typ_speeds);
    sem_speeds(end+1) = std(young_typ_speeds) / sqrt(n_subjects_young);
    x_labels{end+1} = 'Young';
end
if n_subjects_middle > 0
    mean_speeds(end+1) = mean(middle_typ_speeds);
    sem_speeds(end+1) = std(middle_typ_speeds) / sqrt(n_subjects_middle);
    x_labels{end+1} = 'Middle';
end
if n_subjects_old > 0
    mean_speeds(end+1) = mean(old_typ_speeds);
    sem_speeds(end+1) = std(old_typ_speeds) / sqrt(n_subjects_old);
    x_labels{end+1} = 'Old';
end

bar(mean_speeds, 'FaceColor', [0.7 0.7 0.7]);
hold on;
errorbar(1:length(mean_speeds), mean_speeds, sem_speeds, 'k.', 'LineWidth', 2);
set(gca, 'XTickLabel', x_labels);
ylabel('Mean Typical dFC Speed');
title('Mean ± SEM by Age Group');
grid on;

% Save the figure
saveas(gcf, fullfile(data_path, 'dfc_walk_analysis.png'));

%% Save Results
fprintf('\nSaving results...\n');

% Create results structure
results = struct();
results.young.speeds = young_speeds;
results.young.typical_speeds = young_typ_speeds;
results.young.n_subjects = n_subjects_young;

results.middle.speeds = middle_speeds;
results.middle.typical_speeds = middle_typ_speeds;
results.middle.n_subjects = n_subjects_middle;

results.old.speeds = old_speeds;
results.old.typical_speeds = old_typ_speeds;
results.old.n_subjects = n_subjects_old;

results.parameters.vstep = vstep;
results.analysis_date = datestr(now);

if exist('p_anova', 'var')
    results.statistics.anova_p = p_anova;
    results.statistics.anova_table = tbl;
end

if exist('p_young_middle', 'var')
    results.statistics.young_vs_middle_p = p_young_middle;
end
if exist('p_young_old', 'var')
    results.statistics.young_vs_old_p = p_young_old;
end
if exist('p_middle_old', 'var')
    results.statistics.middle_vs_old_p = p_middle_old;
end

% Save results
save(fullfile(data_path, 'dfc_walk_results.mat'), 'results');

fprintf('\nAnalysis completed!\n');
fprintf('Results saved to: %s\n', fullfile(data_path, 'dfc_walk_results.mat'));
fprintf('Figure saved to: %s\n', fullfile(data_path, 'dfc_walk_analysis.png'));
