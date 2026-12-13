function [rms_matrix, roi_list] = compute_roi_amplitude(timeseries_data)
    %COMPUTE_ROI_AMPLITUDE Compute RMS amplitude for each ROI's timeseries
    %
    % Syntax:
    %   [rms_matrix, roi_list] = compute_roi_amplitude(timeseries_data)
    %
    % Input:
    %   timeseries_data: [subjects x timepoints x ROIs] 3D array
    %                    Preprocessed timeseries (detrended, bandpass filtered)
    %
    % Output:
    %   rms_matrix: [subjects x ROIs] matrix of RMS amplitudes
    %   roi_list: [1 x ROIs] vector of ROI indices (1:115)
    %
    % Description:
    %   For each subject and ROI, extracts the 1D timeseries and computes
    %   the Root Mean Square (RMS) amplitude: sqrt(mean(signal.^2))
    %   
    %   RMS amplitude represents overall signal strength, independent of 
    %   timeseries length. Values typically 0.5-5 for BOLD signals.
    %
    % Example:
    %   rms = compute_roi_amplitude(movie_ts);  % [645 x 115]
    
    % Validate input
    if ~isnumeric(timeseries_data) || ndims(timeseries_data) ~= 3
        error('Input must be a 3D numeric array [subjects x timepoints x ROIs]');
    end
    
    [n_subjects, n_timepoints, n_rois] = size(timeseries_data);
    
    fprintf('\n========================================\n');
    fprintf('Computing RMS Amplitude for All ROIs\n');
    fprintf('========================================\n');
    fprintf('Subjects:  %d\n', n_subjects);
    fprintf('Timepoints: %d\n', n_timepoints);
    fprintf('ROIs:      %d\n', n_rois);
    fprintf('Total computations: %d\n\n', n_subjects * n_rois);
    
    % Initialize output matrix
    rms_matrix = zeros(n_subjects, n_rois);
    
    % Compute RMS for each subject-ROI combination
    for subj = 1:n_subjects
        if mod(subj, 100) == 0
            fprintf('Processing subject %d / %d...\n', subj, n_subjects);
        end
        
        for roi = 1:n_rois
            % Extract 1D timeseries for this subject-ROI pair
            timeseries = squeeze(timeseries_data(subj, :, roi));
            
            % Compute RMS: sqrt(mean(signal^2))
            % This is equivalent to the L2 norm normalized by sqrt(N)
            rms_matrix(subj, roi) = sqrt(mean(timeseries.^2));
        end
    end
    
    % Create ROI index list
    roi_list = 1:n_rois;
    
    fprintf('\nRMS computation complete!\n');
    fprintf('Output shape: [%d subjects x %d ROIs]\n', n_subjects, n_rois);
    fprintf('RMS range: [%.4f, %.4f]\n', min(rms_matrix(:)), max(rms_matrix(:)));
    fprintf('Mean RMS: %.4f ± %.4f\n', mean(rms_matrix(:)), std(rms_matrix(:)));
    
end
