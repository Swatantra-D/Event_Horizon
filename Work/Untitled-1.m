%% Select 30 young, middle-aged, and old subjects
clear; close all; clc;
rng("shuffle");

data = load("C:\Datasets\Main\TS_p25ai0202\time_series_1\TS_Dsk_common_subjects.mat");
aligned = data.aligned_timeseries;

subject_ids = string(aligned.subject_ids(:));
ages = double(aligned.age(:));

% Add the BIDS prefix if the MAT file stores IDs as CCxxxxxx.
without_prefix = ~startsWith(subject_ids, "sub-");
subject_ids(without_prefix) = "sub-" + subject_ids(without_prefix);

group_names = ["young", "middle", "old"];
group_ranges = [18 44; 48 55; 77 85];
n_per_group = 30;
output_dir = fullfile(pwd, "selected_subjects");
if ~exist(output_dir, "dir")
	mkdir(output_dir);
end

for group_idx = 1:numel(group_names)
	group_mask = ages >= group_ranges(group_idx, 1) & ...
		ages <= group_ranges(group_idx, 2) & ~isnan(ages);
	candidate_idx = find(group_mask);

	if numel(candidate_idx) < n_per_group
		error("Only %d valid subjects found for %s; 30 are required.", ...
			numel(candidate_idx), group_names(group_idx));
	end

	candidate_table = table(ages(candidate_idx), subject_ids(candidate_idx), ...
		candidate_idx, 'VariableNames', {'age', 'subject_id', 'index'});
	candidate_table = sortrows(candidate_table, {'age', 'subject_id'});
	if group_names(group_idx) == "young"
		% Select the first 30 young subjects after sorting by age and ID.
		selected = candidate_table(1:n_per_group, :);
	else
		% Randomly sample 30 subjects from the middle or old age range.
		random_idx = randperm(height(candidate_table), n_per_group);
		selected = candidate_table(random_idx, :);
	end

	output_file = fullfile(output_dir, group_names(group_idx) + "_subjects.txt");
	writelines(selected.subject_id, output_file);
	fprintf('%s: selected ages %.1f-%.1f, written to %s\n', ...
		group_names(group_idx), min(selected.age), max(selected.age), output_file);
end

selected_summary = table();
for group_idx = 1:numel(group_names)
	ids = readlines(fullfile(output_dir, group_names(group_idx) + "_subjects.txt"));
	ids(ids == "") = [];
	id_idx = ismember(subject_ids, ids);
	selected_summary = [selected_summary; table( ...
		repmat(group_names(group_idx), sum(id_idx), 1), subject_ids(id_idx), ...
		ages(id_idx), 'VariableNames', {'group', 'subject_id', 'age'})]; %#ok<AGROW>
end
writetable(selected_summary, fullfile(output_dir, "selected_subjects_summary.csv"));