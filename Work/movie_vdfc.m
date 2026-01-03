% calculate vdfc speeds for window numbers 4 and 48

n_subj = 645
data =load("Datasets\Main\sumans_data\timeseries_115_suman_movie_dtd.mat");
current_data = data.time_series_data_movie_dtd;

window_sizes = [4, 48]; 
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


% for i=1:5
%     sum(isnan(all_dfc_steams.W3{i}),"all")
% end





%%

% window_num = [4,48];

% field_name = ['W' num2str(window_num)];
% young_speeds_movie = movie_vdfc.all_speed_series_movie.(field_name)(young_mask);
% middle_speeds_movie = movie_vdfc.all_speed_series_movie.(field_name)(middle_mask);
% old_speeds_movie = movie_vdfc.all_speed_series_movie.(field_name)(old_mask);
% very_old_speeds_movie = movie_vdfc.all_speed_series_movie.(field_name)(very_old_mask);

% young_speeds_rest = rst_vdfc.all_speed_series_movie.(field_name)(young_mask);
% middle_speeds_rest = rst_vdfc.all_speed_series_movie.(field_name)(middle_mask);
% old_speeds_rest = rst_vdfc.all_speed_series_movie.(field_name)(old_mask);
% very_old_speeds_rest = rst_vdfc.all_speed_series_movie.(field_name)(very_old_mask);

% young_speeds_smt = smt_vdfc.all_speed_series_movie.(field_name)(young_mask);
% middle_speeds_smt = smt_vdfc.all_speed_series_movie.(field_name)(middle_mask);;
% old_speeds_smt = smt_vdfc.all_speed_series_movie.(field_name)(old_mask);
% very_old_speeds_smt = smt_vdfc.all_speed_series_movie.(field_name)(very_old_mask);

% disp("single window speeds merged");



window_num = 4;

field_name = ['W' num2str(window_num)];
young_speeds_movie = movie_vdfc.(field_name)(young_mask);
middle_speeds_movie = movie_vdfc.(field_name)(middle_mask);
old_speeds_movie = movie_vdfc.(field_name)(old_mask);
very_old_speeds_movie = movie_vdfc.(field_name)(very_old_mask);

% young_speeds_rest = rst_vdfc.W4(young_mask);
% middle_speeds_rest = rst_vdfc.W4(middle_mask);
% old_speeds_rest = rst_vdfc.W4(old_mask);
% very_old_speeds_rest = rst_vdfc.W4(very_old_mask);

% young_speeds_smt = smt_vdfc.W4(young_mask);
% middle_speeds_smt = smt_vdfc.W4(middle_mask);
% old_speeds_smt = smt_vdfc.W4(old_mask);
% very_old_speeds_smt = smt_vdfc.W4(very_old_mask);

% merge speeds into single arrays per group
young_speeds_movie = vertcat(young_speeds_movie{:});
middle_speeds_movie = vertcat(middle_speeds_movie{:});
old_speeds_movie = vertcat(old_speeds_movie{:});
very_old_speeds_movie = vertcat(very_old_speeds_movie{:});

Labels = {'Young Adults (18-35)', 'Middle Elderly (36-50)', 'Middle Late (51-65)', 'Older Adults (66-88)'};
% labels = {'Young (18-44)', 'Middle (45-65)', 'Old (66-88)'};
SpeedsCell_movie = {young_speeds_movie, middle_speeds_movie, old_speeds_movie, very_old_speeds_movie};