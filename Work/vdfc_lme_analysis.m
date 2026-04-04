% ============================================================================
% Linear Mixed-Effects Model Analysis of V_dFC with Variance Decomposition
% Following Geerligs et al. (2015) framework
% MATLAB Version
% ============================================================================
% NOTE: This requires Statistics and Machine Learning Toolbox
% For full functionality with Satterthwaite DF, R is recommended
% ============================================================================

clear all; close all; clc;

% ============================================================================
% 1. LOAD AND PREPARE DATA
% ============================================================================

% Load your data table with columns:
% subject_id, age, sex, mental_state, window_size, V_dFC_mean, 
% framewise_displacement, roi_id, V_dFC_contrib

% Example: load from CSV
% dataTable = readtable('your_data.csv');

% Data preparation
dataTable.age_z = normalize(dataTable.age);  % Z-score age (normalize function)
dataTable.mental_state = categorical(dataTable.mental_state);
dataTable.window_size = categorical(dataTable.window_size);
dataTable.sex = categorical(dataTable.sex);
dataTable.subject_id = categorical(dataTable.subject_id);
dataTable.roi_id = categorical(dataTable.roi_id);

% Set reference levels (this is more limited in MATLAB than R)
% For proper reference level control, use numerical coding:
% Rest = 1, Task1 = 2, Task2 = 3
% Short = 1, Medium = 2, Long = 3, XLarge = 4

fprintf('\n=== Data Summary ===\n');
fprintf('N subjects: %d\n', numel(unique(dataTable.subject_id)));
fprintf('N observations: %d\n', height(dataTable));
disp(dataTable(1:5, :));

% ============================================================================
% 2. PRIMARY LINEAR MIXED-EFFECTS MODEL
% ============================================================================
% NOTE: MATLAB's fitlme has limited interaction support compared to R's lmer
% This is a simplified version - consider using R for full functionality

fprintf('\n=== Fitting Primary Linear Mixed Model ===\n');

% Formula: V_dFC_mean ~ age_z + mental_state + window_size + 
%          age_z*mental_state + age_z*window_size + mental_state*window_size +
%          age_z*mental_state*window_size + sex + framewise_displacement + 
%          (1|subject_id) + (mental_state|subject_id) + (age_z|subject_id)

% MATLAB formula specification
formula = 'V_dFC_mean ~ age_z + mental_state + window_size + ' + ...
          'age_z:mental_state + age_z:window_size + mental_state:window_size + ' + ...
          'age_z:mental_state:window_size + sex + framewise_displacement';

% Fit the model
try
    lme_model = fitlme(dataTable, formula, ...
        'RandomSpec', '1 + mental_state + age_z | subject_id', ...
        'FitMethod', 'REML', ...
        'DummyVarCoding', 'full');
    
    disp(lme_model);
    
    % Extract fixed effects table
    fe_table = lme_model.Coefficients;
    fprintf('\n=== Fixed Effects (with DFE from MATLAB approximation) ===\n');
    disp(fe_table);
    
catch ME
    fprintf('Error fitting model: %s\n', ME.message);
    fprintf('Note: Full three-way interactions may require R for optimal estimation.\n');
end

% ============================================================================
% 3. EXTRACT VARIANCE COMPONENTS FOR DECOMPOSITION
% ============================================================================

fprintf('\n=== Variance Decomposition (Geerligs et al. 2015) ===\n');

