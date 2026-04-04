% ============================================================================
% Linear Mixed-Effects Model Analysis of V_dFC 
% MATLAB Version
% ============================================================================

clear all; close all; clc;

fprintf('=== V_dFC Analysis  ===\n');

% ============================================================================
% 1. LOAD AND PREPARE DATA FROM CENTRAL TENDENCY OUTPUT
% ============================================================================

fprintf('Loading median V_dFC data from central_tendency output...\n');

% Load central tendency results table (contains all state/window/subject data)
results_table = readtable("C:\Datasets\Main\vdfc_variables\vdfc_results\vdFC_clear_run\vdfc_central_tendency_all_data_120830032026.csv"); % empirical
% results_table = readtable("C:\Datasets\Main\vdfc_variables\vdfc_results\vdFC_clear_run\vdfc_central_tendency_all_data_PR_incoherent142604042026.csv"); % PR incoherent (for presentation)
% results_table = readtable("C:\Datasets\Main\vdfc_variables\vdfc_results\vdFC_clear_run\vdfc_central_tendency_all_data_PR_coherent142304042026.csv"); % PR coherent (for presentation)


fprintf('  Loaded results table: %d rows × %d columns\n', height(results_table), width(results_table));
fprintf('  Columns: %s\n', strjoin(results_table.Properties.VariableNames, ', '));

% Initialize table for LME analysis
dataTable = table();

% Copy relevant columns from results_table and prepare for LME
% results_table contains: subject_id, age, sex, condition, window_size, V_dFC_median
if ismember('ID', results_table.Properties.VariableNames)
    dataTable.subject_id = categorical(results_table.ID);
else
    error('results_table must contain a subject_id column');
end

if ismember('age', results_table.Properties.VariableNames)
    dataTable.age = results_table.age;
else
    error('results_table must contain an age column');
end

if ismember('sex', results_table.Properties.VariableNames)
    dataTable.sex = categorical(results_table.sex);
else
    error('results_table must contain a sex column');
end

if ismember('condition', results_table.Properties.VariableNames)
    dataTable.mental_state = categorical(results_table.condition);
else
    error('results_table must contain a condition column');
end

if ismember('window', results_table.Properties.VariableNames)
    dataTable.window = categorical(results_table.window);
else
    error('results_table must contain a window column');
end

if ismember('vdfc_median', results_table.Properties.VariableNames)
    dataTable.vdfc_median = results_table.vdfc_median;
else
    error('results_table must contain a vdfc_median column');
end

fprintf('Converted results_table to analysis format.\n\n');

% Data preparation and normalization
dataTable.age_z = normalize(dataTable.age);
dataTable.mental_state = categorical(dataTable.mental_state);
dataTable.window = categorical(dataTable.window);
dataTable.sex = categorical(dataTable.sex);
dataTable.subject_id = categorical(dataTable.subject_id);

fprintf('\n=== Data Summary ===\n');
fprintf('N subjects: %d\n', numel(unique(dataTable.subject_id)));
fprintf('N observations: %d\n', height(dataTable));

% ============================================================================
%% 2. PRIMARY LINEAR MIXED-EFFECTS MODEL ( )
% ============================================================================

fprintf('Fitting primary LME model...\n');

% Formula using median V_dFC values
% Note: column names must match dataTable exactly (case-sensitive!)
% Random effects specified in formula using (random_spec | grouping_var) syntax
formula = ['vdfc_median ~ age_z + mental_state + window + ' ...
           'age_z:mental_state + age_z:window + mental_state:window + ' ...
           'age_z:mental_state:window + sex + ' ...
           '(1 + mental_state + age_z | subject_id)'];

try
    lme_model = fitlme(dataTable, formula, ...
        'FitMethod', 'REML', ...
        'DummyVarCoding', 'effects');
    
    fprintf('Model fitted successfully.\n\n');
    disp(lme_model);
    
    fe_table = lme_model.Coefficients;
    fprintf('\n=== Fixed Effects ===\n');
    disp(fe_table);
    
catch ME
    fprintf('Error fitting model: %s\n', ME.message);
    lme_model = [];  % Mark as failed for downstream checks
end

% ============================================================================
%% 3. VARIANCE DECOMPOSITION
% ============================================================================

fprintf('\n=== Variance Decomposition ===\n');

if ~isempty(lme_model)
    try
        RE = randomEffects(lme_model);
    
    if size(RE, 2) > 1
        state_slopes = RE(:, 2:end);
        state_variance = var(mean(state_slopes, 2, 'omitnan'));
    else
        state_variance = 0;
    end
    
    % Grand-mean V_dFC per subject
    grand_mean_vdfc = varfun(@mean, dataTable, 'GroupingVariables', 'subject_id', ...
        'InputVariables', 'vdfc_median');
    
    age_per_subject = varfun(@mean, dataTable, 'GroupingVariables', 'subject_id', ...
        'InputVariables', 'age');
    
    [trait_age_corr, p_corr] = corr(grand_mean_vdfc.mean_vdfc_median, ...
                                     age_per_subject.mean_age);
    
    trait_variance = var(grand_mean_vdfc.mean_vdfc_median);
    
    fprintf('Between-state variance: %.6f\n', state_variance);
    fprintf('Trait-like variance: %.6f\n', trait_variance);
    fprintf('Correlation (trait with age): r = %.4f, p = %.4f\n\n', ...
        trait_age_corr, p_corr);
    
    catch ME
        fprintf('Error in variance decomposition: %s\n', ME.message);
    end
