vdfc = load("C:\Datasets\Main\vdfc_variables\vdfc_results\vdFC_clear_run\viDFC_HCP_movie_20260820_235416.mat");
data = load("C:\Datasets\Main\TS_p25ai0202\time_series_1\TS_movie_HCP_2026-08-15_18-15-51.mat");
sub_ids = data.subject_ids;

% Load participant ages
participant_df = readtable( ...
    'C:\Datasets\participant_data_all.xlsx', ...
    'Sheet', 'participant_data');

participant_df = participant_df(:, {'Observations', 'age'});

% Convert IDs to strings for reliable matching
subject_ids_str = strtrim(string(sub_ids));
participant_ids_str = strtrim(string(participant_df.Observations));

% Match ages to subject IDs
[is_matched, participant_idx] = ismember( ...
    subject_ids_str, participant_ids_str);

sub_age = NaN(numel(subject_ids_str), 1);
sub_age(is_matched) = participant_df.age(participant_idx(is_matched));

% Extract vdFC speeds
dfc_speeds = double(vdfc.all_dfc_speeds(:));

% Check dimensions
if numel(dfc_speeds) ~= numel(sub_age)
    error('Number of vdFC speeds and ages do not match.');
end

% Remove subjects without age or vdFC speed
valid = isfinite(sub_age) & isfinite(dfc_speeds);

fprintf('Total subjects: %d\n', numel(sub_ids));
fprintf('Matched subjects: %d\n', sum(is_matched));
fprintf('Subjects used for correlation: %d\n', sum(valid));

% Correlate age with vdFC speed
[r, p] = corr(dfc_speeds(valid), sub_age(valid), ...
    'Type', 'Pearson', ...
    'Rows', 'complete');

fprintf('Pearson correlation: r = %.4f, p = %.4g\n', r, p);

% Create aligned output table
age_speed_table = table( ...
    subject_ids_str, ...
    dfc_speeds, ...
    sub_age, ...
    is_matched, ...
    'VariableNames', {'SubjectID', 'vdFC_Speed', 'Age', 'AgeMatched'});

% scatter plot
figure;
scatter(sub_age(valid), dfc_speeds(valid), 35, 'filled');
xlabel('Age');
ylabel('vdFC speed');
% show correlation line
hold on;
x_fit = linspace(min(sub_age(valid)), max(sub_age(valid)), 100);
y_fit = polyval(polyfit(sub_age(valid), dfc_speeds(valid), 1), x_fit);
plot(x_fit, y_fit, 'r-', 'LineWidth', 2);
title(sprintf('Age vs vdFC speed: r = %.3f, p = %.4g', r, p));
grid on;

%% output a csv with subject ids, ages, and all_dfc_speeds
output_csv_path = 'C:\Datasets\Main\vdfc_variables\vdfc_results\vdFC_clear_run\age_vidFC_speed_correlation.csv';
writetable(age_speed_table, output_csv_path);
