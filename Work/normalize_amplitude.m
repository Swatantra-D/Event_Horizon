function [amp_data] = normalize_amplitude(rms_movie, rms_rst, rms_smt, ages)
    %NORMALIZE_AMPLITUDE Z-score normalize RMS amplitudes and organize into table
    %
    % Syntax:
    %   amp_data = normalize_amplitude(rms_movie, rms_rst, rms_smt, ages)
    %
    % Input:
    %   rms_movie: [subjects x ROIs] RMS amplitudes for movie task
    %   rms_rst:   [subjects x ROIs] RMS amplitudes for resting state
    %   rms_smt:   [subjects x ROIs] RMS amplitudes for sensorimotor task
    %   ages:      [subjects x 1] age vector (in years) for each subject
    %
    % Output:
    %   amp_data: structure containing:
    %     .normalized_rms_movie: [subjects x ROIs] z-scored RMS for movie
    %     .normalized_rms_rst:   [subjects x ROIs] z-scored RMS for resting state
    %     .normalized_rms_smt:   [subjects x ROIs] z-scored RMS for sensorimotor
    %     .rms_movie, .rms_rst, .rms_smt: original (raw) RMS matrices
    %     .ages: subject ages
    %     .n_subjects: number of subjects
    %     .n_rois: number of ROIs
    %     .task_labels: cell array {'movie', 'rst', 'smt'}
    %     .normalization_stats: structure with mean and std per ROI
    %
    % Description:
    %   For each ROI, z-score normalization is applied independently:
    %       z_ij = (rms_ij - mean_j) / std_j
    %   where i = subject, j = ROI
    %   
    %   This accounts for natural differences in RMS scale across ROIs.
    %
    % Example:
    %   amp_data = normalize_amplitude(rms_movie, rms_rst, rms_smt, age_vector);
    
    % Validate inputs
    if ~isnumeric(rms_movie) || ~isnumeric(rms_rst) || ~isnumeric(rms_smt)
        error('RMS inputs must be numeric matrices');
    end
    
    [n_subjects, n_rois] = size(rms_movie);
    
    if size(rms_rst, 1) ~= n_subjects || size(rms_smt, 1) ~= n_subjects
        error('All RMS matrices must have same number of subjects');
    end
    
    if size(rms_rst, 2) ~= n_rois || size(rms_smt, 2) ~= n_rois
        error('All RMS matrices must have same number of ROIs');
    end
    
    if length(ages) ~= n_subjects
        error('Age vector length must match number of subjects');
    end
    
    fprintf('\n========================================\n');
    fprintf('Normalizing RMS Amplitudes\n');
    fprintf('========================================\n');
    fprintf('Subjects: %d\n', n_subjects);
    fprintf('ROIs:     %d\n', n_rois);
    fprintf('Tasks:    3 (movie, resting state, sensorimotor)\n\n');
    
    % Initialize output structure
    amp_data = struct();
    
    % Store raw RMS matrices
    amp_data.rms_movie = rms_movie;
    amp_data.rms_rst = rms_rst;
    amp_data.rms_smt = rms_smt;
    amp_data.ages = ages;
    amp_data.n_subjects = n_subjects;
    amp_data.n_rois = n_rois;
    amp_data.task_labels = {'movie', 'rst', 'smt'};
    
    % Pre-compute normalization statistics
    fprintf('Computing normalization statistics...\n');
    norm_stats = struct();
    norm_stats.movie_mean = mean(rms_movie, 1, 'omitnan');
    norm_stats.movie_std = std(rms_movie, 1, 'omitnan');
    norm_stats.rst_mean = mean(rms_rst, 1, 'omitnan');
    norm_stats.rst_std = std(rms_rst, 1, 'omitnan');
    norm_stats.smt_mean = mean(rms_smt, 1, 'omitnan');
    norm_stats.smt_std = std(rms_smt, 1, 'omitnan');
    
    % Z-score normalize each task independently (per ROI)
    fprintf('Z-scoring per ROI...\n');
    
    % Movie task
    amp_data.normalized_rms_movie = zeros(size(rms_movie));
    for roi = 1:n_rois
        amp_data.normalized_rms_movie(:, roi) = ...
            (rms_movie(:, roi) - norm_stats.movie_mean(roi)) / norm_stats.movie_std(roi);
    end
    
    % Resting state
    amp_data.normalized_rms_rst = zeros(size(rms_rst));
    for roi = 1:n_rois
        amp_data.normalized_rms_rst(:, roi) = ...
            (rms_rst(:, roi) - norm_stats.rst_mean(roi)) / norm_stats.rst_std(roi);
    end
    
    % Sensorimotor
    amp_data.normalized_rms_smt = zeros(size(rms_smt));
    for roi = 1:n_rois
        amp_data.normalized_rms_smt(:, roi) = ...
            (rms_smt(:, roi) - norm_stats.smt_mean(roi)) / norm_stats.smt_std(roi);
    end
    
    amp_data.normalization_stats = norm_stats;
    
    % Verification: check normalization
    fprintf('\nVerifying normalization (should be ~0 mean, ~1 std):\n');
    for roi = [1, round(n_rois/2), n_rois]
        m_movie = mean(amp_data.normalized_rms_movie(:, roi));
        s_movie = std(amp_data.normalized_rms_movie(:, roi));
        fprintf('  ROI %d (movie): mean=%.6f, std=%.6f\n', roi, m_movie, s_movie);
    end
    
    fprintf('\nNormalization complete!\n');
    fprintf('All normalized RMS matrices have mean ≈ 0, std ≈ 1 per ROI\n');
    
end