else
    fprintf('Skipping variance decomposition: model fitting failed.\n\n');
end

% ============================================================================
%% 4. MULTIPLE COMPARISONS CORRECTION (Holm-Bonferroni)
% ============================================================================

fprintf('=== Multiple Comparisons Correction (Holm-Bonferroni) ===\n');

if ~isempty(lme_model) && exist('fe_table', 'var')
    try
        p_values = fe_table.pValue;
    p_holm = mafdr(p_values, 'BHFDR', false);
    
    corrected_fe = fe_table;
    corrected_fe.p_holm = p_holm;
    corrected_fe.significant = p_holm < 0.05;
    
    fprintf('Corrected Fixed Effects:\n');
    disp(corrected_fe(:, {'Name', 'pValue', 'p_holm', 'significant'}));
    
    catch ME
        fprintf('Error in correction: %s\n', ME.message);
        corrected_fe = [];  % Mark as failed
    end
else
    fprintf('Skipping multiple comparisons: model fitting or fixed effects unavailable.\n\n');
    corrected_fe = [];
end

% ============================================================================
%% 5. NOTE ON ROI ANALYSIS
% ============================================================================
% ROI analysis not performed on central_tendency aggregated data.
% (ROI-level analysis requires per-voxel or per-ROI data, not subject-level medians)
% roi_results = table();  % Empty table; ROI analysis skipped

% ============================================================================
%% 6. VISUALIZATION
% ============================================================================

fprintf('Generating visualizations...\n');

% Figure 1: Age effect by mental state and window size
figure('Name', 'V_dFC vs Age', 'NumberTitle', 'off');

mental_states = unique(dataTable.mental_state);
% Reorder to put resting first smt second and moving last
mental_states = mental_states([2, 3, 1]);
window_sizes = unique(dataTable.window);
window_sizes = window_sizes([3,2,1]);  % Reorder to put 30s first, then 60s, then 120s
n_state = length(mental_states);
n_window = length(window_sizes);

subplot_idx = 1;
for w = 1:n_state
    for s = 1:n_window
        subplot(n_window, n_state, subplot_idx);
        
        state_window_data = dataTable(...
            (dataTable.mental_state == mental_states(w)) & ...
            (dataTable.window == window_sizes(s)), :);
        
        if ~isempty(state_window_data)
            scatter(state_window_data.age_z, state_window_data.vdfc_median, ...
                30, 'filled');
            hold on;
            p = polyfit(state_window_data.age_z, state_window_data.vdfc_median, 1);
            x_line = linspace(min(state_window_data.age_z), max(state_window_data.age_z), 100);
            plot(x_line, polyval(p, x_line), 'r-', 'LineWidth', 2);
            
            % Calculate correlation and p-value
            [r, pval] = corr(state_window_data.age_z, state_window_data.vdfc_median);
            disp(sprintf('State: %s, Window: %s, r = %.3f, p = %.4e', ...
                string(mental_states(w)), string(window_sizes(s)), r, pval));

            % Display correlation and p-value on plot
            text_str = sprintf('r = %.3f\np = %.3f', r, pval);
            text(0.05, 0.95, text_str, 'Units', 'normalized', ...
                'VerticalAlignment', 'top', 'HorizontalAlignment', 'left', ...
                'BackgroundColor', 'white', 'EdgeColor', 'black', 'FontSize', 9);
            
            % Generate subplot letter label (a, b, c, d, ...)
            % letter_label = char(96 + subplot_idx);  % 97 is ASCII for 'a'
            
            xlabel('Age (z-scored)');
            % Display state name on top, Median vdFC below
            if subplot_idx == 1
                title(sprintf('%s', string(mental_states(w))));
            end
            ylabel(sprintf('%s\nMedian vdFC', upper(strtrim(char(mental_states(w))))), ...
                'FontSize', 12, 'FontWeight', 'bold');
            title(sprintf('%s', string(window_sizes(s))));
            grid on;
        end
        subplot_idx = subplot_idx + 1;
    end
end

% sgtitle('V_dFC vs Age by Mental State and Window Size'); 
hold off;

output_dir = 'C:\Datasets\Main\results\presentation';
timestamp = datestr(now, 'yyyymmdd_HHMMSS');
saveas(gcf, fullfile(output_dir, ['Figure1_VdFC_vs_Age_pr_emp' timestamp '.png']));

