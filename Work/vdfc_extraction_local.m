%% loading data and all

% Script to generate dFC streams for all subjects
clear all; close all; clc;

%% paths and files
addpath("C:\Codes\Event_Horizon\dFCwalk-main");

output_path = "C:\Datasets\Main\vdfc_variables\vdfc_results\vdFC_clear_run";
%new data from suman saha
rst_aal = load("C:\Datasets\Main\sumans_data\timeseries_115_suman_rst_dtd_bp_214928012026.mat");

%% remove region 109 cerebellum needs to be removed from subjects since its NaN
% for i = 1:size(movie_aal.movie_sorted, 1)
%     movie_aal.movie_sorted{i, 2}(:, 1`09) = [];
% end

time_series_data = rst_aal.time_series_data_rest_dtd;
% time_series_data = rst_aal.time_series_data_rst_dtd;
clear rst_aal; % Free memory immediately after extraction


%% calculation of vdfcs

n_subj = 645;

window_sizes = 6:20; % 15-60 secs window roughly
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
        clear subj_ts dfc_stream speed speed_ser;
    end
    
    fprintf('Completed window size W = %d\n\n', W);
end

clear time_series_data W w_idx subj field_name;

% Merge the structures into a single structure
merged_structure = struct();
merged_structure.all_dfc_speeds = all_dfc_speeds;
merged_structure.all_speed_series = all_speed_series;
if STORE_DFC_STREAMS
    merged_structure.all_dfc_streams = all_dfc_streams;
end

% Export the merged structure to a .mat file
fprintf('Saving results to file...\n');
save(fullfile(output_path, 'vDFC_results_suman_smt_dtd_bp_6_20_101329012026.mat'), '-struct', 'merged_structure', '-v7.3');
fprintf('Done! Results saved.\n');