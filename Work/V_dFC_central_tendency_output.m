
%%%% merge the files %%%%

%% load files
% Window size 3-5 TR
% smt_W3_5 = load("C:\Datasets\Main\vdfc_variables\vdfc_results\vdFC_clear_run\vDFC_results_suman_smt_dtd_bp_W3_5_181427032026.mat");
% movie_W3_5 = load("C:\Datasets\Main\vdfc_variables\vdfc_results\vdFC_clear_run\vDFC_results_suman_movie_dtd_bp_W3_5_181427032026.mat");
% rest_W3_5 = load("C:\Datasets\Main\vdfc_variables\vdfc_results\vdFC_clear_run\vDFC_results_suman_rst_dtd_bp_W3_5_181427032026.mat");

% % Window size 4-20 TR
% smt_W6_20 = load("C:\Datasets\Main\vdfc_variables\vdfc_results\vdFC_clear_run\vDFC_results_suman_smt_dtd_bp_6_20_101329012026.mat");
% rest_W6_20 = load("C:\Datasets\Main\vdfc_variables\vdfc_results\vdFC_clear_run\vDFC_results_suman_rest_dtd_bp_6_20_095929012026.mat");
% movie_W6_20 = load("C:\Datasets\Main\vdfc_variables\vdfc_results\vdFC_clear_run\vDFC_results_suman_movie_dtd_bp_6_20_94629012026.mat");

% % Window size 21-90 TR
% rest_W21_90 = load("C:\Datasets\Main\vdfc_variables\vdfc_results\vdFC_clear_run\vDFC_results_suman_rst_dtd_bp_21_90_174822022026.mat");
% movie_W21_90 = load("C:\Datasets\Main\vdfc_variables\vdfc_results\vdFC_clear_run\vDFC_results_suman_movie_dtd_bp_21_90_164623022026.mat");
% smt_W21_90 = load("C:\Datasets\Main\vdfc_variables\vdfc_results\vdFC_clear_run\vDFC_results_suman_smt_dtd_bp_21_90_112123022026.mat");

% % window size 91-107 TR
% rest_W91_107 = load("C:\Datasets\Main\vdfc_variables\vdfc_results\vdFC_clear_run\vDFC_results_suman_rst_dtd_bp_W91_107_170528032026.mat");
% smt_W91_107 = load("C:\Datasets\Main\vdfc_variables\vdfc_results\vdFC_clear_run\vDFC_results_suman_smt_dtd_bp_W91_107_171428032026.mat");


% %% merge the data

% % Initialize structures for each condition
% rest_vdfc = struct();
% movie_vdfc = struct();
% smt_vdfc = struct();

% % Initialize nested structures for variables
% rest_vdfc.all_dfc_speeds = struct();
% rest_vdfc.all_speed_series = struct();

% movie_vdfc.all_dfc_speeds = struct();
% movie_vdfc.all_speed_series = struct();

% smt_vdfc.all_dfc_speeds = struct();
% smt_vdfc.all_speed_series = struct();

% % Merge REST condition
% % rest 
% for i = 3:107
%     if i <= 5
%         rest_vdfc.all_dfc_speeds.(['W' num2str(i)]) = rest_W3_5.all_dfc_speeds.(['W' num2str(i)]);
%         rest_vdfc.all_speed_series.(['W' num2str(i)]) = rest_W3_5.all_speed_series.(['W' num2str(i)]);
%     elseif i  >= 6 && i <= 20
%         rest_vdfc.all_dfc_speeds.(['W' num2str(i)]) = rest_W6_20.all_dfc_speeds.(['W' num2str(i)]);
%         rest_vdfc.all_speed_series.(['W' num2str(i)]) = rest_W6_20.all_speed_series.(['W' num2str(i)]);
%     elseif i >= 21 && i <= 90
%         rest_vdfc.all_dfc_speeds.(['W' num2str(i)]) = rest_W21_90.all_dfc_speeds.(['W' num2str(i)]);
%         rest_vdfc.all_speed_series.(['W' num2str(i)]) = rest_W21_90.all_speed_series.(['W' num2str(i)]);
%     elseif i >= 91 && i <= 107
%         rest_vdfc.all_dfc_speeds.(['W' num2str(i)]) = rest_W91_107.all_dfc_speeds.(['W' num2str(i)]);
%         rest_vdfc.all_speed_series.(['W' num2str(i)]) = rest_W91_107.all_speed_series.(['W' num2str(i)]);
%     end
% end