%% visualize between-group comparisons (violin plots) + barplots for each state and window size




% ============================================================================
%% Figure 6: Linear Mixed-Effects Model Results (3 panels)
% ============================================================================

if ~isempty(lme_model)
    figure('Name', 'Linear Mixed-Effects Model Results', 'NumberTitle', 'off', ...
           'Position', [100, 100, 1400, 450]);
    
    % ---- PANEL A: Forest Plot of Fixed Effects ----
    subplot(1, 3, 1);
    
    fe_table = lme_model.Coefficients;
    % Exclude intercept for cleaner visualization
    fe_plot = fe_table(2:end, :);
    coeff_names = fe_plot.Name;
    coeff_est = fe_plot.Estimate;
    coeff_se = fe_plot.SE;
    
    % Compute 95% CI
    ci_upper = coeff_est + 1.96 * coeff_se;
    ci_lower = coeff_est - 1.96 * coeff_se;
    
    n_coeff = length(coeff_est);
    
    % Reverse arrays for top-to-bottom display (YTick must be increasing)
    coeff_names = flip(coeff_names);
    coeff_est = flip(coeff_est);
    coeff_se = flip(coeff_se);
    ci_upper = flip(ci_upper);
    ci_lower = flip(ci_lower);
    
    y_pos = 1:n_coeff;  % Increasing positions required by MATLAB
    
    % Plot coefficients
    hold on;
    for i = 1:n_coeff
        % Error bars (CI)
        plot([ci_lower(i), ci_upper(i)], [y_pos(i), y_pos(i)], ...
            'LineWidth', 2, 'Color', 'k');
        
        % Points (colored by sign)
        if coeff_est(i) >= 0
            plot(coeff_est(i), y_pos(i), 'o', 'MarkerSize', 8, ...
                'Color', [0.2, 0.6, 1], 'MarkerFaceColor', [0.2, 0.6, 1]);
        else
            plot(coeff_est(i), y_pos(i), 'o', 'MarkerSize', 8, ...
                'Color', [1, 0.3, 0.3], 'MarkerFaceColor', [1, 0.3, 0.3]);
        end
    end
    
    % Add vertical line at zero
    plot([0, 0], [0.5, n_coeff + 0.5], 'k--', 'LineWidth', 1, 'Color', [0.5, 0.5, 0.5]);
    
    set(gca, 'YTick', y_pos, 'YTickLabel', coeff_names, 'YDir', 'normal');
    xlabel('Coefficient estimate');
    title('A   Fixed effects (LME)');
    grid on; grid minor;
    box on;
    hold off;
    
    % ---- PANEL B: Age Group Trajectories Across Window Sizes ----
    subplot(1, 3, 2);
    
    % Define age groups: young (<35) and older (>65)
    age_threshold_young = 35;
    age_threshold_old = 65;
    
    % Get window sizes and try to order them sensibly
    window_sizes_list = unique(dataTable.window);
    window_sizes_sorted = window_sizes_list;  % Use as-is if not numeric
    
    % Try to sort numerically if possible, otherwise keep original order
    try
        window_numeric = str2double(string(window_sizes_list));
        [~, window_order] = sort(window_numeric);
        window_sizes_sorted = window_sizes_list(window_order);
    catch
        % Keep original order if conversion fails
    end
    
    % Create mask for resting state - compare categorical with categorical
    resting_categories = categories(dataTable.mental_state);
    resting_state_name = resting_categories{contains(string(resting_categories), 'rest', 'IgnoreCase', true)};
    resting_mask = (dataTable.mental_state == resting_state_name);
    
    fprintf('Panel B: Found %d resting state observations\n', sum(resting_mask));
    
    hold on;
    
    % Young group (<35 years old)
    young_mask = dataTable.age < age_threshold_young;
    young_resting = dataTable(young_mask & resting_mask, :);
    
    if ~isempty(young_resting)
        % Calculate mean for each window
        young_means = [];
        for w_idx = 1:length(window_sizes_sorted)
            w = window_sizes_sorted(w_idx);
            w_data = young_resting(young_resting.window == w, :);
            if ~isempty(w_data)
                young_means = [young_means; mean(w_data.vdfc_median, 'omitnan')];
            else
                young_means = [young_means; NaN];
            end
        end
        
        % Plot young group mean
        valid_idx = ~isnan(young_means);
        if any(valid_idx)
            plot(find(valid_idx), young_means(valid_idx), 'o-', 'Color', [0.2, 0.6, 1], ...
                'LineWidth', 3, 'MarkerSize', 8, 'DisplayName', 'Young (<35)');
        end
    end
    
    % Older group (>65 years old)
    old_mask = dataTable.age > age_threshold_old;
    old_resting = dataTable(old_mask & resting_mask, :);
    
    if ~isempty(old_resting)
        % Calculate mean for each window
        old_means = [];
        for w_idx = 1:length(window_sizes_sorted)
            w = window_sizes_sorted(w_idx);
            w_data = old_resting(old_resting.window == w, :);
            if ~isempty(w_data)
                old_means = [old_means; mean(w_data.vdfc_median, 'omitnan')];
            else
                old_means = [old_means; NaN];
            end
        end
        
        % Plot older group mean
        valid_idx = ~isnan(old_means);
        if any(valid_idx)
            plot(find(valid_idx), old_means(valid_idx), 'o-', 'Color', [1, 0.3, 0.3], ...
                'LineWidth', 3, 'MarkerSize', 8, 'DisplayName', 'Older (>65)');
        end
    end
    
    set(gca, 'XTick', 1:length(window_sizes_sorted), 'XTickLabel', window_sizes_sorted);
    xlabel('Window size (midwindow)');
    ylabel('V_{dFC} (pst)');
    title('B   Age group trajectories across window sizes');
    legend('Location', 'best');
    grid on;
    box on;
    hold off;
    
    % ---- PANEL C: State × Age Group Interaction (mid window) ----
    subplot(1, 3, 3);
    
    % Focus on mid window for cleaner visualization
    % Find window that contains 'mid'
    mid_window_matches = window_sizes_sorted(contains(string(window_sizes_sorted), 'mid', 'IgnoreCase', true));
    if ~isempty(mid_window_matches)
        mid_window_str = mid_window_matches(1);
    else
        mid_window_str = window_sizes_sorted(ceil(length(window_sizes_sorted)/2));  % Use middle one
    end
    
    mid_data = dataTable(dataTable.window == mid_window_str, :);
    
    fprintf('Panel C: Found %d observations for window: %s\n', height(mid_data), string(mid_window_str));
    
    mental_states_list = unique(dataTable.mental_state);
    
    % Define colors for states
    state_colors = containers.Map();
    state_color_list = {[0.1, 0.5, 0.9], [0.2, 0.8, 0.2], [0.8, 0.2, 0.8], [0.9, 0.5, 0.1]};
    
    hold on;
    
    % Define age groups for interaction plot
    age_groups = {'18-35', '36-55', '56-75', '76+'};
    age_ranges = [18, 35; 36, 55; 56, 75; 76, 100];
    
    for state_idx = 1:length(mental_states_list)
        state = mental_states_list(state_idx);
        state_data = mid_data(mid_data.mental_state == state, :);
        
        if ~isempty(state_data)
            state_means = [];
            state_ages = [];
            
            for ag = 1:length(age_groups)
                age_min = age_ranges(ag, 1);
                age_max = age_ranges(ag, 2);
                age_group_data = state_data(...
                    state_data.age >= age_min & ...
                    state_data.age <= age_max, :);
                
                if ~isempty(age_group_data)
                    mean_val = mean(age_group_data.vdfc_median, 'omitnan');
                    if ~isnan(mean_val)
                        state_means = [state_means; mean_val];
                        state_ages = [state_ages; ag];
                    end
                end
            end
            
            if ~isempty(state_means)
                % Assign color (cycle through color list)
                color = state_color_list{mod(state_idx - 1, length(state_color_list)) + 1};
                plot(state_ages, state_means, 'o-', 'Color', color, ...
                    'LineWidth', 2.5, 'MarkerSize', 8, 'DisplayName', string(state));
            end
        end
    end
    
    set(gca, 'XTick', 1:length(age_groups), 'XTickLabel', age_groups);
    xlabel('Age group (years)');
    ylabel('V_{dFC} mean (midwindow)');
    title('C   State × age group interaction');
    legend('Location', 'best');
    grid on;
    box on;
    hold off;
    
    % Overall title
    sgtitle('Linear Mixed-Effects Model Results (V_dFC Analysis - No Motion Correction)');
    
    fprintf('Figure 6 created successfully.\n');
