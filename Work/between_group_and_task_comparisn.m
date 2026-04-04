%% notebook for plotting and analysis between group and task comparisons of V_dFC median values

% clear workspace and command window
clear; clc;

% set output directory for saving figures

fprintf('Loading median V_dFC data from central_tendency output...\n');

% Load central tendency results table (contains all state/window/subject data)
results_table = readtable("C:\Datasets\Main\vdfc_variables\vdfc_results\vdFC_clear_run\vdfc_central_tendency_all_data_120830032026.csv");
fprintf('  Loaded results table: %d rows × %d columns\n', height(results_table), width(results_table));
fprintf('  Columns: %s\n', strjoin(results_table.Properties.VariableNames, ', '));

%% Load age data
movie_raw = load("C:\Datasets\Main\camcan_preproc_data_suman\movie_sorted.mat");
age = movie_raw.movie_sorted(:,3); % age column
% convert age to numeric
age = cell2mat(age);

fprintf('  Age data loaded: %d subjects, age range: [%f, %f]\n', ...
    length(age), min(age), max(age));

% Define age groups
young_mask = age >= 18 & age <= 44;
middle_mask = age >= 45 & age <= 65;
old_mask = age >= 66 & age <= 88;
fprintf('  Age distribution: Young=%d, Middle=%d, Old=%d\n', ...
    sum(young_mask), sum(middle_mask), sum(old_mask));

disp('Data loaded and age groups defined.');

% Prepare data table
dataTable = table();
dataTable.vdfc_median = results_table.vdfc_median;

% Map age to subject IDs - extract numeric IDs from cell array
subject_ids = cell2mat(results_table.ID);
dataTable.age = zeros(height(results_table), 1);
n_valid = 0;
for i = 1:length(subject_ids)
    if subject_ids(i) <= length(age) && subject_ids(i) > 0
        dataTable.age(i) = age(subject_ids(i));
        n_valid = n_valid + 1;
    else
        dataTable.age(i) = NaN;
    end
end

fprintf('  Age mapping: %d/%d entries successfully mapped\n', n_valid, height(results_table));
fprintf('  Mapped age range: [%f, %f]\n', min(dataTable.age(~isnan(dataTable.age))), ...
    max(dataTable.age(~isnan(dataTable.age))));

% Check for condition column - it might be named differently
if ismember('condition', results_table.Properties.VariableNames)
    condition_col = 'condition';
elseif ismember('state', results_table.Properties.VariableNames)
    condition_col = 'state';
else
    error('Cannot find condition or state column. Available columns: %s', strjoin(results_table.Properties.VariableNames, ', '));
end

dataTable.condition = categorical(results_table.(condition_col));
dataTable.window = categorical(results_table.window);

timestamp = datestr(now, 'yyyymmdd_HHMMSS');
output_dir = fullfile('C:\Datasets\Main\results', [timestamp '_violin_grid_comparison']);
if ~isdir(output_dir)
    mkdir(output_dir);
end
cd(output_dir);

%% Create separate plots for each window type
fprintf('Creating violin plots for each window type...\n');

% Get unique values
mental_states = unique(dataTable.condition);
window_sizes = unique(dataTable.window);
n_state = length(mental_states);
n_window = length(window_sizes);

% Colors for mental states (consistent with scatter plot viz)
state_colors_map = containers.Map();
state_colors_map('resting state') = [0.1, 0.5, 0.9];      % Blue
state_colors_map('sensorimotor task') = [0.2, 0.8, 0.2];  % Green
state_colors_map('movie watching') = [0.7, 0.2, 0.7];     % Purple

% Age group colors
group_names = {'Young', 'Middle', 'Old'};
age_colors = [0.2 0.4 0.6; 0.8 0.6 0.2; 0.6 0.2 0.4];

