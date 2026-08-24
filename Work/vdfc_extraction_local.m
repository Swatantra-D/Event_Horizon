%% loading data and all

% Script to generate dFC streams for all subjects
clear all; close all; clc;

%% paths and files
addpath("C:\Codes\Event_Horizon\dFCwalk-main");

output_path = "C:\Datasets\Main\vdfc_variables\vdfc_results\vdFC_clear_run";
%new data from suman saha
% rst_aal = load("C:\Datasets\Main\sumans_data\timeseries_115_suman_movie_dtd_bp_214928012026.mat");
% rst_aal = load("C:\Datasets\Main\sumans_data\timeseries_115_suman_rst_dtd_bp_214928012026.mat");
% rst_aal = load("C:\Datasets\Main\sumans_data\timeseries_115_suman_smt_dtd_bp_214928012026.mat");
% rst_dsk = load("C:\Datasets\Main\timeseries_25062026\time_series_resting_cleaned_final_2026-06-29_19-11-44.mat");
% rst_dsk = load("C:\Datasets\Main\timeseries_25062026\time_series_resting_denoised_final_2026-07-01_15-57-05.mat"); % dswau
% movie_dsk = load("C:\Datasets\Main\timeseries_25062026\time_series_movie_cleaned_final_2026-06-29_19-11-44.mat");
movie_dsk = load("C:\Datasets\Main\TS_p25ai0202\time_series\TS_movie_dsk_2026-08-16_12-31-50.mat"); % dswau
movie_HCP = load("C:\Datasets\Main\TS_p25ai0202\time_series\time_series_movie_HCP_all_2026-08-15_18-15-51.mat"); % dswau
disp('Data loaded successfully.');

%% remove region 109 cerebellum needs to be removed from subjects since its NaN
% for i = 1:size(movie_aal.movie_sorted, 1)
%     movie_aal.movie_sorted{i, 2}(:, 109) = [];
% end

% time_series_data = rst_aal.time_series_data_smt_dtd;
% time_series_data = rst_dsk.time_series;
% time_series_data = movie_dsk.time_series;
time_series_data = movie_HCP.time_series;

% time_series_data = rst_aal.time_series_data_movie_dtd;
% clear rst_aal; % Free memory immediately after extraction
% clear rst_dsk; % Free memory immediately after extraction
% clear movie_dsk; % Free memory immediately after extraction

size(time_series_data)
%% remove roi 1 and 36 from the time series data for desikan atlas only
time_series_data(:, :, [1, 36]) = []; % Remove ROI 1 and 36 from the time series data
size(time_series_data)
%% calculation of vdfcs

n_subj = size(time_series_data, 1);

window_sizes = 3:4; % Adjust this range based on your needs (e.g., 3:90 for all window sizes from 3 to 90)
lag = 1;
format = '3D';

% Option 1: Store only speeds and speed_series (RECOMMENDED - saves ~90% memory)
% Comment out if you need dfc_streams
STORE_DFC_STREAMS = false; % Set to true only if you need the full dFC streams

all_dfc_speeds = struct();
all_speed_series = struct();
if STORE_DFC_STREAMS
    all_dfc_streams = struct();
end

% Preallocate structure fields for better performance
for w_idx = 1:length(window_sizes)
    field_name = ['W' num2str(window_sizes(w_idx))];
    all_dfc_speeds.(field_name) = zeros(n_subj, 1);
    all_speed_series.(field_name) = cell(n_subj, 1);
    if STORE_DFC_STREAMS
        all_dfc_streams.(field_name) = cell(n_subj, 1);
    end
end

for w_idx = 1:length(window_sizes)
    W = window_sizes(w_idx);
    field_name = ['W' num2str(W)];
    fprintf('Processing window size W = %d (%d/%d)\n', W, w_idx, length(window_sizes));
    
    for subj = 1:n_subj
        % Progress indicator every 50 subjects
        if mod(subj, 50) == 0
            fprintf('  Subject %d/%d\n', subj, n_subj);
        end
        
        % Extract this subject's time series
        subj_ts = squeeze(time_series_data(subj, :, :));
    
        % Phase randomization (if needed, you can implement this here using the PhaseRand_surrogates function)
        % subj_ts = PhaseRand_surrogates(subj_ts, 1); % coherent phase rand Uncomment
        % subj_ts = PhaseRand_surrogates(subj_ts, 0); % incoherent phase rand Uncomment
        subj_ts(isnan(subj_ts)) = 0; % Handle any NaNs that may arise

        % Create dFC stream and calculate speeds
        dfc_stream = TS2dFCstream(subj_ts, W, lag, format);
        dfc_stream(isnan(dfc_stream)) = 0;
        
        [speed, speed_ser] = dFC_Speeds(dfc_stream, 1);
        speed_ser(isnan(speed_ser)) = 0;
        
        % Store results
        all_dfc_speeds.(field_name)(subj) = speed;
        all_speed_series.(field_name){subj} = speed_ser;
        
        if STORE_DFC_STREAMS
            all_dfc_streams.(field_name){subj} = dfc_stream;
        end
        
        % Clear intermediate variables to free memory immediately
        clear dfc_stream speed speed_ser;
    end
    
    fprintf('Completed window size W = %d\n\n', W);
end

% clear time_series_data W w_idx subj field_name;

% Merge the structures into a single structure
merged_structure = struct();
merged_structure.all_dfc_speeds = all_dfc_speeds;
merged_structure.all_speed_series = all_speed_series;
if STORE_DFC_STREAMS
    merged_structure.all_dfc_streams = all_dfc_streams;
end

%%Export the merged structure to a .mat file
fprintf('Saving results to file...\n');
time = datestr(now, 'HHMMddmmyyyy');
save(fullfile(output_path, ['vDFC_results_HCP_movie_dswau_W3_10_' num2str(time) '.mat']), '-struct', 'merged_structure', '-v7.3');
fprintf('Done! Results saved.\n');