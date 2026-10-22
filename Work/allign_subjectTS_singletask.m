%% data imports
rest_scf = load("C:\Users\Swata\Downloads\timeseries_24\timeseries\TS_rest_hcp_bp_2026-09-17_23-02-02.mat");

% Load participant metadata
participant_df = readtable( ...
    "C:\Datasets\participant_data_all.xlsx", ...
    "Sheet", "participant_data");

% Subject IDs in the rest dataset
rest_ids = string(rest_scf.subject_ids(:));

% Match to age table
participant_ids = string(participant_df.Observations);
[has_age, age_idx] = ismember(rest_ids, participant_ids);

ages = nan(numel(rest_ids), 1);
ages(has_age) = participant_df.age(age_idx(has_age));

% Save all relevant fields
rest_only = struct( ...
    "subject_ids", rest_ids, ...
    "age", ages, ...
    "rest_ts", rest_scf.time_series);

save("C:\Datasets\Main\TS_p25ai0202\time_series_1\TS_rest_hcp_scf_with_age_bandpass.mat", ...
    "rest_only", "-v7.3");

fprintf("Saved rest SCF data, subject IDs, and age info for %d subjects.\n", ...
    numel(rest_ids));