%% loading data and all


% Script to generate dFC streams for all subjects
clear all; close all; clc;

%% time series


%% calculation of vdfcs

n_subj = 30;

window_sizes = 3:8; % 15-60 secs window roughly
current_data = movie_aal_dtd.time_series_data_detrended;
time_seires_data = current_data;
lag = 1;
format = '3D';
all_dfc_speeds = struct();
all_speed_series = struct();
all_dfc_steams = struct();

for w_idx = 1:length(window_sizes)
    W = window_sizes(w_idx);
    fprintf('Processing window size W = %d\n', W);
    % Initialize arrays to store results
    dfc_speeds = zeros(n_subj, 1);
    speed_series = cell(n_subj, 1);
    dfc_streams = cell(n_subj,1);
    for subj = 1:n_subj
                % Extract this subject's time series
                % subj_ts = current_data{subj};
                subj_ts = squeeze(current_data(subj, :, :));
                
                % Create dFC stream and calculate speeds
                dfc_stream = TS2dFCstream(subj_ts, W, lag, format);
                [dfc_speeds(subj), speed_series{subj}] = dFC_Speeds(dfc_stream, 1);
                % dfc_streams{subj} = dfc_stream;

     end
     % Store results for this window size
     field_name = ['W' num2str(W)];
     all_dfc_speeds.(field_name) = dfc_speeds;
     all_speed_series.(field_name) = speed_series;
     all_dfc_steams.(field_name) = dfc_streams;
end


for i=1:5
    sum(isnan(all_dfc_steams.W3{i}),"all")
end

%% check nans in dFC streams, speed_series, dFC_speeds
% Check for NaN values in dFC streams
for w_idx = 1:length(window_sizes)

    W = window_sizes(w_idx);
    field_name = ['W' num2str(W)];
    dfc_streams = all_dfc_steams.(field_name);
    speed_series = all_speed_series.(field_name);
    dfc_speeds = all_dfc_speeds.(field_name);
    
    for subj = 1:n_subj
        % Check dFC stream for NaNs
        if any(isnan(dfc_streams{subj}(:)))
            fprintf('NaN detected in dFC stream for subject %d, window size W=%d\n', subj, W);
        end
        
        % Check speed series for NaNs
        if any(isnan(speed_series{subj}(:)))
            fprintf('NaN detected in speed series for subject %d, window size W=%d\n', subj, W);
        end
        
        % Check dFC speeds for NaNs
        if isnan(dfc_speeds(subj))
            fprintf('NaN detected in dFC speeds for subject %d, window size W=%d\n', subj, W);
        end
    end
end
 
% %% 
% % Create a logical matrix indicating NaN values
% current_data = movie_aal.movie_sorted(:,2);
% 
% for i=1:645
%     % nanlogical array
%     nanLogical = isnan(current_data{i});   
%     % Count the number of NaN values
%     nanCount = sum(nanLogical, 'all');
%     % Display the count of NaN values
%     % fprintf('Number of NaN values in the matrix: %d\n', nanCount);
%     % Optionally, display the indices of NaN values
%     [nanRow, nanCol] = find(nanLogical);
%     % disp('Indices of NaN values:');
%     % disp([nanRow, nanCol]);
%     if nanCount > 0
%         disp("NaN was found for ts of sub: ");
%         disp(i);
%     end
% end

%% timesereis data check nans
 
% Initialize sum variable
total_sum = 0;

% Loop through each row and sum the values, ignoring NaNs
for i = 1:length(time_series_data)
    total_sum = total_sum + sum(time_series_data(i,:), 'omitnan');
end

% Display the total sum
disp(total_sum);
%% save the results

% Merge the structures into a single structure
merged_structure = struct();
merged_structure.all_dfc_speeds = all_dfc_speeds;
merged_structure.all_speed_series = all_speed_series;
merged_structure.all_dfc_steams = all_dfc_steams;

% Export the merged structure to a .mat file
save('merged_data.mat', 'merged_structure');