% % Merge MOVIE condition
% % for i = 3:90
% %     if i <= 5
% %         movie_vdfc.all_dfc_speeds.(['W' num2str(i)]) = movie_W3_5.all_dfc_speeds.(['W' num2str(i)]);
% %         movie_vdfc.all_speed_series.(['W' num2str(i)]) = movie_W3_5.all_speed_series.(['W' num2str(i)]);
% %     elseif i  >= 6 && i <= 20
% %         movie_vdfc.all_dfc_speeds.(['W' num2str(i)]) = movie_W6_20.all_dfc_speeds.(['W' num2str(i)]);
% %         movie_vdfc.all_speed_series.(['W' num2str(i)]) = movie_W6_20.all_speed_series.(['W' num2str(i)]);
% %     elseif i >= 21 && i <= 90
% %         movie_vdfc.all_dfc_speeds.(['W' num2str(i)]) = movie_W21_90.all_dfc_speeds.(['W' num2str(i)]);
% %         movie_vdfc.all_speed_series.(['W' num2str(i)]) = movie_W21_90.all_speed_series.(['W' num2str(i)]);
% %     end
% % end

% % Merge SMT condition
% for i = 3:107
%     if i <= 5 
%         smt_vdfc.all_dfc_speeds.(['W' num2str(i)]) = smt_W3_5.all_dfc_speeds.(['W' num2str(i)]);
%         smt_vdfc.all_speed_series.(['W' num2str(i)]) = smt_W3_5.all_speed_series.(['W' num2str(i)]);
%     elseif i  >= 6 && i <= 20
%         smt_vdfc.all_dfc_speeds.(['W' num2str(i)]) = smt_W6_20.all_dfc_speeds.(['W' num2str(i)]);
%         smt_vdfc.all_speed_series.(['W' num2str(i)]) = smt_W6_20.all_speed_series.(['W' num2str(i)]);
%     elseif i >= 21 && i <= 90
%         smt_vdfc.all_dfc_speeds.(['W' num2str(i)]) = smt_W21_90.all_dfc_speeds.(['W' num2str(i)]);
%         smt_vdfc.all_speed_series.(['W' num2str(i)]) = smt_W21_90.all_speed_series.(['W' num2str(i)]);
%     elseif i >= 91 && i <= 107
%         smt_vdfc.all_dfc_speeds.(['W' num2str(i)]) = smt_W91_107.all_dfc_speeds.(['W' num2str(i)]);
%         smt_vdfc.all_speed_series.(['W' num2str(i)]) = smt_W91_107.all_speed_series.(['W' num2str(i)]);
%     end
% end

% %% Verify merged structures
% fprintf('\n=== REST vDFC Structure ===\n');
% disp(rest_vdfc);

% fprintf('\n=== MOVIE vDFC Structure ===\n');
% disp(movie_vdfc);

% fprintf('\n=== SMT vDFC Structure ===\n');
% disp(smt_vdfc);

% %% save the files with timestamp in the name
% timestamp = datestr(now, 'HHMMddmmyyyy');
% output_path = "C:/Datasets/Main/vdfc_variables/vdfc_results/vdFC_clear_run";
% save(fullfile(output_path, ['rest_vdfc_3_107_' timestamp '.mat']), '-struct', 'rest_vdfc', '-v7.3');
% % save(fullfile(output_path, ['movie_vdfc_3_107_' timestamp '.mat']), '-struct', 'movie_vdfc', '-v7.3');
% save(fullfile(output_path, ['smt_vdfc_3_107_' timestamp '.mat']), '-struct', 'smt_vdfc', '-v7.3');

