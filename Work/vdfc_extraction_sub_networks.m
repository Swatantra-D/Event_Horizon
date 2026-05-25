%% loading data and all

% Script to generate dFC streams for all subjects
clear all; close all; clc;

%% paths and files
addpath("C:\Codes\Event_Horizon\dFCwalk-main");

output_path = "C:\Datasets\Main\vdfc_variables\vdfc_results\vdFC_clear_run";
%new data from suman saha
% ts_aal = load("C:\Datasets\Main\sumans_data\timeseries_115_suman_movie_dtd_bp_214928012026.mat");
% ts_aal = load("C:\Datasets\Main\sumans_data\timeseries_115_suman_rst_dtd_bp_214928012026.mat");
ts_aal = load("C:\Datasets\Main\sumans_data\timeseries_115_suman_smt_dtd_bp_214928012026.mat");

%% subnetworks definition

% Define all subnetworks in a structure
subnetworks = struct();
subnetworks.DMN = [9, 10, 15, 16, 31, 32, 35, 36, 65, 66, 67, 68];
subnetworks.VN = 43:56;
subnetworks.Limbic = [31:40, 83, 84, 87, 88];
subnetworks.Subcort = [41, 42, 71:78];
subnetworks.FPN = [7, 8, 13, 14, 59, 60, 61, 62, 65, 66];
subnetworks.SMN = [1, 2, 17, 18, 19, 20, 57, 58, 81, 82];
subnetworks.Cerebellum = 91:108;

subnet_names = fieldnames(subnetworks);

%% get all the time series for all subjects
time_series_data = ts_aal.time_series_data_smt_dtd;
clear ts_aal; % Free memory immediately after extraction


%% calculation of vdfcs

n_subj = 645;

window_sizes = 3:30; % 15-60 secs window roughly
lag = 1;
format = '3D';

% Option 1: Store only speeds and speed_series (RECOMMENDED - saves ~90% memory)
% Comment out if you need dfc_streams
STORE_DFC_STREAMS = false; % Set to true only if you need the full dFC streams

% Initialize master structures to hold all subnetworks
all_subnetworks_results = struct();

% Loop through each subnetwork
for subnet_idx = 1:length(subnet_names)
    subnet_name = subnet_names{subnet_idx};
    subnet_indices = subnetworks.(subnet_name);
    
    fprintf('\n========================================\n');
    fprintf('Processing subnetwork: %s\n', subnet_name);
    fprintf('Regions: %d\n', length(subnet_indices));
    fprintf('========================================\n\n');
    
    % Extract time series for this subnetwork only (subjects × timepoints × regions)
    subnet_time_series = time_series_data(:, :, subnet_indices);
    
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
            
            % Extract this subject's time series for the subnetwork
            % Result: (timepoints × regions) - TS2dFCstream expects this format
            subj_ts = squeeze(subnet_time_series(subj, :, :)); % NO transpose - already correct format
            
            % Create dFC stream and calculate speeds
            dfc_stream = TS2dFCstream(subj_ts, W, lag, format);
            % dfc_stream(isnan(dfc_stream)) = 0;
            
            [speed, speed_ser] = dFC_Speeds(dfc_stream, 1);
            
            % Handle NaN values in both speed and speed_ser
            if isnan(speed)
                speed = 0;
            end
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
    
    % Store results for this subnetwork in master structure
    all_subnetworks_results.(subnet_name).all_dfc_speeds = all_dfc_speeds;
    all_subnetworks_results.(subnet_name).all_speed_series = all_speed_series;
    all_subnetworks_results.(subnet_name).subnet_indices = subnet_indices;
    if STORE_DFC_STREAMS
        all_subnetworks_results.(subnet_name).all_dfc_streams = all_dfc_streams;
    end
    
    fprintf('Completed processing for %s\n', subnet_name);
    
    % Clear subnet-specific variables to free memory
    clear all_dfc_speeds all_speed_series subnet_time_series;
    if STORE_DFC_STREAMS
        clear all_dfc_streams;
    end
end

clear time_series_data W w_idx subj field_name subnet_idx subnet_name subnet_indices;

% Save all subnetwork results to a single file
% give time-stamped filename
timestamp = datestr(now, 'HHMM_ddmmyyyy');
output_filename = ['vDFC_results_suman_smt_dtd_bp_3_30_all_subnetworks_' timestamp '.mat'];
fprintf('Saving all subnetwork results to: %s\n', output_filename);
save(fullfile(output_path, output_filename), 'all_subnetworks_results', '-v7.3');
fprintf('Done! All results saved.\n');

%% Notes

% FIXED: TS2dFCstream expects input as (timepoints × regions)
% The transpose was causing W > number_of_regions to fail because
% the function interpreted regions as timepoints, making windows too large