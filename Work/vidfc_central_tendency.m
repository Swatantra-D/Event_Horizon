%% merge the files %%
clc; 
clear;

% load files
% Load new desikan atlas data
output_path = "C:\Datasets\Main\vdfc_variables\vdfc_results\vdFC_clear_run";
rest_vdfc = load("C:\Datasets\Main\vdfc_variables\vdfc_results\vdFC_clear_run\vidFC_HCP_rest_20260821_011038.mat");
movie_vdfc = load("C:\Datasets\Main\vdfc_variables\vdfc_results\vdFC_clear_run\vidFC_HCP_movie_20260821_005918.mat");
smt_vdfc = load("C:\Datasets\Main\vdfc_variables\vdfc_results\vdFC_clear_run\vidFC_HCP_smt_20260821_011633.mat");
cd('C:\Datasets\Main\TS_p25ai0202\time_series_1');
% Load Subject ID Files (Different sequences and counts)
rest_ts = load("TS_rest_HCP_2026-08-18_10-48-59.mat");
movie_ts = load("TS_movie_HCP_2026-08-15_18-15-51.mat");
smt_ts = load("TS_smt_HCP_2026-08-18_18-16-57.mat");
rest_ids = rest_ts.subject_ids; 
movie_ids = movie_ts.subject_ids;
smt_ids = smt_ts.subject_ids;

%% Define Conditions
conditions = {'rest', 'movie', 'smt'};

timestamp = datestr(now, 'HHMMddmmyyyy');

%% Independent Processing per Condition
for cond_idx = 1:length(conditions)
    cond_name = conditions{cond_idx};
    
    % Dynamic assignment based on the specific condition
    if strcmp(cond_name, 'rest')
        condition_data = rest_vdfc.all_speed_series;
        sub_ids = rest_ids;
    elseif strcmp(cond_name, 'movie')
        condition_data = movie_vdfc.all_speed_series;
        sub_ids = movie_ids;
    elseif strcmp(cond_name, 'smt')
        condition_data = smt_vdfc.all_speed_series;
        sub_ids = smt_ids;
    end
    
    % Determine subject count dynamically for this condition
    n_subj = length(sub_ids);
    fprintf('\n=== Processing %s condition (%d subjects) ===\n', upper(cond_name), n_subj);
    
    % Calculate central-tendency metrics from each subject's full speed series.
    means = NaN(n_subj, 1);
    medians = NaN(n_subj, 1);
    sds = NaN(n_subj, 1);

    for subj = 1:n_subj
        speeds = condition_data{subj};
        if ~isempty(speeds)
            speeds = speeds(isfinite(speeds));
            if ~isempty(speeds)
                means(subj) = mean(speeds);
                medians(subj) = median(speeds);
                sds(subj) = std(speeds);
            end
        end
    end

    % Create one row per subject; no window column is needed.
    output_table = table( ...
        sub_ids(:), ...
        repmat({cond_name}, n_subj, 1), ...
        means, ...
        medians, ...
        sds, ...
        'VariableNames', {'ID', 'condition', 'vdfc_mean', 'vdfc_median', 'vdfc_sd'});
    
    % Export condition-specific CSV file
    csv_filename = fullfile(output_path, ['vidfc_central_tendency_' cond_name '_' timestamp '.csv']);
    writetable(output_table, csv_filename);
    
    fprintf('✓ CSV exported successfully (%d rows) to:\n%s\n', height(output_table), csv_filename);
end