%% import the data
% rest_vdfc = load("C:/Datasets/Main/vdfc_variables/vdfc_results/vdFC_clear_run/rest_vdfc_3_107_172228032026.mat");
% movie_vdfc = load("C:/Datasets/Main/vdfc_variables/vdfc_results/vdFC_clear_run/movie_vdfc_3_90_183727032026.mat");
% smt_vdfc = load("C:/Datasets/Main/vdfc_variables/vdfc_results/vdFC_clear_run/smt_vdfc_3_107_172228032026.mat");
% phae randomization incoherent data
rest_vdfc = load("C:\Datasets\Main\vdfc_variables\vdfc_results\vdFC_clear_run\vDFC_results_suman_movie_dtd_bp_phase_rand_incoherent_W3_107_132530032026.mat");
movie_vdfc = load("C:\Datasets\Main\vdfc_variables\vdfc_results\vdFC_clear_run\vDFC_results_suman_movie_dtd_bp_phase_rand_incoherent_W3_107_132530032026.mat");
smt_vdfc = load("C:\Datasets\Main\vdfc_variables\vdfc_results\vdFC_clear_run\vDFC_results_suman_smt_dtd_bp_phase_rand_incoherent_W3_107_182530032026.mat");
% phase randomization coherent data
% rest_vdfc = load("C:\Datasets\Main\vdfc_variables\vdfc_results\vdFC_clear_run\vDFC_results_suman_smt_dtd_bp_phase_rand_coherent_W3_107_185629032026.mat");
% movie_vdfc = load("C:\Datasets\Main\vdfc_variables\vdfc_results\vdFC_clear_run\vDFC_results_suman_movie_dtd_bp_phase_rand_coherent_W3_107_115330032026.mat");
% smt_vdfc = load("C:\Datasets\Main\vdfc_variables\vdfc_results\vdFC_clear_run\vDFC_results_suman_rst_dtd_bp_phase_rand_coherent_W3_107_221729032026.mat");

%% calculate central tendency 

% pool vdfc speeds per subject across three window bins for each condition

window_bins_smt_rst = {3:8, 8:30, 31:107}; % Define window bins 
window_bins_movie = {3:6, 7:24, 25:85}; % Define window bins for movie condition
window_bin_labels = {'Short', 'Medium', 'Long'}; % Corresponding labels for bins
conditions = {'rest', 'movie', 'smt'}; % Define conditions


% Get number of subjects
n_subj = 645;

% Initialize master structure for binned speed series
speed_series_binned = struct();

%% Pool speeds per subject by window type for each condition
for cond_idx = 1:length(conditions)
    cond_name = conditions{cond_idx};
    
    % Select appropriate data and window bins based on condition
    if strcmp(cond_name, 'rest')
        condition_data = rest_vdfc.all_speed_series;
        window_bins = window_bins_smt_rst;
    elseif strcmp(cond_name, 'movie')
        condition_data = movie_vdfc.all_speed_series;
        window_bins = window_bins_movie;
    elseif strcmp(cond_name, 'smt')
        condition_data = smt_vdfc.all_speed_series;
        window_bins = window_bins_smt_rst;
    end
    
    % Initialize condition structure
    speed_series_binned.(cond_name) = struct();
    
    % For each window bin (Short, Medium, Long)
    for bin_idx = 1:length(window_bins)
        bin_label = window_bin_labels{bin_idx};
        window_range = window_bins{bin_idx};
        
        % Initialize cell array for all subjects in this bin
        binned_speeds = cell(n_subj, 1);
        
        % For each subject
        for subj = 1:n_subj
            subject_speeds = [];
            
            % Concatenate speed series for all windows in this bin
            for w = window_range
                field_name = ['W' num2str(w)];
                if isfield(condition_data, field_name) && ~isempty(condition_data.(field_name){subj})
                    subject_speeds = [subject_speeds; condition_data.(field_name){subj}];
                end
            end
            
            binned_speeds{subj} = subject_speeds;
        end
        
        % Store binned data under condition and bin label
        speed_series_binned.(cond_name).(bin_label) = binned_speeds;
    end
    
    fprintf('Completed binning for %s condition\n', cond_name);
