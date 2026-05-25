function [corr_results] = correlate_amplitude_age(normalized_rms_matrix, ages, task_name, apply_fdr)
    %CORRELATE_AMPLITUDE_AGE Compute age correlation for each ROI's amplitude
    %
    % Syntax:
    %   corr_results = correlate_amplitude_age(normalized_rms_matrix, ages, task_name, apply_fdr)
    %
    % Input:
    %   normalized_rms_matrix: [subjects x ROIs] z-scored RMS amplitudes
    %   ages:                  [subjects x 1] age vector (in years)
    %   task_name:             char or string - name of the task ('movie', 'rst', 'smt')
    %   apply_fdr:             logical (default=true) - apply FDR correction
    %
    % Output:
    %   corr_results: table with columns:
    %     - roi_id: ROI number (1-115)
    %     - task: task name
    %     - correlation: Pearson correlation coefficient r
    %     - p_value: uncorrected p-value
    %     - p_value_fdr: FDR-corrected p-value (if apply_fdr=true)
    %     - is_significant: logical (p_fdr < 0.05)
    %     - slope: regression slope (amplitude change per year of age)
    %     - intercept: regression intercept
    %     - ci_lower: 95% CI lower bound for slope
    %     - ci_upper: 95% CI upper bound for slope
    %     - r_squared: R^2 value (proportion of variance explained)
    %
    % Description:
    %   For each ROI, performs Pearson correlation between age and
    %   normalized RMS amplitude. Computes regression slope, 95% CI,
    %   and p-values. Applies FDR correction across all ROIs.
    %
    %   Negative correlation = age-related dampening (signal decreases with age)
    %
    % Example:
    %   results_movie = correlate_amplitude_age(amp_data.normalized_rms_movie, ages, 'movie', true);
    
    if nargin < 4
        apply_fdr = true;
    end
    
    % Validate inputs
    if ~isnumeric(normalized_rms_matrix) || ~isnumeric(ages)
        error('Inputs must be numeric');
    end
    
    [n_subjects, n_rois] = size(normalized_rms_matrix);
    if length(ages) ~= n_subjects
        error('Age vector length must match number of subjects');
    end
    
    fprintf('\n========================================\n');
    fprintf('Computing Age Correlations\n');
    fprintf('Task: %s\n', task_name);
    fprintf('========================================\n');
    fprintf('Subjects: %d\n', n_subjects);
    fprintf('ROIs:     %d\n', n_rois);
    
    % Ensure ages is a column vector
    ages = ages(:);
    
    % Initialize output table
    roi_ids = (1:n_rois)';
    correlations = zeros(n_rois, 1);
    p_values = zeros(n_rois, 1);
    slopes = zeros(n_rois, 1);
    intercepts = zeros(n_rois, 1);
    ci_lower = zeros(n_rois, 1);
    ci_upper = zeros(n_rois, 1);
    r_squared = zeros(n_rois, 1);
    
    fprintf('\nComputing correlations...\n');
    
    % Compute correlation and regression for each ROI
    for roi = 1:n_rois
        amplitude = normalized_rms_matrix(:, roi);
        
        % Remove NaN values
        valid_idx = ~(isnan(amplitude) | isnan(ages));
        if sum(valid_idx) < 3
            correlations(roi) = NaN;
            p_values(roi) = NaN;
            slopes(roi) = NaN;
            intercepts(roi) = NaN;
            ci_lower(roi) = NaN;
            ci_upper(roi) = NaN;
            r_squared(roi) = NaN;
            continue;
        end
        
        amplitude_clean = amplitude(valid_idx);
        ages_clean = ages(valid_idx);
        
        % Compute Pearson correlation
        [r, p] = corr(ages_clean, amplitude_clean);
        correlations(roi) = r;
        p_values(roi) = p;
        
        % Compute linear regression
        [p_reg, S] = polyfit(ages_clean, amplitude_clean, 1);
        slopes(roi) = p_reg(1);
        intercepts(roi) = p_reg(2);
        r_squared(roi) = 1 - (S.normr^2 / sum((amplitude_clean - mean(amplitude_clean)).^2));
        
        % Compute 95% CI for slope using standard error
        % SE = sqrt(sum of squared residuals / (n-2)) / sqrt(sum of squared deviations of x)
        residuals = amplitude_clean - polyval(p_reg, ages_clean);
        se_residual = sqrt(sum(residuals.^2) / (length(ages_clean) - 2));
        xx_dev = sum((ages_clean - mean(ages_clean)).^2);
        se_slope = se_residual / sqrt(xx_dev);
        t_crit = tinv(0.975, length(ages_clean) - 2);  % 95% CI
        ci_lower(roi) = slopes(roi) - t_crit * se_slope;
        ci_upper(roi) = slopes(roi) + t_crit * se_slope;
    end
    
    % Apply FDR correction if requested
    p_values_fdr = p_values;
    if apply_fdr
        fprintf('Applying FDR correction across %d ROIs...\n', n_rois);
        p_values_fdr = mafdr(p_values, 'BHFDR', true);
    end
    
    is_significant = p_values_fdr < 0.05;
    
    % Create output table
    corr_results = table(roi_ids, ...
                         repmat({task_name}, n_rois, 1), ...
                         correlations, ...
                         p_values, ...
                         p_values_fdr, ...
                         is_significant, ...
                         slopes, ...
                         intercepts, ...
                         ci_lower, ...
                         ci_upper, ...
                         r_squared, ...
                         'VariableNames', ...
                         {'roi_id', 'task', 'correlation', 'p_value', ...
                          'p_value_fdr', 'is_significant', 'slope', ...
                          'intercept', 'ci_lower', 'ci_upper', 'r_squared'});
    
    % Summary statistics
    n_sig = sum(is_significant);
    n_negative = sum(correlations < 0 & is_significant);
    fprintf('\n========================================\n');
    fprintf('Correlation Results Summary\n');
    fprintf('========================================\n');
    fprintf('Significant ROIs (p_fdr < 0.05): %d / %d (%.1f%%)\n', n_sig, n_rois, 100*n_sig/n_rois);
    fprintf('  - Negative correlations (age-related dampening): %d\n', n_negative);
    fprintf('  - Positive correlations: %d\n', n_sig - n_negative);
    fprintf('Mean |correlation|: %.4f\n', mean(abs(correlations(~isnan(correlations)))));
    fprintf('Mean slope: %.4f amplitude units per year\n', mean(slopes(~isnan(slopes))));
    
    % Show top 10 ROIs with strongest age correlation
    [~, sorted_idx] = sort(abs(correlations), 'descend');
    fprintf('\nTop 10 ROIs with strongest age correlation:\n');
    fprintf('  ROI   | r      | p_fdr  | slope | direction\n');
    for i = 1:min(10, n_rois)
        roi_idx = sorted_idx(i);
        direction = 'dampening';
        if correlations(roi_idx) > 0
            direction = 'increasing';
        end
        fprintf('  %3d   | %+.4f | %.2e | %+.4f | %s\n', ...
                roi_idx, correlations(roi_idx), p_values_fdr(roi_idx), ...
                slopes(roi_idx), direction);
    end
    
end
