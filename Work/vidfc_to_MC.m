%% loading data and all

% Script to generate dFC streams for all subjects
clear all; close all; clc;

% paths and files
addpath("C:\Codes\Event_Horizon\dFCwalk-main");

output_path = "C:\Datasets\Main\vdfc_variables\vdfc_results\vdFC_clear_run";

% data loads
% data = load("C:\Datasets\Main\TS_p25ai0202\time_series_1\TS_movie_HCP_2026-08-15_18-15-51.mat");
% data = load("C:\Datasets\Main\TS_p25ai0202\time_series_1\TS_rest_HCP_2026-08-18_10-48-59.mat");
% data = load("C:\Datasets\Main\TS_p25ai0202\time_series_1\TS_smt_HCP_2026-08-18_18-16-57.mat");

data = load("C:\Datasets\Main\TS_p25ai0202\time_series_1\TS_movie_dsk_2026-08-16_12-31-50.mat");
% data = load("C:\Datasets\Main\TS_p25ai0202\time_series_1\TS_rest_dsk_2026-08-18_11-46-59.mat");
% data = load("C:\Datasets\Main\TS_p25ai0202\time_series_1\TS_smt_dsk_2026-08-18_17-07-37.mat");

time_series_data = data.time_series;
subject_ids = data.subject_ids;

disp(['Loaded time series data with dimensions: ' num2str(size(time_series_data))]);
clear data;
%% remove region 1 and 36 from the time series data
time_series_data(:, :, [1, 36]) = [];
size(time_series_data)
%% calculation of vdfcs

% TR = 1.97; % repetition time of the fMRI acquisition
% TR = 2.47; % repetition time of the fMRI acquisition
n_Subjects = size(time_series_data, 1);
disp(['Number of subjects: ' num2str(n_Subjects)]);
[Tmax, N_areas] = size(squeeze(time_series_data(1,:,:)));

% Preallocate minimal storage
% all_dfc_speeds = zeros(n_Subjects, 1, 'single');
% all_speed_series = cell(n_Subjects, 1);
mc_matrix = cell(n_Subjects, 1);
subject_ids = (1:n_Subjects)';

% timestamp for output files
timestamp = datestr(now, 'yyyymmdd_HHMMSS');

% calculate vidFC and iFC streams for all subjects
fprintf('Processing %d subjects...\n', n_Subjects);

for s = 1:n_Subjects
    % Get BOLD signals for this subject
    BOLD = squeeze(time_series_data(s, :, :));
    
    % Demean and calculate phases (vectorized)
    % BOLD = BOLD - mean(BOLD, 1);
    Phase_BOLD = angle(hilbert(BOLD))'; % N_areas c T_max
    
    % Calculate iFC stream using vectorized phase coherence
    % Store as 3D matrix (N_areas x N_areas x Tmax) as required by dFC_Speeds
    iFC_stream = zeros(N_areas, N_areas, Tmax, 'single');
    
    for t = 1:Tmax
        % Vectorized phase difference calculation
        phase_diff = abs(Phase_BOLD(:, t) - Phase_BOLD(:, t)');
        phase_diff(phase_diff > pi) = 2*pi - phase_diff(phase_diff > pi);
        iFC = cos(phase_diff);
        iFC(isnan(iFC)) = 0;
        
        % Store the full matrix (region x region format)
        iFC_stream(:, :, t) = iFC;
    end

    % Calculate vdFC speed from iFC stream
    % [speed, speed_ser] = dFC_Speeds(iFC_stream, 1);
    % speed_ser(isnan(speed_ser)) = 0;

    % Calculate subject-level metaconnectivity matrix from iFC stream
    MC = dFCstream2MC(iFC_stream, 0);
    mc_matrix{s} = single(MC);
    
    % Store results
    % all_dfc_speeds(s) = speed;
    % all_speed_series{s} = speed_ser;
    
    
    % Clear immediately
    clear BOLD Phase_BOLD iFC_stream speed speed_ser MC;
    
    if mod(s, 50) == 0 || s == n_Subjects
        fprintf('  Processed %d/%d subjects\n', s, n_Subjects);
    end
end

% Save results
fprintf('Saving results...\n');
% save(fullfile(output_path, ['vidFC_HCP_movie_' timestamp '.mat']), ...
%     'subject_ids', 'all_dfc_speeds', 'all_speed_series', '-v7.3');
save(fullfile(output_path, ['MC_dsk_movie_' timestamp '.mat']), ...
    'subject_ids', 'mc_matrix', '-v7.3');
% fprintf('vidFC streams saved to: %s\n', fullfile(output_path, ['vidFC_HCP_movie_' timestamp '.mat']));
fprintf('MC matrix saved to: %s\n', fullfile(output_path, ['MC_NW_dsk_movie_' timestamp '.mat']));
fprintf('Done!\n');