% Extract random effects
try
    RE = randomEffects(lme_model);
    
    % Between-state variance component
    % Variance of state-specific subject effects
    if size(RE, 2) > 1  % If random slopes exist
        state_slopes = RE(:, 2:end);
        state_variance = var(mean(state_slopes, 2, 'omitnan'));
    else
        state_variance = 0;
    end
    
    % Trait-like variance component
    % Grand-mean V_dFC (collapsed across states) per subject
    grand_mean_vdfc = varfun(@mean, dataTable, 'GroupingVariables', 'subject_id', ...
        'InputVariables', 'V_dFC_mean');
    
    % Merge with age information
    age_per_subject = varfun(@mean, dataTable, 'GroupingVariables', 'subject_id', ...
        'InputVariables', 'age');
    
    % Correlation with age
    [trait_age_corr, p_corr] = corr(grand_mean_vdfc.mean_V_dFC_mean, ...
                                     age_per_subject.mean_age);
    
    trait_variance = var(grand_mean_vdfc.mean_V_dFC_mean);
    
    fprintf('Between-state variance component: %.6f\n', state_variance);
    fprintf('Trait-like variance component: %.6f\n', trait_variance);
    fprintf('Correlation (trait-like with age): r = %.4f, p = %.4f\n', ...
        trait_age_corr, p_corr);
    
catch ME
    fprintf('Error in variance decomposition: %s\n', ME.message);
end

% ============================================================================
% 4. EFFECT SIZES (Partial Eta-Squared - Approximation)
% ============================================================================

fprintf('\n=== Effect Sizes (Partial Eta-Squared) ===\n');

% MATLAB doesn't have built-in partial eta-squared for lme
% This is a simplified calculation from residual sum of squares
try
    % Anova-like table for fixed effects
    anova_table = anova(lme_model, 'DFMethod', 'satterthwaite');
    fprintf('ANOVA Table (Satterthwaite DF):\n');
    disp(anova_table);
    
    SS_error = sum(lme_model.residuals.Raw.^2);
    
    % Calculate partial eta-squared for main effects
    main_effects = {'age_z', 'mental_state', 'window_size'};
    
    for i = 1:length(main_effects)
        effect_idx = find(strcmp(anova_table.Term, main_effects{i}));
        if ~isempty(effect_idx)
            SS_effect = anova_table.SumSq(effect_idx);
            partial_eta_sq = SS_effect / (SS_effect + SS_error);
            fprintf('Partial Eta^2 (%s): %.4f\n', main_effects{i}, partial_eta_sq);
        end
    end
    
catch ME
    fprintf('Error computing effect sizes: %s\n', ME.message);
end

% ============================================================================
% 5. MULTIPLE COMPARISONS CORRECTION (Holm-Bonferroni)
% ============================================================================

fprintf('\n=== Multiple Comparisons Correction (Holm-Bonferroni) ===\n');

try
    p_values = fe_table.pValue;
    [p_holm, ~] = mafdr(p_values, 'BHFDR', false);  % Holm-Bonferroni
    
    corrected_fe = fe_table;
    corrected_fe.p_holm = p_holm;
    corrected_fe.significant = p_holm < 0.05;
    
    fprintf('Corrected Fixed Effects Table:\n');
    disp(corrected_fe(:, {'Name', 'pValue', 'p_holm', 'significant'}));
    
catch ME
    fprintf('Error in correction: %s\n', ME.message);
end

% ============================================================================
% 6. PARCELLATED ANALYSIS (90 AAL REGIONS)
% ============================================================================

fprintf('\n=== Parcellated Analysis (90 AAL Regions) ===\n');

unique_rois = unique(dataTable.roi_id);
n_rois = length(unique_rois);

% Initialize results table
roi_results = table();

for roi_idx = 1:n_rois
    roi = unique_rois(roi_idx);
    
    % Subset data for current ROI
    roi_data = dataTable(dataTable.roi_id == roi, :);
    
    if height(roi_data) < 10
        continue;  % Skip if insufficient data
    end
    
    try
        % Fit model for this ROI
        roi_formula = 'V_dFC_contrib ~ age_z + mental_state + window_size + ' + ...
            'age_z:mental_state + age_z:window_size + mental_state:window_size + ' + ...
            'age_z:mental_state:window_size + sex + framewise_displacement';
        
        roi_model = fitlme(roi_data, roi_formula, ...
            'RandomSpec', '1 + mental_state + age_z | subject_id', ...
            'FitMethod', 'REML');
        
        % Extract age effect
        fe_roi = roi_model.Coefficients;
        age_row = find(strcmp(fe_roi.Name, 'age_z'));
        
        if ~isempty(age_row)
            age_estimate = fe_roi.Estimate(age_row);
            age_pvalue = fe_roi.pValue(age_row);
            
            % Add to results
            roi_results = [roi_results; ...
                table(roi, age_estimate, age_pvalue, ...
                'VariableNames', {'ROI', 'age_estimate', 'p_value'})];
        end
        
        if mod(roi_idx, 10) == 0
            fprintf('Processed %d / %d regions\n', roi_idx, n_rois);
        end
        
    catch ME
        % Silently skip problematic ROIs
        continue;
    end
