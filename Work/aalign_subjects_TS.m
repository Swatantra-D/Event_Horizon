%% data imports

smt_scf = load("C:\Datasets\Main\TS_p25ai0202\time_series_1\TS_smt_scf400_2026-08-18_20-59-41.mat")
movie_scf = load("C:\Datasets\Main\TS_p25ai0202\time_series_1\TS_movie_scf400_2026-08-18_20-07-56.mat")
rest_scf = load("C:\Datasets\Main\TS_p25ai0202\time_series_1\TS_rest_scf_2026-08-18_20-43-43.mat")

% smt_dsk = load("C:\Datasets\Main\TS_p25ai0202\time_series_1\TS_smt_dsk_2026-08-18_17-07-37.mat")
% movie_dsk = load("C:\Datasets\Main\TS_p25ai0202\time_series_1\TS_movie_dsk_2026-08-16_12-31-50.mat")
% rest_dsk = load("C:\Datasets\Main\TS_p25ai0202\time_series_1\TS_rest_dsk_2026-08-18_11-46-59.mat")

% smt_hcp = load("C:\Datasets\Main\TS_p25ai0202\time_series_1\TS_smt_HCP_2026-08-18_18-16-57.mat");
% rest_hcp = load("C:\Datasets\Main\TS_p25ai0202\time_series_1\TS_rest_HCP_2026-08-18_10-48-59.mat");
% movie_hcp = load("C:\Datasets\Main\TS_p25ai0202\time_series_1\TS_movie_HCP_2026-08-15_18-15-51.mat");

% align common subjects across tasks and add age


% Extract the common data fields from each loaded file.
smt_ids = string(smt_scf.subject_ids(:));
rest_ids = string(rest_scf.subject_ids(:));
movie_ids = string(movie_scf.subject_ids(:));
smt_data = smt_scf.time_series;
rest_data = rest_scf.time_series;
movie_data = movie_scf.time_series;

% Keep the subject order from the SMT dataset while finding the intersection.
[has_rest, rest_idx_all] = ismember(smt_ids, rest_ids);
[has_movie, movie_idx_all] = ismember(smt_ids, movie_ids);
common_mask = has_rest & has_movie;
common_subjects = smt_ids(common_mask);
smt_idx = find(common_mask);
rest_idx = rest_idx_all(common_mask);
movie_idx = movie_idx_all(common_mask);

participant_df = readtable( ...
	"C:\Datasets\participant_data_all.xlsx", ...
	"Sheet", "participant_data");
participant_ids = string(participant_df.Observations);
[has_age, age_idx] = ismember(common_subjects, participant_ids);
if ~all(has_age)
	warning("Age data are missing for %d common subjects.", sum(~has_age));
end

ages = nan(numel(common_subjects), 1);
ages(has_age) = participant_df.age(age_idx(has_age));

% The row index is identical across every field in this structure.
aligned_timeseries = struct( ...
	"subject_ids", common_subjects, ...
	"rest_ts", rest_data(rest_idx, :, :), ...
	"movie_ts", movie_data(movie_idx, :, :), ...
	"smt_ts", smt_data(smt_idx, :, :), ...
	"age", ages);

save("C:\Datasets\Main\TS_p25ai0202\time_series_1\TS_scf400_common_subjects.mat", ...
	"aligned_timeseries", "-v7.3");

fprintf("Aligned %d common subjects and saved the new structure.\n", ...
	numel(common_subjects));