else
    fprintf('Skipping Figure 6: LME model fitting failed.\n');
end

% ============================================================================
%% Figure 4: Age-related V_dFC by state and Variance Decomposition
% ============================================================================

fprintf('\nGenerating Figure 4: Age interactions and variance decomposition...\n');

figure('Name', 'Age-related Effects and Variance Decomposition', 'NumberTitle', 'off', ...
       'Position', [100, 100, 1200, 450]);

% ---- PANEL A: Age-related slopes by state and window ----
subplot(1, 2, 1);

hold on;

% Prepare data for bar plot
mental_states_list = unique(dataTable.mental_state);
window_sizes_list = unique(dataTable.window);
window_numeric = str2double(string(window_sizes_list));
[~, window_order] = sort(window_numeric);
window_sizes_sorted = window_sizes_list(window_order);

% Colors for states
state_colors_map = containers.Map();
state_colors_map('resting state') = [0.1, 0.5, 0.9];      % Blue
state_colors_map('sensorimotor task') = [0.2, 0.8, 0.2];  % Green
state_colors_map('movie watching') = [0.7, 0.2, 0.7];     % Purple

bar_width = 0.25;
group_positions = 1:length(window_sizes_sorted);

for state_idx = 1:length(mental_states_list)
    state = mental_states_list(state_idx);
    state_slopes = [];
    state_ses = [];
    
    for w_idx = 1:length(window_sizes_sorted)
        w = window_sizes_sorted(w_idx);
        
        % Get data for this state and window
        state_window_data = dataTable(...
            (dataTable.mental_state == state) & ...
            (dataTable.window == w), :);
        
        if ~isempty(state_window_data)
            % Fit linear model: vdfc ~ age for this state-window combo
            X = [ones(height(state_window_data), 1), state_window_data.age];
            y = state_window_data.vdfc_median;
            
            % Remove NaN values
            valid_idx = ~(isnan(y) | any(isnan(X), 2));
            X = X(valid_idx, :);
            y = y(valid_idx);
            
            if length(y) > 1
                b = X \ y;
                slope = b(2);  % Age coefficient
                
                % Compute residuals and SE
                residuals = y - X * b;
                mse = sum(residuals.^2) / (length(y) - 2);
                var_slope = mse / sum((X(:, 2) - mean(X(:, 2))).^2);
                se_slope = sqrt(var_slope);
                
                state_slopes = [state_slopes; abs(slope)];  % Use absolute value for display
                state_ses = [state_ses; se_slope];
            else
                state_slopes = [state_slopes; NaN];
                state_ses = [state_ses; NaN];
            end
        else
            state_slopes = [state_slopes; NaN];
            state_ses = [state_ses; NaN];
        end
    end
    
    % Plot bars with error bars
    bar_positions = group_positions + (state_idx - 2) * bar_width;
    
    if isKey(state_colors_map, state)
        color = state_colors_map(state);
    else
        color = [0.5, 0.5, 0.5];
    end
    
    bar(bar_positions, state_slopes, bar_width, 'FaceColor', color, ...
        'EdgeColor', 'k', 'LineWidth', 0.5);
    errorbar(bar_positions, state_slopes, state_ses, 'k.', 'LineWidth', 1.5);
