%% loading data and all

% Script to generate dFC streams for all subjects
clear all; close all; clc;

% paths and files
addpath("C:\Codes\Event_Horizon\dFCwalk-main");

output_path = "C:\Datasets\Main\vdfc_variables\vdfc_results\vdFC_clear_run";

% data loads
% data = load("C:\Datasets\Main\TS_p25ai0202\time_series_1\TS_movie_HCP_2026-08-15_18-15-51.mat");
% data = load("C:\Datasets\Main\TS_p25ai0202\time_series_1\TS_rest_HCP_2026-08-18_10-48-59.mat");
% data = load("C:\Datasets\Main\TS_p25ai0202\time_series_1\TS_smt_HCP_2026-08-18_18-16-57.mat");
% time_series_data = data.TS_smt_HCP;
subject_ids = data.subject_ids;
disp(['Loaded time series data with dimensions: ' num2str(size(time_series_data))]);
clear data;
% calculation of vdfcs

% TR = 1.97; % repetition time of the fMRI acquisition
% TR = 2.47; % repetition time of the fMRI acquisition
n_Subjects = size(time_series_data, 1);
disp(['Number of subjects: ' num2str(n_Subjects)]);
[Tmax, N_areas] = size(squeeze(time_series_data(1,:,:)));

if ~exist('subject_ids', 'var') || isempty(subject_ids)
    subject_ids = (1:n_Subjects)';
elseif numel(subject_ids) ~= n_Subjects
    warning('subject_ids length (%d) does not match n_Subjects (%d). Falling back to 1:n_Subjects.', numel(subject_ids), n_Subjects);
    subject_ids = (1:n_Subjects)';
else
    subject_ids = subject_ids(:);
end

% Preallocate minimal storage
all_dfc_speeds = zeros(n_Subjects, 1, 'single');
all_speed_series = cell(n_Subjects, 1);
mc_matrix = cell(n_Subjects, 1);

% Memory-safe MC settings
max_full_mc_bytes = 10 * 1024^3; % 10 GB soft threshold
top_k_links_for_compact_mc = 4000;

% timestamp for output files
timestamp = datestr(now, 'yyyymmdd_HHMMSS');

% calculate vidFC and iFC streams for all subjects
fprintf('Processing %d subjects...\n', n_Subjects);

for s = 1:n_Subjects
    % Get BOLD signals for this subject
    BOLD = squeeze(time_series_data(s, :, :));
    
    % Demean and calculate phases (vectorized)
    % BOLD = BOLD - mean(BOLD, 1);
    Phase_BOLD = angle(hilbert(BOLD))'; % N_areas c T_max
    
    % Calculate iFC stream using vectorized phase coherence
    % Store as 3D matrix (N_areas x N_areas x Tmax) as required by dFC_Speeds
    iFC_stream = zeros(N_areas, N_areas, Tmax, 'single');
    
    for t = 1:Tmax
        % Vectorized phase difference calculation
        phase_diff = abs(Phase_BOLD(:, t) - Phase_BOLD(:, t)');
        phase_diff(phase_diff > pi) = 2*pi - phase_diff(phase_diff > pi);
        iFC = cos(phase_diff);
        iFC(isnan(iFC)) = 0;
        
        % Store the full matrix (region x region format)
        iFC_stream(:, :, t) = iFC;
    end

    % Calculate vdFC speed from iFC stream
    [speed, speed_ser] = dFC_Speeds(iFC_stream, 1);
    speed_ser(isnan(speed_ser)) = 0;

    % Calculate subject-level metaconnectivity matrix from iFC stream.
    % Use compact mode automatically if full MC would be too large.
    total_links = N_areas * (N_areas - 1) / 2;
    MCsize = N_areas * (N_areas - 1);
    estimated_full_mc_bytes = double(MCsize) * double(MCsize) * 8;

    if estimated_full_mc_bytes <= max_full_mc_bytes
        MC = dFCstream2MC(iFC_stream, 0);
        mc_matrix{s} = single(MC);
    else
        FCstr = Matrix2Vec(iFC_stream); % links x time
        link_var = var(double(FCstr), 0, 2);
        k = min(top_k_links_for_compact_mc, total_links);
        [~, order_idx] = sort(link_var, 'descend');
        selected_link_indices = order_idx(1:k);
        compact_mc = corr(double(FCstr(selected_link_indices, :))');

        compact_struct = struct();
        compact_struct.mode = 'compact_top_var_links';
        compact_struct.nregions = N_areas;
        compact_struct.total_links = total_links;
        compact_struct.selected_link_indices = selected_link_indices;
        compact_struct.compact_mc = single(compact_mc);
        mc_matrix{s} = compact_struct;

        if s == 1
            fprintf('Using compact MC mode: top %d/%d links per subject\n', k, total_links);
        end
    end
    
    % Store results
    all_dfc_speeds(s) = speed;
    all_speed_series{s} = speed_ser;
    
    
    % Clear immediately
    clear BOLD Phase_BOLD iFC_stream speed speed_ser MC total_links MCsize estimated_full_mc_bytes FCstr link_var k order_idx selected_link_indices compact_mc compact_struct;
    
    if mod(s, 50) == 0 || s == n_Subjects
        fprintf('  Processed %d/%d subjects\n', s, n_Subjects);
    end
end

% Save results
fprintf('Saving results...\n');
save(fullfile(output_path, ['vidFC_HCP_smt_' timestamp '.mat']), ...
    'subject_ids', 'all_dfc_speeds', 'all_speed_series', '-v7.3');
save(fullfile(output_path, ['MC_HCP_smt_' timestamp '.mat']), ...
    'subject_ids', 'mc_matrix', '-v7.3');
fprintf('vidFC streams saved to: %s\n', fullfile(output_path, ['vidFC_HCP_smt_' timestamp '.mat']));
fprintf('MC matrix saved to: %s\n', fullfile(output_path, ['MC_HCP_smt_' timestamp '.mat']));
fprintf('Done!\n');