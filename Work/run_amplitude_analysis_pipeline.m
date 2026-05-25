function run_amplitude_analysis_pipeline()
    %RUN_AMPLITUDE_ANALYSIS_PIPELINE Main orchestration script for amplitude analysis
    %
    % Syntax:
    %   run_amplitude_analysis_pipeline()
    %
    % Description:
    %   Complete pipeline for extracting ROI amplitude (RMS), analyzing age-related
    %   dampening across all subjects and ROIs, and generating visualizations.
    %
    %   Pipeline phases:
    %   1. Load preprocessed timeseries data (645 subjects x T timepoints x 115 ROIs)
    %   2. Compute RMS amplitude for all ROI-subject pairs
    %   3. Z-score normalize per ROI
    %   4. Compute Pearson correlations with age for each ROI-task
    %   5. Apply FDR multiple-testing correction
    %   6. Generate visualizations and summary statistics
    %   7. Export results to CSV
    %
    % Output Files:
    %   - amplitude_rms_all_subjects_all_rois.csv: Raw data table
    %   - amplitude_correlation_results.csv: Correlation statistics
    %   - amplitude_by_age_group.csv: Summary by age group
    %   - figures/ directory with publication-ready plots
    %
    % Timing: Approximately 5-10 minutes on standard hardware
    
    clear all;
    close all;
    
    % Add paths
    addpath(genpath(pwd));
    
    fprintf('\n');
    fprintf('╔════════════════════════════════════════════════════════════════╗\n');
    fprintf('║      ROI AMPLITUDE vs. AGE ANALYSIS PIPELINE                  ║\n');
    fprintf('║              (Age-Related Signal Dampening)                   ║\n');
    fprintf('╚════════════════════════════════════════════════════════════════╝\n');
    
    % =====================================================================
    % PHASE 0: Setup and validation
    % =====================================================================
    fprintf('\n[PHASE 0] Initializing pipeline...\n');
    
    % Data directories (update these if needed)
    data_dir = 'C:\Datasets\Main\sumans_data';
    output_dir = './amplitude_analysis_results/';
    
    if ~exist(output_dir, 'dir')
        mkdir(output_dir);
    end
    
    fprintf('  Data directory: %s\n', data_dir);
    fprintf('  Output directory: %s\n', output_dir);
    
    % =====================================================================
    % PHASE 1: Load preprocessed timeseries data
    % =====================================================================
    fprintf('\n[PHASE 1] Loading preprocessed timeseries data...\n');
    fprintf('  This may take 1-2 minutes...\n');
    
    tic;
    
    % Load movie task
    fprintf('  Loading movie task...\n');
    movie_file = fullfile(data_dir, 'timeseries_115_suman_movie_dtd_bp_214928012026.mat');
    if ~isfile(movie_file)
        error('Movie data file not found: %s', movie_file);
    end
    data_movie = load(movie_file);
    ts_movie = data_movie.time_series_data_rst_dtd;  % Should be [645 x T x 115]
    clear data_movie;
    
    % Load resting state
    fprintf('  Loading resting state task...\n');
    rst_file = fullfile(data_dir, 'timeseries_115_suman_rst_dtd_bp_214928012026.mat');
    if ~isfile(rst_file)
        error('Resting state data file not found: %s', rst_file);
    end
    data_rst = load(rst_file);
    ts_rst = data_rst.time_series_data_rst_dtd;
    clear data_rst;
    
    % Load sensorimotor task
    fprintf('  Loading sensorimotor task...\n');
    smt_file = fullfile(data_dir, 'timeseries_115_suman_smt_dtd_bp_214928012026.mat');
    if ~isfile(smt_file)
        error('Sensorimotor data file not found: %s', smt_file);
    end
    data_smt = load(smt_file);
    ts_smt = data_smt.time_series_data_rst_dtd;
    clear data_smt;
    
    phase1_time = toc;
    fprintf('  ✓ Data loaded successfully (%.1f seconds)\n', phase1_time);
    fprintf('    Movie: %s | Resting: %s | Sensorimotor: %s\n', ...
            mat2str(size(ts_movie)), mat2str(size(ts_rst)), mat2str(size(ts_smt)));
    
    % =====================================================================
    % Load age metadata
    % =====================================================================
    fprintf('\n  Loading age metadata...\n');
    
    data_info_dir = fullfile(pwd, 'data');
    [ages, subject_ids] = load_age_metadata(data_info_dir);
    
    fprintf('  ✓ Age metadata loaded (%d subjects)\n', length(ages));
    fprintf('    Age range: %.1f - %.1f years\n', min(ages), max(ages));
    
    % =====================================================================
    % PHASE 2: Compute RMS amplitude for all ROIs
    % =====================================================================
    fprintf('\n[PHASE 2] Computing RMS amplitude for all ROIs...\n');
    
    tic;
    [rms_movie, roi_list] = compute_roi_amplitude(ts_movie);
    [rms_rst, ~] = compute_roi_amplitude(ts_rst);
    [rms_smt, ~] = compute_roi_amplitude(ts_smt);
    phase2_time = toc;
    
    fprintf('  ✓ RMS computation complete (%.1f seconds)\n', phase2_time);
    clear ts_movie ts_rst ts_smt;  % Free memory
    
    % =====================================================================
    % PHASE 3: Normalize amplitudes (z-score per ROI)
    % =====================================================================
    fprintf('\n[PHASE 3] Normalizing RMS amplitudes (z-scoring)...\n');
    
    tic;
    amp_data = normalize_amplitude(rms_movie, rms_rst, rms_smt, ages);
    phase3_time = toc;
    
    fprintf('  ✓ Normalization complete (%.1f seconds)\n', phase3_time);
    
    % =====================================================================
    % PHASE 4: Compute age correlations with FDR correction
    % =====================================================================
    fprintf('\n[PHASE 4] Computing age correlations for each ROI (FDR-corrected)...\n');
    
    tic;
    corr_movie = correlate_amplitude_age(amp_data.normalized_rms_movie, ages, 'movie', true);
    corr_rst = correlate_amplitude_age(amp_data.normalized_rms_rst, ages, 'rst', true);
    corr_smt = correlate_amplitude_age(amp_data.normalized_rms_smt, ages, 'smt', true);
    phase4_time = toc;
    
    fprintf('  ✓ Correlations computed (%.1f seconds)\n', phase4_time);
    
    % =====================================================================
    % PHASE 5: Generate visualizations
    % =====================================================================
    fprintf('\n[PHASE 5] Generating visualizations...\n');
    
    tic;
    figures_dir = fullfile(output_dir, 'figures');
    corr_results_all = {corr_movie, corr_rst, corr_smt};
    plot_amplitude_vs_age(amp_data, corr_results_all, figures_dir);
    phase5_time = toc;
    
    fprintf('  ✓ Visualizations generated (%.1f seconds)\n', phase5_time);
    
    % =====================================================================
    % PHASE 6: Export results to CSV
    % =====================================================================
    fprintf('\n[PHASE 6] Exporting results to CSV...\n');
    
    tic;
    
    % Combine all correlation results
    corr_all = [corr_movie; corr_rst; corr_smt];
    corr_output = fullfile(output_dir, 'amplitude_correlation_results.csv');
    writetable(corr_all, corr_output);
    fprintf('  ✓ Correlation results: %s\n', corr_output);
    
    % Create summary table: amplitude by age group
    age_groups = zeros(size(ages));
    age_groups(ages < 30) = 1;   % Young
    age_groups(ages >= 30 & ages < 55) = 2;  % Middle
    age_groups(ages >= 55) = 3;  % Old
    
    group_names = {'Young', 'Middle', 'Old'};
    summary_data = [];
    
    for task_idx = 1:3
        task_names = amp_data.task_labels;
        task_name = task_names{task_idx};
        
        if task_idx == 1
            amp_matrix = amp_data.normalized_rms_movie;
        elseif task_idx == 2
            amp_matrix = amp_data.normalized_rms_rst;
        else
            amp_matrix = amp_data.normalized_rms_smt;
        end
        
        for group_idx = 1:3
            group_mask = age_groups == group_idx;
            group_data = amp_matrix(group_mask, :);
            
            summary_data = [summary_data; ...
                table(repmat({task_name}, amp_data.n_rois, 1), ...
                      repmat({group_names{group_idx}}, amp_data.n_rois, 1), ...
                      (1:amp_data.n_rois)', ...
                      mean(group_data, 1)', ...
                      std(group_data, [], 1)', ...
                      sum(group_mask)*ones(amp_data.n_rois, 1), ...
                      'VariableNames', {'task', 'age_group', 'roi_id', ...
                                       'mean_amplitude', 'std_amplitude', 'n_subjects'})];
        end
    end
    
    summary_output = fullfile(output_dir, 'amplitude_by_age_group.csv');
    writetable(summary_data, summary_output);
    fprintf('  ✓ Age group summary: %s\n', summary_output);
    
    phase6_time = toc;
    
    % =====================================================================
    % Summary Report
    % =====================================================================
    fprintf('\n');
    fprintf('╔════════════════════════════════════════════════════════════════╗\n');
    fprintf('║                   PIPELINE COMPLETE                           ║\n');
    fprintf('╚════════════════════════════════════════════════════════════════╝\n');
    
    total_time = phase1_time + phase2_time + phase3_time + phase4_time + phase5_time + phase6_time;
    
    fprintf('\nPhase Execution Times:\n');
    fprintf('  Phase 1 (Load data):           %7.1f sec\n', phase1_time);
    fprintf('  Phase 2 (Compute RMS):         %7.1f sec\n', phase2_time);
    fprintf('  Phase 3 (Normalize):           %7.1f sec\n', phase3_time);
    fprintf('  Phase 4 (Age correlations):    %7.1f sec\n', phase4_time);
    fprintf('  Phase 5 (Visualizations):      %7.1f sec\n', phase5_time);
    fprintf('  Phase 6 (Export results):      %7.1f sec\n', phase6_time);
    fprintf('  ──────────────────────────────────────\n');
    fprintf('  Total execution time:          %7.1f sec (%.1f min)\n', total_time, total_time/60);
    
    fprintf('\nKey Results:\n');
    fprintf('  Subjects analyzed:             %d\n', amp_data.n_subjects);
    fprintf('  ROIs analyzed:                 %d\n', amp_data.n_rois);
    fprintf('  Tasks analyzed:                3 (movie, resting state, sensorimotor)\n');
    fprintf('  Total correlations tested:     %d\n', height(corr_all));
    fprintf('  Significant ROIs (p_FDR<0.05):%d\n', sum(corr_all.is_significant));
    
    fprintf('\nOutput Files:\n');
    fprintf('  %s\n', corr_output);
    fprintf('  %s\n', summary_output);
    fprintf('  %s/\n', figures_dir);
    
    fprintf('\n✓ Analysis pipeline completed successfully!\n\n');
    
end