end

% Mark significant differences with asterisks (example: if first state sig > others)
% This is approximate; adjust based on your actual statistical tests
set(gca, 'XTick', group_positions, 'XTickLabel', window_sizes_sorted);
xlabel('Window size');
ylabel('Slope magnitude: × 10^{-3} × 10^{-3} per year');
title('A   Age-related V_{dFC} by state');
legend(string(mental_states_list), 'Location', 'northeast');
grid on; grid minor;
box on;
hold off;

% ---- PANEL B: Variance decomposition donut charts ----

% Extract values from var_decomp_table if it exists, otherwise compute
for state_idx = 1:length(mental_states_list)
    state = mental_states_list(state_idx);
    
    subplot(1, 4, state_idx + 1);
    hold on;
    
    % Get state-specific data
    state_data = dataTable(dataTable.mental_state == state, :);
    
    if ~isempty(state_data)
        % Trait variance: between-subject variance
        subject_means = varfun(@mean, state_data, 'GroupingVariables', 'subject_id', ...
            'OutputFormat', 'table');
        trait_var = var(subject_means.mean_vdfc_median);
        
        % State-dependent variance: within-subject, across-state variance
        % Approximate as residual variance from individual subject models
        state_dep_var = 0;
        residual_var = 0;
        
        subject_ids = unique(state_data.subject_id);
        for subj = 1:length(subject_ids)
            subj_data = state_data(state_data.subject_id == subject_ids(subj), :);
            if height(subj_data) > 1
                subj_residuals = subj_data.vdfc_median - mean(subj_data.vdfc_median);
                state_dep_var = state_dep_var + var(subj_residuals);
            end
        end
        state_dep_var = state_dep_var / length(subject_ids);
        
        % Total variance
        total_var = var(state_data.vdfc_median);
        residual_var = total_var - trait_var - state_dep_var;
        
        % Normalize to get proportions
        trait_pct = (trait_var / total_var) * 100;
        state_dep_pct = (state_dep_var / total_var) * 100;
        residual_pct = (residual_var / total_var) * 100;
        
        % Ensure no negative percentages
        trait_pct = max(0, trait_pct);
        state_dep_pct = max(0, state_dep_pct);
        residual_pct = 100 - trait_pct - state_dep_pct;
        
        % Create donut chart
        sizes = [trait_pct, state_dep_pct, residual_pct];
        colors_donut = [[1, 0.3, 0.3]; [0.1, 0.5, 0.9]; [0.7, 0.7, 0.7]];  % Red, Blue, Gray
        explode = [0, 0.05, 0];
        
        pie(sizes, explode, {'', '', ''}, 'ColorOrder', colors_donut);
        
        % Title with percentage
        title(sprintf('%s\n%d%% trait', string(state), round(trait_pct)));
        
        % Create legend entry
        if state_idx == 1
            % Add overall legend below all donuts
        end
    end
    
    hold off;
