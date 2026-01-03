%% Modern approach with boxchart
% young_mask = age >= 18 & age <= 27;
% middle_mask = age >= 46 & age <= 55;
% old_mask = age >= 75 & age <= 84;
% young_mask = age >= 18 & age <= 35;
% middle_mask = age >= 36 & age <= 50;
% old_mask = age >= 51 & age <= 65;
% very_old_mask = age >= 66;
% age groups three groups
% young_mask = age >= 18 & age <= 44;
% middle_mask = age >= 45 & age <= 65;
% old_mask = age >= 66 & age <= 88;
% group_names = {'Age: 18-35', 'Age35-50)', 'Old (51-65)', 'Elderly (66-88)'}; % names
group_names = {'Young Adults (18-35)', 'Middle Elderly (36-50)', 'Middle Late (51-65)', 'Older Adults (66-88)'};
% group_names = {'Young (18-44)', 'Middle (45-65)', 'Old (65-88)'};
% group_names = {'Young (18-27)', 'Middle (46-55)', 'Old (75-84)'}; % names
group_masks = {young_mask, middle_mask, old_mask, very_old_mask}; % masks to itterate over

% Define task names and data
% task_names = {'Rest', 'Movie', 'SMT'}; % tasks
task_names = {'Rest', 'Movie'};
task_data = {median_speed_rest, median_speed_movie}; % task data

% age variable is saved as age
age = movie_raw.movie_sorted(:,3); % age column
% convert age to numeric
age = cell2mat(age);

figure;

% Prepare data
all_speeds = [];
task_labels = {};
group_labels = {};

for task = 1:2
    for group = 1:4
        current_speeds = task_data{task}(group_masks{group});
        all_speeds = [all_speeds; current_speeds(:)];
        task_labels = [task_labels; repmat(task_names(task), length(current_speeds), 1)];
        group_labels = [group_labels; repmat(group_names(group), length(current_speeds), 1)];
    end
end

% Convert to categorical with specified order
task_labels_cat = categorical(task_labels, task_names, task_names);
group_labels_cat = categorical(group_labels, group_names, group_names);


% Create grouped box chart
boxchart(task_labels_cat, all_speeds, 'GroupByColor', group_labels_cat);
ylabel('Median dFC Speed', 'FontSize', 27, 'FontWeight', 'bold');
% title('vdFC Distribution', 'FontSize', 32);
legend('Location', 'southeast', 'FontSize', 20, 'FontWeight', 'bold');
grid on;

% Increase axis tick font size
set(gca, 'FontSize', 30);
% Increase box line width
h = findobj(gca, 'Type', 'BoxChart');
set(h, 'LineWidth', 2);
% Save
% saveas(gcf, fullfile(output_dir, 'boxplot_vdfc_by_task_and_age.png'));
% saveas(gcf, fullfile(output_dir, 'boxplot_vdfc_by_task_and_age.fig'));


hold on;

% Define x-positions for each group within each task
task_positions = [1, 2];  % Position of each task on x-axis
group_offsets = [-0.3, -0.1, 0.1, 0.3];  % Offset for young, middle, old within each task

% Store p-values
fprintf('\n=== T-Test Results (Two-Sample) ===\n');
fprintf('%-10s %-20s %-10s %-10s\n', 'Task', 'Comparison', 'p-value', 'Sig');
fprintf('%s\n', repmat('-', 1, 60));

for task = 1:2
    % Get data for each group in this task
    young_data = task_data{task}(group_masks{1});
    middle_data = task_data{task}(group_masks{2});
    old_data = task_data{task}(group_masks{3});
    very_old_data = task_data{task}(group_masks{4});
    
    % Calculate max height for positioning significance markers
    max_height = max([young_data(:); middle_data(:); old_data(:); very_old_data(:)]);
    
    % Pairwise comparisons: Young vs Middle, Middle vs Old, Young vs Old
    comparisons = {
        {young_data, middle_data, 'Young vs Middle', [1, 2]},
        {middle_data, old_data, 'Middle vs Old', [2, 3]},
        {young_data, old_data, 'Young vs Old', [1, 3]},
        {old_data, very_old_data, 'Old vs Elderly', [3, 4]},
        {middle_data, very_old_data, 'Middle vs Elderly', [2, 4]},
        {young_data, very_old_data, 'Young vs Elderly', [1, 4]}
    };
    
    for comp_idx = 1:length(comparisons)
        data1 = comparisons{comp_idx}{1};
        data2 = comparisons{comp_idx}{2};
        comp_name = comparisons{comp_idx}{3};
        groups_compared = comparisons{comp_idx}{4};
        
        % Perform kolmogorov-smirnov test
        [h, p] = kstest2(data1, data2);
        
        % Determine significance level
        if p < 0.001
            sig_marker = '***';
        elseif p < 0.01
            sig_marker = '**';
        elseif p < 0.05
            sig_marker = '*';
        else
            sig_marker = 'ns';
        end
        
        % Print results
        fprintf('%-10s %-20s %-10.4f %-10s\n', task_names{task}, comp_name, p, sig_marker);
        
        % Add significance markers to plot (only if significant)
        if p < 0.05
            % Calculate x positions for the two groups being compared
            x1 = task_positions(task) + group_offsets(groups_compared(1));
            x2 = task_positions(task) + group_offsets(groups_compared(2));
            
            % Y position for the bracket (closer to boxes, stagger multiple comparisons)
            y_offset = max_height + (comp_idx - 1) * 0.001;
            
            % Draw horizontal line connecting the two groups
            plot([x1, x2], [y_offset, y_offset], 'k-', 'LineWidth', 2.5, 'HandleVisibility', 'off');
            
            % Add significance marker text
            text((x1 + x2) / 2, y_offset + 0.0001, sig_marker, ...
                'HorizontalAlignment', 'center', 'FontSize', 17, 'FontWeight', 'bold');
        end
    end
    
    fprintf('\n');
end

ks_info = sprintf('*, **, *** → Significance level\nin Kolmogorov-Smirnov(KS) test');

% Add textbox at southwest position
annotation('textbox', [0.15, 0.15, 0.2, 0.1], ...
    'String', ks_info, ...
    'FontSize', 22, ...
    'FontWeight', 'bold', ...
    'BackgroundColor', 'white', ...
    'EdgeColor', 'black', ...
    'LineWidth', 1.5, ...
    'FitBoxToText', 'on', ...
    'VerticalAlignment', 'middle', ...
    'HorizontalAlignment', 'left');


hold off;

%% export statistics to text file
stats_file = fullfile(output_dir, 'vdfc_speed_stats.txt');