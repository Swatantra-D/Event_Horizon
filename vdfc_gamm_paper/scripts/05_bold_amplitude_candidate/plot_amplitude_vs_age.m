function plot_amplitude_vs_age(amp_data, corr_results_all, output_dir)
    %PLOT_AMPLITUDE_VS_AGE Generate publication-ready visualizations for amplitude vs. age
    %
    % Syntax:
    %   plot_amplitude_vs_age(amp_data, corr_results_all, output_dir)
    %
    % Input:
    %   amp_data: structure from normalize_amplitude() containing normalized RMS matrices
    %   corr_results_all: cell array of 3 tables from correlate_amplitude_age()
    %                     {corr_movie, corr_rst, corr_smt}
    %   output_dir: path to save figures (default: './figures/')
    %
    % Description:
    %   Generates three publication-ready figures:
    %   1. Scatter plots for top 25 significant ROIs (r, scatter + regression + CI)
    %   2. Heatmap of correlations (115 ROIs x 3 tasks)
    %   3. Box plots by age group and task
    %
    % Example:
    %   plot_amplitude_vs_age(amp_data, {res_movie, res_rst, res_smt}, './figs/');
    
    if nargin < 3
        output_dir = './figures/';
    end
    
    % Create output directory if it doesn't exist
    if ~exist(output_dir, 'dir')
        mkdir(output_dir);
    end
    
    fprintf('\n========================================\n');
    fprintf('Generating Visualizations\n');
    fprintf('========================================\n');
    
    % Extract components
    ages = amp_data.ages;
    n_rois = amp_data.n_rois;
    n_subjects = amp_data.n_subjects;
    
    corr_movie = corr_results_all{1};
    corr_rst = corr_results_all{2};
    corr_smt = corr_results_all{3};
    
    % =========================================================
    % FIGURE 1: Scatter plots for top significant ROIs
    % =========================================================
    fprintf('\nGenerating Figure 1: Top significant ROIs scatter plots...\n');
    
    % Combine all correlations to find most significant
    all_corr = [corr_movie; corr_rst; corr_smt];
    [~, sorted_idx] = sort(all_corr.p_value_fdr);
    top_sig = all_corr(sorted_idx(1:min(25, height(all_corr))), :);
    
    n_plots = height(top_sig);
    n_cols = 5;
    n_rows = ceil(n_plots / n_cols);
    
    fig1 = figure('Position', [100, 100, 1600, 1200]);
    
    for plot_idx = 1:n_plots
        ax = subplot(n_rows, n_cols, plot_idx);
        
        roi_id = top_sig.roi_id(plot_idx);
        task = top_sig.task{plot_idx};
        r = top_sig.correlation(plot_idx);
        p_fdr = top_sig.p_value_fdr(plot_idx);
        slope = top_sig.slope(plot_idx);
        
        % Get appropriate amplitude data
        switch task
            case 'movie'
                amplitude = amp_data.normalized_rms_movie(:, roi_id);
            case 'rst'
                amplitude = amp_data.normalized_rms_rst(:, roi_id);
            case 'smt'
                amplitude = amp_data.normalized_rms_smt(:, roi_id);
        end
        
        % Remove NaN
        valid_idx = ~(isnan(amplitude) | isnan(ages));
        x = ages(valid_idx);
        y = amplitude(valid_idx);
        
        % Scatter plot
        scatter(x, y, 30, 'filled', 'MarkerFaceAlpha', 0.6, 'MarkerEdgeAlpha', 0.4);
        hold on;
        
        % Regression line
        p = polyfit(x, y, 1);
        x_line = linspace(min(x), max(x), 100);
        y_line = polyval(p, x_line);
        plot(x_line, y_line, 'r-', 'LineWidth', 2);
        
        % 95% CI band
        ci_lower = top_sig.ci_lower(plot_idx);
        ci_upper = top_sig.ci_upper(plot_idx);
        y_ci_lower = polyval([ci_lower, p(2)], x_line);
        y_ci_upper = polyval([ci_upper, p(2)], x_line);
        fill([x_line, fliplr(x_line)], [y_ci_lower, fliplr(y_ci_upper)], ...
             'r', 'FaceAlpha', 0.15, 'EdgeColor', 'none');
        
        hold off;
        
        % Labels and formatting
        xlabel('Age (years)', 'FontSize', 9);
        ylabel('Normalized RMS', 'FontSize', 9);
        title(sprintf('ROI %d (%s)\nr=%.3f, p_{FDR}=%.2e', roi_id, task, r, p_fdr), ...
              'FontSize', 10, 'FontWeight', 'bold');
        grid on;
        grid minor;
        
        % Adjust font size
        ax.FontSize = 8;
    end
    
    sgtitle('Top Significant ROIs: Amplitude vs. Age', 'FontSize', 14, 'FontWeight', 'bold');
    saveas(fig1, fullfile(output_dir, 'figure1_top_roi_scatterplots.png'));
    fprintf('  Saved: figure1_top_roi_scatterplots.png\n');
    
    % =========================================================
    % FIGURE 2: Heatmap of correlations (115 ROIs x 3 tasks)
    % =========================================================
    fprintf('Generating Figure 2: Correlation heatmap...\n');
    
    fig2 = figure('Position', [100, 100, 800, 1200]);
    
    % Create correlation matrix [115 ROIs x 3 tasks]
    corr_matrix = zeros(n_rois, 3);
    sig_matrix = zeros(n_rois, 3);
    
    corr_matrix(:, 1) = corr_movie.correlation;
    corr_matrix(:, 2) = corr_rst.correlation;
    corr_matrix(:, 3) = corr_smt.correlation;
    
    sig_matrix(:, 1) = corr_movie.is_significant;
    sig_matrix(:, 2) = corr_rst.is_significant;
    sig_matrix(:, 3) = corr_smt.is_significant;
    
    % Create heatmap with significance markers
    imagesc(corr_matrix');
    caxis([-1, 1]);
    colorbar;
    colormap('redblue');
    
    % Add significance markers (*)
    hold on;
    for roi = 1:n_rois
        for task = 1:3
            if sig_matrix(roi, task)
                text(roi, task, '*', 'Color', 'black', 'FontSize', 8, ...
                     'HorizontalAlignment', 'center', 'VerticalAlignment', 'middle');
            end
        end
    end
    hold off;
    
    set(gca, 'YTick', 1:3, 'YTickLabel', {'Movie', 'Resting State', 'Sensorimotor'});
    xlabel('ROI Number', 'FontSize', 12);
    ylabel('Task', 'FontSize', 12);
    title('Pearson Correlation: ROI Amplitude vs. Age\n(* = significant at p_{FDR} < 0.05)', ...
          'FontSize', 12, 'FontWeight', 'bold');
    
    saveas(fig2, fullfile(output_dir, 'figure2_correlation_heatmap.png'));
    fprintf('  Saved: figure2_correlation_heatmap.png\n');
    
    % =========================================================
    % FIGURE 3: Box plots by age group and task
    % =========================================================
    fprintf('Generating Figure 3: Box plots by age group...\n');
    
    % Define age groups
    age_groups = zeros(n_subjects, 1);
    age_groups(ages < 30) = 1;   % Young
    age_groups(ages >= 30 & ages < 55) = 2;  % Middle
    age_groups(ages >= 55) = 3;  % Old
    
    group_labels = {'Young', 'Middle', 'Old'};
    
    % Compute mean amplitude per subject per task (across all ROIs)
    mean_amp_movie = mean(amp_data.normalized_rms_movie, 2);
    mean_amp_rst = mean(amp_data.normalized_rms_rst, 2);
    mean_amp_smt = mean(amp_data.normalized_rms_smt, 2);
    
    fig3 = figure('Position', [100, 100, 1000, 400]);
    
    % Movie task
    ax1 = subplot(1, 3, 1);
    boxplot(mean_amp_movie, age_groups, 'Labels', group_labels);
    ylabel('Mean Normalized Amplitude', 'FontSize', 10);
    xlabel('Age Group', 'FontSize', 10);
    title('Movie Task', 'FontSize', 11, 'FontWeight', 'bold');
    grid on;
    
    % Resting state
    ax2 = subplot(1, 3, 2);
    boxplot(mean_amp_rst, age_groups, 'Labels', group_labels);
    ylabel('Mean Normalized Amplitude', 'FontSize', 10);
    xlabel('Age Group', 'FontSize', 10);
    title('Resting State', 'FontSize', 11, 'FontWeight', 'bold');
    grid on;
    
    % Sensorimotor
    ax3 = subplot(1, 3, 3);
    boxplot(mean_amp_smt, age_groups, 'Labels', group_labels);
    ylabel('Mean Normalized Amplitude', 'FontSize', 10);
    xlabel('Age Group', 'FontSize', 10);
    title('Sensorimotor Task', 'FontSize', 11, 'FontWeight', 'bold');
    grid on;
    
    sgtitle('Mean Amplitude Across All ROIs by Age Group', 'FontSize', 12, 'FontWeight', 'bold');
    
    saveas(fig3, fullfile(output_dir, 'figure3_boxplots_by_age_group.png'));
    fprintf('  Saved: figure3_boxplots_by_age_group.png\n');
    
    fprintf('\nAll figures saved to: %s\n', output_dir);
    
end