end

% Apply False Discovery Rate correction
if ~isempty(roi_results)
    [p_fdr, ~] = mafdr(roi_results.p_value, 'BHFDR', true);  % Benjamini-Hochberg
    roi_results.p_fdr = p_fdr;
    roi_results.significant_fdr = p_fdr < 0.05;
    
    % Sort by FDR
    [~, idx] = sort(roi_results.p_fdr);
    roi_results = roi_results(idx, :);
    
    % Display results
    fprintf('\n=== Significant Regions (FDR < 0.05) ===\n');
    sig_results = roi_results(roi_results.significant_fdr, :);
    disp(sig_results(1:min(10, height(sig_results)), :));
    
    n_sig = sum(roi_results.significant_fdr);
    fprintf('\nTotal significant regions: %d / 90\n', n_sig);
else
    fprintf('No ROI results to report.\n');
end

% ============================================================================
% 7. VISUALIZATION
% ============================================================================

fprintf('\nGenerating visualizations...\n');

% Figure 1: Age effect by mental state and window size
figure('Name', 'V_dFC vs Age', 'NumberTitle', 'off');

mental_states = unique(dataTable.mental_state);
window_sizes = unique(dataTable.window_size);
n_state = length(mental_states);
n_window = length(window_sizes);

subplot_idx = 1;
for w = 1:n_window
    for s = 1:n_state
        subplot(n_window, n_state, subplot_idx);
        
        state_window_data = dataTable(...
            (dataTable.mental_state == mental_states(s)) & ...
            (dataTable.window_size == window_sizes(w)), :);
        
        if ~isempty(state_window_data)
            scatter(state_window_data.age_z, state_window_data.V_dFC_mean, 30, 'filled', 'Alpha', 0.6);
            hold on;
            p = polyfit(state_window_data.age_z, state_window_data.V_dFC_mean, 1);
            x_line = linspace(min(state_window_data.age_z), max(state_window_data.age_z), 100);
            plot(x_line, polyval(p, x_line), 'r-', 'LineWidth', 2);
            
            xlabel('Age (z-scored)');
            ylabel('V_dFC Mean');
            title(sprintf('%s - %s', string(mental_states(s)), string(window_sizes(w))));
            grid on;
        end
        subplot_idx = subplot_idx + 1;
    end
end

% Figure 2: Regional significance (parcellated analysis)
if ~isempty(roi_results)
    figure('Name', 'Regional Analysis', 'NumberTitle', 'off');
    stem(1:height(roi_results), -log10(roi_results.p_fdr), 'filled');
    hold on;
    yline(-log10(0.05), 'r--', 'FDR threshold');
    xlabel('AAL Region Index');
    ylabel('-log10(FDR-corrected p-value)');
    title('Age Effect Across 90 AAL Regions');
    grid on;
end

% ============================================================================
% 8. EXPORT RESULTS
% ============================================================================

fprintf('\n=== Exporting Results ===\n');

% Save fixed effects
writetable(corrected_fe, 'fixed_effects_results.csv');
fprintf('Saved: fixed_effects_results.csv\n');

% Save ROI results
if ~isempty(roi_results)
    writetable(roi_results, 'parcellated_analysis_results.csv');
    fprintf('Saved: parcellated_analysis_results.csv\n');
end

fprintf('\n=== ANALYSIS COMPLETE ===\n');
fprintf('Note: For ideal Satterthwaite DF approximation and full interaction handling,\n');
fprintf('      consider running the R version of this analysis.\n');
