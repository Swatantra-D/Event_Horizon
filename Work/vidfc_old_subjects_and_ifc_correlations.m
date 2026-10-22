%% Extract vdFC streams and adjacent-time iFC correlations
% Computes phase-based iFC streams for five subjects, derives vdFC speeds,
% and correlates each iFC matrix with the subsequent matrix.

clear; close all; clc;

%% Paths and input settings
addpath("C:\Codes\Event_Horizon\dFCwalk-main");

input_file = "C:\Datasets\Main\TS_p25ai0202\time_series_1\TS_HCP_common_subjects.mat";
data = load(input_file);
movie = data.aligned_timeseries.movie_ts;
smt = data.aligned_timeseries.smt_ts;
rest = data.aligned_timeseries.rest_ts;

output_path = "C:\Datasets\Main\vdfc_variables\vdfc_results\old_subjects";


if ~exist(output_path, 'dir')
    mkdir(output_path);
end

%% Load time-series data
loaded_data = load(input_file, input_variable);
if ~isfield(loaded_data, input_variable)
    error('Variable "%s" was not found in %s.', input_variable, input_file);
end

time_series_data = loaded_data.(input_variable);
n_subjects_available = size(time_series_data, 1);
if iscell(time_series_data)
    n_subjects_available = numel(time_series_data);
end
if max(subject_indices) > n_subjects_available
    error('Requested subject index exceeds the %d available subjects.', n_subjects_available);
end

fprintf('Loaded %d subjects from %s.\n', n_subjects_available, input_file);

%% Determine dimensions from the first requested subject
first_bold = get_subject_time_series(time_series_data, subject_indices(1));
[first_timepoints, n_areas] = size(first_bold);

n_selected = numel(subject_indices);
iFC_streams = cell(n_selected, 1);
subsequent_iFC_correlations = cell(n_selected, 1);

%% Extract iFC for each selected subject
for selected_subject = 1:n_selected
    subject_index = subject_indices(selected_subject);
    BOLD = get_subject_time_series(time_series_data, subject_index);

    if ~isequal(size(BOLD), [first_timepoints, n_areas])
        error('Subject %d has dimensions %s; expected [%d %d].', ...
            subject_index, mat2str(size(BOLD)), first_timepoints, n_areas);
    end

    % Demean each region across time before estimating the analytic phase.
    BOLD = BOLD - mean(BOLD, 1, 'omitnan');
    phase_BOLD = angle(hilbert(BOLD))';

    iFC_stream = zeros(n_areas, n_areas, first_timepoints, 'single');
    for timepoint = 1:first_timepoints
        phase_difference = abs(phase_BOLD(:, timepoint) - phase_BOLD(:, timepoint)');
        phase_difference(phase_difference > pi) = ...
            2 * pi - phase_difference(phase_difference > pi);

        iFC_matrix = cos(phase_difference);
        iFC_matrix(isnan(iFC_matrix)) = 0;
        iFC_stream(:, :, timepoint) = single(iFC_matrix);
    end

    % Use unique undirected edges for matrix-to-matrix correlations.
    edge_indices = triu(true(n_areas), 1);
    edge_stream = reshape(iFC_stream, n_areas * n_areas, first_timepoints);
    edge_stream = edge_stream(edge_indices(:), :);

    adjacent_correlations = zeros(first_timepoints - 1, 1, 'single');
    for timepoint = 1:(first_timepoints - 1)
        adjacent_correlations(timepoint) = single(corr( ...
            double(edge_stream(:, timepoint)), ...
            double(edge_stream(:, timepoint + 1)), ...
            'Rows', 'pairwise'));
    end
    adjacent_correlations(isnan(adjacent_correlations)) = 0;

    iFC_streams{selected_subject} = iFC_stream;
    subsequent_iFC_correlations{selected_subject} = adjacent_correlations;

    fprintf('Processed subject %d (%d/%d).\n', ...
        subject_index, selected_subject, n_selected);
end

%% plot time x time correlation matrix for the first subject
first_subject_iFC = iFC_streams{1};

figure;
imagesc(first_subject_iFC(:,:,1));
title('iFC for First Subject');
xlabel('Region');
ylabel('Region');
colorbar;


%% Save extracted streams and correlation results
timestamp = char(datetime("now", 'Format', 'yyyyMMdd_HHmmss'));
output_file = fullfile(output_path, ...
    ['vidFC_old_subjects_ifc_correlations_' timestamp '.mat']);
save(output_file, 'subject_indices', 'iFC_streams', ...
    'vidFC_typical_speed', 'vidFC_speed_series', ...
    'subsequent_iFC_correlations', '-v7.3');

fprintf('Saved vdFC and iFC correlation results to:\n%s\n', output_file);

%% Local helper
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