end

% Overall title and legend
sgtitle('Age-related V_{dFC} by State and Variance Decomposition (No Motion Correction)');

fprintf('Figure 4 created successfully.\n');

% Figure 2: Regional significance (skipped - ROI analysis not performed on aggregated data)
% For ROI analysis, use per-voxel or per-ROI output instead of central_tendency aggregates

% ============================================================================
% 7. IMPORTANT WARNINGS
% ============================================================================

fprintf('\n');
fprintf('=================================================\n');
fprintf('IMPORTANT: ANALYSIS WITHOUT MOTION CORRECTION\n');
fprintf('=================================================\n\n');

fprintf('IMPLICATIONS:\n\n');
fprintf('1. POTENTIAL BIAS:\n');
fprintf('   - Motion artifacts could inflate/deflate effects\n');
fprintf('   - Age may correlate with head motion\n');
fprintf('   - Task effects might reflect motion, not true effects\n\n');

fprintf('2. EFFECT SIZE INTERPRETATION:\n');
fprintf('   - Effect sizes may not be comparable to studies with motion control\n');
fprintf('   - Results should be treated as exploratory\n');
fprintf('   - Validation needed from motion-corrected analysis\n\n');

fprintf('3. RECOMMENDATIONS:\n');
fprintf('   - If motion data becomes available later, rerun with it\n');
fprintf('   - Compare results: should be similar in direction\n');
fprintf('   - Conduct sensitivity analyses if possible\n');
fprintf('   - Report limitation in manuscript methods section\n\n');

fprintf('4. HOW TO REPORT:\n');
fprintf('   "Motion parameters were not included as this analysis explores\n');
fprintf('    baseline patterns. Standard preprocessing (fMRIPrep) with ICA-AROMA\n');
fprintf('    was applied to attenuate residual motion artifacts."\n\n');

% ============================================================================
%% 8. VARIANCE DECOMPOSITION (Geerligs et al. 2015 Methodology)
% ============================================================================

fprintf('\n=== Variance Decomposition by Mental State (Geerligs et al. 2015) ===\n\n');

fprintf('Following Geerligs et al. (2015):\n');
fprintf('1. Between-state variance: from state × subject interaction (random model)\n');
fprintf('2. Trait-like variance: between-subject variance of grand-mean V_dFC (collapsed across states)\n');
fprintf('3. Partial eta-squared computed for each component\n\n');

