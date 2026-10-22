%% Recreate Figure 2: angular-distance temporal stability across age
% Reproduces the paper's 3 x 3 Figure 2B temporal-stability matrix panel:
% rows = Young, Middle, Old; columns = Rest, Movie, SMT.
% Each entry is the largest principal angle between the first K PCA
% components of two instantaneous phase-coherence dFC matrices.

clear; close all; clc;

%% Input settings
input_file = "C:\Datasets\Main\TS_p25ai0202\time_series_1\TS_HCP_common_subjects.mat";
output_dir = "C:\Datasets\Main\vdfc_variables\vdfc_results\figure2_recreation";
participant_file = "C:\Datasets\participant_data_all.xlsx";
participant_sheet = "participant_data";
K = 3;                         % Number of dominant dFC components
max_subjects_per_group = 20;  % Select 30 subjects from each age group
save_results = true;

% Use the same age ranges as the paper.
age_group_names = ["Young", "Middle", "Old"];
age_ranges = [18 44; 45 65; 66 88];
condition_names = ["Rest", "Movie", "SMT"];
condition_fields = ["rest_ts", "movie_ts", "smt_ts"];

%% Load aligned time series
if ~isfile(input_file)
    error('Input file not found: %s', input_file);
end

data = load(input_file);
if ~isfield(data, 'aligned_timeseries')
    error('Expected variable "aligned_timeseries" was not found in %s.', input_file);
end
aligned = data.aligned_timeseries;

% Subject IDs may be stored at the top level or inside aligned_timeseries.
subject_ids = get_optional_field(data, 'subject_ids', []);
if isempty(subject_ids)
    subject_ids = get_optional_field(aligned, 'subject_ids', []);
end

%% Load ages and align them to the time-series order
ages = get_optional_field(aligned, 'age', []);
if ~isempty(ages)
    ages = double(ages(:));
elseif ~isempty(subject_ids) && isfile(participant_file)
    participant_table = readtable(participant_file, 'Sheet', participant_sheet);
    participant_ids = string(participant_table.Observations);
    subject_ids = strtrim(string(subject_ids(:)));
    [is_matched, participant_index] = ismember(subject_ids, strtrim(participant_ids));
    ages = NaN(numel(subject_ids), 1);
    ages(is_matched) = participant_table.age(participant_index(is_matched));
else
    % If the MAT file has no IDs, provide ages in the same order manually.
    ages = get_optional_field(data, 'ages', []);
    if isempty(ages)
        error(['Could not align ages. Add subject_ids to the MAT file, or set ', ...
            'ages manually in this script.']);
    end
    ages = double(ages(:));
end

%% Compute and average angular-distance matrices by age group
stability_by_group = cell(numel(age_group_names), numel(condition_names));
subjects_used = zeros(numel(age_group_names), numel(condition_names));

for condition_index = 1:numel(condition_fields)
    condition_data = aligned.(condition_fields(condition_index));
    n_subjects = count_subjects(condition_data);
    if numel(ages) ~= n_subjects
        error('%s has %d subjects, but ages contain %d entries.', ...
            condition_names(condition_index), n_subjects, numel(ages));
    end

    for group_index = 1:numel(age_group_names)
        group_subjects = find(ages >= age_ranges(group_index, 1) & ...
            ages <= age_ranges(group_index, 2));
        group_subjects = group_subjects(isfinite(ages(group_subjects)));
        if isfinite(max_subjects_per_group)
            group_subjects = group_subjects(1:min(max_subjects_per_group, numel(group_subjects)));
        end

        group_matrices = cell(numel(group_subjects), 1);
        for subject_counter = 1:numel(group_subjects)
            subject_index = group_subjects(subject_counter);
            BOLD = get_subject_time_series(condition_data, subject_index);
            group_matrices{subject_counter} = angular_stability_matrix(BOLD, K);
        end
        disp(['Computed angular-distance matrices for ' num2str(numel(group_subjects)) ...
            ' subjects in group "' age_group_names(group_index) '" for condition "' ...
            condition_names(condition_index) '".']);

        if ~isempty(group_matrices)
            stability_by_group{group_index, condition_index} = mean( ...
                cat(3, group_matrices{:}), 3, 'omitnan');
            subjects_used(group_index, condition_index) = numel(group_matrices);
        end
    end
    disp(['Finished processing condition "' condition_names(condition_index) '".']);
end

%% Plot Figure 2B: 3 x 3 angular-distance matrices
figure('Color', 'w', 'Position', [80 80 1500 1000]);
tiledlayout(3, 3, 'TileSpacing', 'compact', 'Padding', 'compact');

all_values = cell2mat(cellfun(@(x) x(:), stability_by_group(~cellfun(@isempty, stability_by_group)), ...
    'UniformOutput', false));
% Principal angles range from 0 to pi/2. Use one scale across all panels
% so colors remain comparable between age groups and conditions.
color_limits = [0 pi / 2];
figure_colormap = turbo(256);
colormap(figure_colormap);

