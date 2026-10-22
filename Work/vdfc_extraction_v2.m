% Script to generate vdFC results for movie Desikan data
clear all;

% Paths and files
addpath('C:\Codes\Event_Horizon\dFCwalk-main');
tic;

output_path = 'C:\Datasets\Main\vdfc_variables\vdfc_results\vdFC_clear_run';
input_file = 'C:\Datasets\Main\TS_p25ai0202\time_series_1\TS_rest_hcp_with_age_bandpass.mat';
input_data = load(input_file);
time_series_data = input_data.rest_only.rest_ts;
clear input_data;
disp('Rest data loaded successfully.');

% remove roi 1 and 36 from the time series data for desikan atlas only
% time_series_data(:, :, [1, 36]) = []; % Remove ROI 1 and 36 from the time series data
% size(time_series_data)

% Calculation of vDFCs
n_subj = size(time_series_data, 1);
window_sizes = 3:107;
lag = 1;
format = '3D';
STORE_DFC_STREAMS = false;

all_dfc_speeds = struct();
all_speed_series = struct();
if STORE_DFC_STREAMS
    all_dfc_streams = struct();
end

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
    fprintf('Processing W = %d (%d/%d)\n', W, w_idx, length(window_sizes));

    for subj = 1:n_subj
        subj_ts = squeeze(time_series_data(subj, :, :));
        subj_ts(isnan(subj_ts)) = 0;
        dfc_stream = TS2dFCstream(subj_ts, W, lag, format);
        dfc_stream(isnan(dfc_stream)) = 0;
        [speed, speed_ser] = dFC_Speeds(dfc_stream, 1);
        speed_ser(isnan(speed_ser)) = 0;

        all_dfc_speeds.(field_name)(subj) = speed;
        all_speed_series.(field_name){subj} = speed_ser;
        if STORE_DFC_STREAMS
            all_dfc_streams.(field_name){subj} = dfc_stream;
        end

        clear subj_ts dfc_stream speed speed_ser;
    end
end

merged_structure = struct();
merged_structure.all_dfc_speeds = all_dfc_speeds;
merged_structure.all_speed_series = all_speed_series;
if STORE_DFC_STREAMS
    merged_structure.all_dfc_streams = all_dfc_streams;
end

if ~exist(output_path, 'dir')
    mkdir(output_path);
end
time = datestr(now, 'HHMMddmmyyyy');
output_file = fullfile(output_path, ['vdFC_results_RH_W3_107_npo_bp_20sub' num2str(time) '.mat']);
save(output_file, '-struct', 'merged_structure', '-v7.3');
fprintf('Results saved to %s\n', output_file);
fprintf('Total Time: %.2f minutes\n', toc / 60);