end

disp("Speed series binning completed - organized by condition and window type (Short/Medium/Long)");


%% save the binned speed series with timestamp in the name
timestamp = datestr(now, 'HHMMddmmyyyy');
output_path = "C:/Datasets/Main/vdfc_variables/vdfc_results/vdFC_clear_run";
save(fullfile(output_path, ['speed_series_binned_alltasks_PR_incoherent' timestamp '.mat']), 'speed_series_binned', '-v7.3');

%% Calculate median vdFC speeds per subject for each condition and window type

% Initialize structure to store median values
median_speeds = struct();
mean_speeds = struct();
sd_speeds = struct();

% For each condition
for cond_idx = 1:length(conditions)
    cond_name = conditions{cond_idx};
    
    % Initialize structure for this condition
    median_speeds.(cond_name) = struct();
    mean_speeds.(cond_name) = struct();
    sd_speeds.(cond_name) = struct();

    % For each window bin (Short, Medium, Long)
    for bin_idx = 1:length(window_bin_labels)
        bin_label = window_bin_labels{bin_idx};
        
        % Get the binned speed series for this condition and bin
        binned_data = speed_series_binned.(cond_name).(bin_label);
        
        % Initialize array to store median for each subject
        medians = zeros(n_subj, 1);
        means = zeros(n_subj, 1);
        sds = zeros(n_subj, 1);
        
        % Calculate median for each subject
        for subj = 1:n_subj
            speeds = binned_data{subj};
            if ~isempty(speeds)
                medians(subj) = median(speeds);
                means(subj) = mean(speeds);
                sds(subj) = std(speeds);
            else
                medians(subj) = NaN; % Use NaN for empty data
                means(subj) = NaN;
                sds(subj) = NaN;
            end
        end
        
        % Store medians under condition and bin label
        median_speeds.(cond_name).(bin_label) = medians;
        mean_speeds.(cond_name).(bin_label) = means;
        sd_speeds.(cond_name).(bin_label) = sds;
    end
    
    fprintf('Completed median/mean/sd calculation for %s condition\n', cond_name);

end

fprintf('\n=== Summary of Central Tendency Calculations ===\n');
fprintf('Median, mean, and standard deviation speeds calculated per subject for:\n');
fprintf('  - Conditions: rest, movie, smt\n');
fprintf('  - Window types: Short, Medium, Long\n');
fprintf('  - Total subjects: %d\n', n_subj);

% Save the median speeds with timestamp
timestamp = datestr(now, 'HHMMddmmyyyy');
output_path = "C:/Datasets/Main/vdfc_variables/vdfc_results/vdFC_clear_run";
save(fullfile(output_path, ['median_speeds_alltasks_PR_incoherent' timestamp '.mat']), 'median_speeds', '-v7.3');

% Save the mean speeds with timestamp
save(fullfile(output_path, ['mean_speeds_alltasks_PR_incoherent' timestamp '.mat']), 'mean_speeds', '-v7.3');

% Save the standard deviation speeds with timestamp
save(fullfile(output_path, ['sd_speeds_alltasks_PR_incoherent' timestamp '.mat']), 'sd_speeds', '-v7.3');



%%%% Data Converstion and Output %%%%

% export the data as csv files
%% import the median speeds, mean speeds, and sd speeds
% load("C:/Datasets/Main/vdfc_variables/vdfc_results/vdFC_clear_run/sd_speeds_alltasks_200328032026.mat");
% load("C:/Datasets/Main/vdfc_variables/vdfc_results/vdFC_clear_run/mean_speeds_alltasks_200328032026.mat");
% load("C:/Datasets/Main/vdfc_variables/vdfc_results/vdFC_clear_run/median_speeds_alltasks_200328032026.mat");




%% Load demographic data

movie_data = load('C:/Datasets/Main/camcan_preproc_data_suman/movie_sorted.mat');