% Loop through each window size
for w = 1:n_window
    current_window = window_sizes(w);
    fprintf('  Processing window: %s\n', string(current_window));
    
    % Filter data for this window
    window_mask = dataTable.window == string(current_window);
    window_data = dataTable(window_mask, :);
    
    % Create age group masks for this window
    young_window = window_data.age >= 18 & window_data.age <= 44;
    middle_window = window_data.age >= 45 & window_data.age <= 65;
    old_window = window_data.age >= 66 & window_data.age <= 88;
    
    % Prepare data by age groups
    group_data = {
        window_data.vdfc_median(young_window),
        window_data.vdfc_median(middle_window),
        window_data.vdfc_median(old_window)
    };
    
    % Debug output
    fprintf('    Young: %d, Middle: %d, Old: %d subjects\n', ...
        length(group_data{1}), length(group_data{2}), length(group_data{3}));
    
    % Create figure for this window
    fig = figure('Position', [100, 100, 1000, 700]);
    hold on;
    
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
        
        if isempty(ydata)
            continue;
        end
        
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
        if ~isempty(ydata_no_outliers) && length(ydata_no_outliers) > 1
            [f, xi] = ksdensity(ydata_no_outliers);
            % Ensure column vectors
            f = f(:);
            xi = xi(:);
            % Normalize and scale the violin width
            f = f / max(f) * 0.4; % Width of half violin
            
            % Plot half-violin on the left side
            fill([xpos - f; flipud(xpos*ones(size(f)))], [xi; flipud(xi)], age_colors(i,:), ...
                'FaceAlpha', 0.5, 'EdgeColor', 'none');
        end
        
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
        scatter(xjitter, ydata, 20, 'filled', 'MarkerFaceColor', age_colors(i,:), ...
            'MarkerFaceAlpha', 0.4, 'MarkerEdgeColor', 'none');
    end
    
    % Calculate significance and add markers
    if ~isempty(all_data)
        max_val = max(all_data);
        y_levels = linspace(max_val*1.0, max_val*1.1, 3);
        
        % Adjacent group comparisons (level 1)
        level_idx = 1;
        % Group 1 vs 2
        if length(group_data{1}) > 1 && length(group_data{2}) > 1
            [~, p12] = kstest2(group_data{1}, group_data{2});
            if p12 < 0.05
                plot([1, 2], [y_levels(level_idx), y_levels(level_idx)], 'k-', 'LineWidth', 2);
                text(1.5, y_levels(level_idx)*1.02, get_sig_marker(p12), ...
                    'HorizontalAlignment', 'center', 'FontSize', 16, 'FontWeight', 'bold');
            end
        end
        
        % Group 2 vs 3
        if length(group_data{2}) > 1 && length(group_data{3}) > 1
            [~, p23] = kstest2(group_data{2}, group_data{3});
            level_idx = 2;
            if p23 < 0.05
                plot([2, 3], [y_levels(level_idx), y_levels(level_idx)], 'k-', 'LineWidth', 2);
                text(2.5, y_levels(level_idx)*1.02, get_sig_marker(p23), ...
                    'HorizontalAlignment', 'center', 'FontSize', 16, 'FontWeight', 'bold');
            end
        end
        
        % Skip-one comparison (level 2)
        if length(group_data{1}) > 1 && length(group_data{3}) > 1
            level_idx = 3;
            [~, p13] = kstest2(group_data{1}, group_data{3});
            if p13 < 0.05
                plot([1, 3], [y_levels(level_idx), y_levels(level_idx)], 'k-', 'LineWidth', 2);
                text(2, y_levels(level_idx)*1.02, get_sig_marker(p13), ...
                    'HorizontalAlignment', 'center', 'FontSize', 16, 'FontWeight', 'bold');
            end
        end
        
        % Labels and formatting
        ylabel('vdFC Speed', 'FontSize', 22, 'FontWeight', 'bold');
        xlabel('Age Group', 'FontSize', 22, 'FontWeight', 'bold');
        title(sprintf('vdFC Speed by Age Group - Window: %s', string(current_window)), 'FontSize', 24, 'FontWeight', 'bold');
        set(gca, 'FontSize', 18, 'LineWidth', 1.5);
        xticks(1:3);
        xticklabels(group_names);
        xlim([0.5, 3.5]);
        ylim([min(all_data)*0.95, max(y_levels)*1.05]);
    end
    
    hold off;
    
    % Display the figure
    drawnow;
    pause(1);
end

fprintf('\n=== Analysis Complete ===\n');
fprintf('Figures displayed.\n');

%% Helper function for significance markers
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