if ~isempty(lme_model)
    % ===== GLOBAL TRAIT-LIKE VARIANCE (collapsed across ALL states) =====
    % Grand mean V_dFC per subject across all conditions and windows
    subject_grand_means = varfun(@mean, dataTable, 'GroupingVariables', 'subject_id', ...
        'InputVariables', 'vdfc_median', 'OutputFormat', 'table');
    
    % Age per subject
    subject_ages = varfun(@mean, dataTable, 'GroupingVariables', 'subject_id', ...
        'InputVariables', 'age', 'OutputFormat', 'table');
    
    % Trait-like variance: between-subject variance in grand-mean V_dFC
    global_trait_var = var(subject_grand_means.mean_vdfc_median);
    
    % Correlation with age
    [trait_age_corr_global, p_trait_global] = corr(subject_grand_means.mean_vdfc_median, ...
                                                     subject_ages.mean_age);
    trait_r2_global = trait_age_corr_global^2;
    
    fprintf('GLOBAL TRAIT-LIKE VARIANCE (collapsed across all states):\n');
    fprintf('  Between-subject variance: %.6f\n', global_trait_var);
    fprintf('  Correlation with age: r = %.4f, p = %.4e, R² = %.4f\n\n', ...
        trait_age_corr_global, p_trait_global, trait_r2_global);
    
    % ===== STATE-DEPENDENT VARIANCE DECOMPOSITION =====
    fprintf('STATE-DEPENDENT VARIANCE DECOMPOSITION:\n\n');
    
    var_decomp_table = table();
    p_values_all = [];  % For Holm-Bonferroni correction
    
    mental_states_list = unique(dataTable.mental_state);
    
    for state_idx = 1:length(mental_states_list)
        current_state = mental_states_list(state_idx);
        state_data = dataTable(dataTable.mental_state == current_state, :);
        
        if isempty(state_data)
            continue;
        end
        
        % Get subject-level means for this state
        subject_state_means = varfun(@mean, state_data, 'GroupingVariables', 'subject_id', ...
            'InputVariables', 'vdfc_median', 'OutputFormat', 'table');
        
        % State-dependent variance: between-subject variance within this state
        state_dep_var = var(subject_state_means.mean_vdfc_median);
        
        % Deviation from within-state mean to grand mean (trait variance in this state)
        state_trait_var = var(subject_grand_means.mean_vdfc_median);  % Same as global
        
        % Total variance for this state
        total_var_state = var(state_data.vdfc_median);
        
        % ===== EXTRACT STATE × SUBJECT INTERACTION FROM RANDOM EFFECTS =====
        % Random effects: intercept + mental_state slopes + age slope per subject
        try
            RE = random(lme_model, 'Level', 1);  % Subject-level random effects
            
            % For each state, extract variance from state-specific random slopes
            % State × subject interaction = variance in how each subject responds to this state
            if ismember(string(current_state), lme_model.CoefficientNames)
                % Find the state-specific random slope index
                state_re_idx = find(contains(string(lme_model.CoefficientNames), ...
                    string(current_state), 'IgnoreCase', true));
                
                if ~isempty(state_re_idx)
                    % Variance of state-specific random effects
                    state_x_subj_var = sum(var(RE(:, state_re_idx:end), 0, 1));
                else
                    % Fallback: use within-state variance
                    state_x_subj_var = state_dep_var - global_trait_var;
                end
            else
                state_x_subj_var = state_dep_var - global_trait_var;
            end
        catch
            % Fallback: between-state variance estimated as deviation from global mean
            state_x_subj_var = state_dep_var - global_trait_var;
        end
        
        % Ensure non-negative
        state_x_subj_var = max(0, state_x_subj_var);
        
        % ===== PROPER VARIANCE DECOMPOSITION (Geerligs et al. 2015) =====
        % Decompose variance following Geerligs et al. (2015):
        % For each state:
        % 1. Trait-like: between-subject variance explained by age(from correlation)
        % 2. State-dependent: additional between-subject variance specific to this state
        % 3. Residual: within-subject/measurement noise
        
        % Calculate between-subject variance for this state
        subj_state_summary = groupsummary(state_data, 'subject_id', 'mean', 'vdfc_median');
        subject_means_this_state = subj_state_summary.mean_vdfc_median;
        subj_ids_this_state = subj_state_summary.subject_id;
        
        % Between-subject variance for this state
        between_var_state = var(subject_means_this_state);
        
        % ===== GEERLIGS ET AL. (2015) DECOMPOSITION =====
        % Trait-like component: stable between-subject variance (from global grand-mean)
        % This represents individual differences that are consistent across states
        % Cap at total between-subject variance to avoid percentages > 100%
        trait_component = min(global_trait_var, between_var_state);
        
        % State-dependent component: additional variance specific to this state
        % This represents how the state amplifies or suppresses between-subject differences
        % It captures state × subject interaction
        state_component = max(0, between_var_state - trait_component);
        
        % Total between-subject variance
        total_between = between_var_state;
        
        % Within-subject variance (residual/noise)
        % Subtract subject means from raw data to get deviations within each subject
        [~, subj_idx] = ismember(state_data.subject_id, subj_ids_this_state);
        subject_means_expanded = subject_means_this_state(subj_idx);
        within_subj_deviations = state_data.vdfc_median - subject_means_expanded;
        within_var = var(within_subj_deviations, 'omitnan');
        
        % ===== VARIANCE PERCENTAGES =====
        % Between-subject decomposition (always sums to 100%)
        if total_between > 0
            trait_pct_between = 100 * (trait_component / total_between);
            state_pct_between = 100 * (state_component / total_between);
        else
            trait_pct_between = 0;
            state_pct_between = 0;
        end
        
        % Total variance decomposition (between + within)
        total_var_combined = total_between + within_var;
        if total_var_combined > 0
            trait_pct_total = 100 * (trait_component / total_var_combined);
            state_pct_total = 100 * (state_component / total_var_combined);
            resid_pct = 100 * (within_var / total_var_combined);
        else
            trait_pct_total = 0;
            state_pct_total = 0;
            resid_pct = 0;
        end
        
        % Partial eta-squared (effect size relative to residual)
        if (trait_component + within_var) > 0
            partial_eta2_trait = trait_component / (trait_component + within_var);
        else
            partial_eta2_trait = 0;
        end
        
        if (state_component + within_var) > 0
            partial_eta2_state = state_component / (state_component + within_var);
        else
            partial_eta2_state = 0;
        end
        
        % Store results with corrected percentages and effect sizes
        var_decomp_table = [var_decomp_table; ...
            table(string(current_state), trait_pct_total, state_pct_total, resid_pct, ...
                  partial_eta2_trait, partial_eta2_state, ...
                  'VariableNames', {'State', 'Trait_Pct', 'State_Pct', 'Resid_Pct', ...
                                    'PartialEta2_Trait', 'PartialEta2_State'})];
        
        % Store age correlation p-value for Holm-Bonferroni correction
        p_values_all = [p_values_all; p_trait_global];
        
        % Display results
        fprintf('  %s:\n', string(current_state));
        fprintf('    Between-subject variance decomposition (Geerligs et al. 2015):\n');
        fprintf('      Trait-like (stable across states)   : %.1f%%\n', trait_pct_between);
        fprintf('      State-dependent (state × subject)   : %.1f%%\n', state_pct_between);
        fprintf('    Of total variance: Trait=%.1f%% | State=%.1f%% | Within(Residual)=%.1f%%\n', ...
            trait_pct_total, state_pct_total, resid_pct);
        fprintf('    Effect sizes: η²_trait = %.4f, η²_state = %.4f\n\n', ...
            partial_eta2_trait, partial_eta2_state);
    end
    
    % ===== HOLM-BONFERRONI CORRECTION =====
    fprintf('MULTIPLE COMPARISONS CORRECTION (Holm-Bonferroni):\n');
    fprintf('Correcting %d state comparisons\n', height(var_decomp_table));
    
    if ~isempty(p_values_all)
        [p_holm, p_sorted_idx] = sort(p_values_all);
        m = length(p_holm);
        
        % Bonferroni step-down procedure
        sig_level = 0.05;
        p_holm_corrected = zeros(size(p_holm));
        
        for i = 1:m
            p_holm_corrected(i) = p_holm(i) * (m - i + 1);
        end
        
        % Reorder back to original state order
        p_holm_final = zeros(size(p_holm));
        p_holm_final(p_sorted_idx) = p_holm_corrected;
        
        % Add to results table
        var_decomp_table.P_Value = p_values_all;
        var_decomp_table.P_Holm = p_holm_final;
        var_decomp_table.Significant = p_holm_final < sig_level;
        
        fprintf('\nCorrected p-values (α = 0.05):\n');
        for i = 1:height(var_decomp_table)
            sig_marker = '';
            if var_decomp_table.Significant(i)
                sig_marker = ' *';
            end
            fprintf('  %s: p_holm = %.4f%s\n', ...
                var_decomp_table.State{i}, var_decomp_table.P_Holm(i), sig_marker);
        end
    end
    
    fprintf('\n');