% Extract participant IDs, ages, and sex
% Assuming columns: 1=ID, 2=sex, 3=age based on your structure
participant_ids = movie_data.movie_sorted(:, 1);
ages = movie_data.movie_sorted(:, 3);
ages = cell2mat(ages); % Convert ages from cell to numeric array


% import sex
sex = readtable('C:/Datasets/Main/camcan_preproc_data_suman/participant_ids_with_demographics_123729032026.csv');
sex = sex.gender; 

%% Create table with all data

% Initialize cell array to store all rows
all_data = {};
row_idx = 1;

% Iterate through each condition
for cond_idx = 1:length(conditions)
    cond_name = conditions{cond_idx};
    
    % Iterate through each window type
    for bin_idx = 1:length(window_bin_labels)
        bin_label = window_bin_labels{bin_idx};
        
        % Get the mean, median, and sd values for this condition and window
        mean_vals = mean_speeds.(cond_name).(bin_label);
        median_vals = median_speeds.(cond_name).(bin_label);
        sd_vals = sd_speeds.(cond_name).(bin_label);
        
        % Iterate through each subject
        for subj = 1:n_subj
            all_data{row_idx, 1} = participant_ids{subj};  % participant
            all_data{row_idx, 2} = ages(subj);               % age
            all_data{row_idx, 3} = sex(subj);                % sex
            all_data{row_idx, 4} = cond_name;                % state (condition)
            all_data{row_idx, 5} = bin_label;                % window
            all_data{row_idx, 6} = mean_vals(subj);          % vdfc_mean
            all_data{row_idx, 7} = median_vals(subj);        % vdfc_median
            all_data{row_idx, 8} = sd_vals(subj);            % vdfc_sd
            
            row_idx = row_idx + 1;
        end
    end
end

% Convert to table
output_table = table(all_data(:, 1), all_data(:, 2), all_data(:, 3), all_data(:, 4), ...
                     all_data(:, 5), all_data(:, 6), all_data(:, 7), all_data(:, 8), ...
                     'VariableNames', {'participant', 'age', 'sex', 'state', 'window', ...
                                      'vdfc_mean', 'vdfc_median', 'vdfc_sd'});

fprintf('\n=== CSV Output Summary ===\n');
fprintf('Total rows: %d\n', height(output_table));
fprintf('Columns: participant, age, sex, state, window, vdfc_mean, vdfc_median, vdfc_sd\n');
disp(head(output_table, 10));
%% save the output table as csv file with timestamp in the name

output_path = "C:/Datasets/Main/vdfc_variables/vdfc_results/vdFC_clear_run";
timestamp = datestr(now, 'HHMMddmmyyyy');
csv_filename = fullfile(output_path, ['vdfc_central_tendency_all_data_PR_incoherent' timestamp '.csv']);

writetable(output_table, csv_filename);

fprintf('\n✓ CSV exported successfully to:\n%s\n', csv_filename);

%% Export to CSV

% output_path = "C:/Datasets/Main/vdfc_variables/vdfc_results/vdFC_clear_run";
% timestamp = datestr(now, 'HHMMddmmyyyy');
% csv_filename = fullfile(output_path, ['vdfc_all_data_' timestamp '.csv']);

% writetable(output_table, csv_filename);

% fprintf('\n✓ CSV exported successfully to:\n%s\n', csv_filename); 
%%
% export participant IDs as a separate csv file
% participant_ids = movie.movie_sorted(:, 1);
% participant_table = table(participant_ids);
% export to csv
output_path_2 = "C:/Datasets/Main/camcan_preproc_data_suman";
% csv_participant_filename = fullfile(output_path_2, ['participant_ids_' timestamp '.csv']);
% writetable(participant_table, csv_participant_filename);

%% export ages as a separate csv file
% ages_table = table(ages);
% timestamp = datestr(now, 'HHMMddmmyyyy');
% csv_ages_filename = fullfile(output_path_2, ['ages_' timestamp '.csv']);
% writetable(ages_table, csv_ages_filename);