for group_index = 1:numel(age_group_names)
    for condition_index = 1:numel(condition_names)
        nexttile;
        stability_matrix = stability_by_group{group_index, condition_index};
        if isempty(stability_matrix)
            axis off;
            title(sprintf('%s - %s\n(no data)', age_group_names(group_index), ...
                condition_names(condition_index)));
            continue;
        end
        imagesc(stability_matrix);
        axis image;
        clim(color_limits);
        hold on;
        plot([1 size(stability_matrix, 2)], [1 size(stability_matrix, 1)], ...
            'w-', 'LineWidth', 0.8);
        hold off;
        title(sprintf('%s - %s (n=%d)', age_group_names(group_index), ...
            condition_names(condition_index), subjects_used(group_index, condition_index)));
        xlabel('Time');
        ylabel('Time');
    end
end

cb = colorbar;
cb.Layout.Tile = 'east';
cb.Label.String = 'Principal angle (radians)';
cb.Ticks = [0 pi/8 pi/4 3*pi/8 pi/2];
cb.TickLabels = {'0', '\pi/8', '\pi/4', '3\pi/8', '\pi/2'};
sgtitle('Figure 2B recreation: angular-distance temporal stability (30 subjects per age group)');

if save_results
    if ~isfolder(output_dir)
        mkdir(output_dir);
    end
    saveas(gcf, fullfile(output_dir, 'figure2B_angular_stability_30_per_group.png'));
    save(fullfile(output_dir, 'figure2_angular_stability.mat'), ...
        'stability_by_group', 'subjects_used', 'age_group_names', ...
        'condition_names', 'age_ranges', 'K', '-v7.3');
end

%% Optional example instantaneous phase-coherence dFC matrix
example_condition = 1;
example_subject = find(ages >= age_ranges(1, 1) & ages <= age_ranges(1, 2), 1, 'first');
if ~isempty(example_subject)
    example_BOLD = get_subject_time_series(aligned.(condition_fields(example_condition)), example_subject);
    example_dfc = phase_coherence_matrix(example_BOLD, 1);
    figure('Color', 'w');
    imagesc(example_dfc);
    axis image;
    colormap(flipud(gray(256)));
    clim([-1 1]);
    colorbar;
    xlabel('Brain areas');
    ylabel('Brain areas');
    title(sprintf('Example phase-coherence dFC (%s, t = 1)', condition_names(example_condition)));
    if save_results
        saveas(gcf, fullfile(output_dir, 'figure2_example_dfc_matrix.png'));
    end
end

fprintf('Figure 2 recreation complete.\n');

%% Local functions
function matrix = angular_stability_matrix(BOLD, K)
    BOLD = double(BOLD);
    BOLD = BOLD - mean(BOLD, 1, 'omitnan');
    phase = angle(hilbert(BOLD));
    n_timepoints = size(BOLD, 1);
    n_areas = size(BOLD, 2);
    subspaces = cell(n_timepoints, 1);

    for timepoint = 1:n_timepoints
        phase_vector = phase(timepoint, :);
        dFC = cos(phase_vector' - phase_vector);
        dFC(~isfinite(dFC)) = 0;
        [left_vectors, ~, ~] = svd(dFC, 'econ');
        subspaces{timepoint} = left_vectors(:, 1:min(K, n_areas));
    end

    matrix = zeros(n_timepoints, n_timepoints, 'single');
    for first_timepoint = 1:n_timepoints
        for second_timepoint = first_timepoint:n_timepoints
            angle_value = subspace(subspaces{first_timepoint}, subspaces{second_timepoint});
            matrix(first_timepoint, second_timepoint) = single(angle_value);
            matrix(second_timepoint, first_timepoint) = single(angle_value);
        end
    end
end

function dFC = phase_coherence_matrix(BOLD, timepoint)
    BOLD = double(BOLD);
    BOLD = BOLD - mean(BOLD, 1, 'omitnan');
    phase = angle(hilbert(BOLD));
    phase_vector = phase(timepoint, :);
    dFC = cos(phase_vector' - phase_vector);
    dFC(~isfinite(dFC)) = 0;
end

function BOLD = get_subject_time_series(time_series_data, subject_index)
    if iscell(time_series_data)
        BOLD = time_series_data{subject_index};
    else
        BOLD = squeeze(time_series_data(subject_index, :, :));
    end
    if size(BOLD, 1) < size(BOLD, 2)
        BOLD = BOLD';
    end
end

function n_subjects = count_subjects(time_series_data)
    if iscell(time_series_data)
        n_subjects = numel(time_series_data);
    else
        n_subjects = size(time_series_data, 1);
    end
end

function value = get_optional_field(structure, field_name, default_value)
    if isstruct(structure) && isfield(structure, field_name)
        value = structure.(field_name);
    else
        value = default_value;
    end
end