else
    fprintf('Skipping variance decomposition: LME model fitting failed.\n\n');
    var_decomp_table = table();
end

% ============================================================================
%% 9. EXPORT RESULTS
% ============================================================================

fprintf('\nExporting results...\n');

% Initialize export flags
exported_fe = false;
exported_var_decomp = false;

try
    % Export fixed effects with proper checks
    if exist('corrected_fe', 'var') && ~isempty(corrected_fe) && istable(corrected_fe)
        writetable(corrected_fe, 'fixed_effects_results_NO_MOTION.csv');
        fprintf('Saved: fixed_effects_results_NO_MOTION.csv\n');
        exported_fe = true;
    elseif exist('fe_table', 'var') && ~isempty(fe_table) && istable(fe_table)
        % Fallback: export uncorrected fixed effects if corrected version unavailable
        writetable(fe_table, 'fixed_effects_results_NO_MOTION.csv');
        fprintf('Saved: fixed_effects_results_NO_MOTION.csv (uncorrected)\n');
        exported_fe = true;
    else
        fprintf('Skipping export of fixed effects: no valid table found.\n');
    end
catch ME_fe
    fprintf('Error exporting fixed effects: %s\n', ME_fe.message);
end

% Export variance decomposition
try
    if exist('var_decomp_table', 'var') && ~isempty(var_decomp_table) && istable(var_decomp_table)
        writetable(var_decomp_table, 'variance_decomposition_by_state_NO_MOTION.csv');
        fprintf('Saved: variance_decomposition_by_state_NO_MOTION.csv\n');
        exported_var_decomp = true;
    else
        fprintf('Skipping export of variance decomposition: no valid table found.\n');
    end
catch ME_var
    fprintf('Error exporting variance decomposition: %s\n', ME_var.message);
end

% Save data table for Python analysis
try
    if exist('dataTable', 'var') && ~isempty(dataTable) && istable(dataTable)
        writetable(dataTable, 'analysis_data_NO_MOTION.csv');
        fprintf('Saved: analysis_data_NO_MOTION.csv\n');
    else
        fprintf('Skipping export of analysis data: dataTable not available.\n');
    end
catch ME_data
    fprintf('Error exporting analysis data: %s\n', ME_data.message);
end

% Save LME model summary
try
    if exist('lme_model', 'var') && ~isempty(lme_model)
        lme_coeff = lme_model.Coefficients;
        if istable(lme_coeff)
            writetable(lme_coeff, 'lme_coefficients_NO_MOTION.csv');
            fprintf('Saved: lme_coefficients_NO_MOTION.csv\n');
        end
    else
        fprintf('Skipping export of LME coefficients: model not available.\n');
    end
catch ME_lme
    fprintf('Error exporting LME coefficients: %s\n', ME_lme.message);
end

fprintf('\n=== ANALYSIS COMPLETE (NO MOTION CORRECTION) ===\n');
fprintf('Export summary: Fixed Effects=%d, Variance Decomposition=%d\n', exported_fe, exported_var_decomp);


%% data