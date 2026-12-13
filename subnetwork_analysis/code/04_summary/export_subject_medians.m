%% export_subject_medians.m
% Exports the per-subject median vdFC that plot_subnetwork_dist.m computes
% (same window bins, same merge of speed series, same median) to one long CSV,
% so the summary can be generated and checked outside MATLAB.
%
% Input : ../../data/vdfc_subnetwork_mat/vDFC_results_suman_*_3_30_all_subnetworks_*_06042026.mat
%         C:\Datasets\Main\camcan_preproc_data_suman\movie_sorted.mat (IDs, ages; same order in all tasks)
% Output: ../../results/summary/subject_median_vdfc_long.csv
%
% Run:  matlab -batch "run('<this file>')"

clear; clc;
here = fileparts(mfilename('fullpath'));
root = fullfile(here, '..', '..');
mat_dir = fullfile(root, 'data', 'vdfc_subnetwork_mat');
out_csv = fullfile(root, 'results', 'summary', 'subject_median_vdfc_long.csv');

demo = load('C:\Datasets\Main\camcan_preproc_data_suman\movie_sorted.mat');
ids = string(demo.movie_sorted(:, 1));
age = cell2mat(demo.movie_sorted(:, 3));
n_subj = numel(age);

group = strings(n_subj, 1);
group(age >= 18 & age <= 44) = "Young";
group(age >= 45 & age <= 65) = "Middle";
group(age >= 66 & age <= 88) = "Old";

% Bins exactly as in plot_subnetwork_dist.m (Long not computable: windows stop at 30)
bins.movie = {3:6, 7:24};
bins.rest  = {3:8, 9:30};
bins.smt   = {3:8, 9:30};
bin_labels = {'Short', 'Medium'};

files = struct( ...
    'rest',  'vDFC_results_suman_rest_dtd_bp_3_30_all_subnetworks_1212_06042026.mat', ...
    'movie', 'vDFC_results_suman_movie_dtd_bp_3_30_all_subnetworks_1153_06042026.mat', ...
    'smt',   'vDFC_results_suman_smt_dtd_bp_3_30_all_subnetworks_1229_06042026.mat');

T = table();
tasks = fieldnames(files);
for t = 1:numel(tasks)
    task = tasks{t};
    fprintf('Loading %s ...\n', task);
    S = load(fullfile(mat_dir, files.(task)));
    nets = fieldnames(S.all_subnetworks_results);
    for b = 1:numel(bin_labels)
        wr = bins.(task){b};
        for k = 1:numel(nets)
            ss = S.all_subnetworks_results.(nets{k}).all_speed_series;
            med = nan(n_subj, 1); nval = zeros(n_subj, 1);
            for s = 1:n_subj
                v = [];
                for w = wr
                    f = ['W' num2str(w)];
                    if isfield(ss, f) && numel(ss.(f)) >= s && ~isempty(ss.(f){s})
                        v = [v; ss.(f){s}(:)]; %#ok<AGROW>
                    end
                end
                v = v(~isnan(v));
                nval(s) = numel(v);
                if ~isempty(v), med(s) = median(v); end
            end
            T = [T; table(ids, age, group, repmat(string(task), n_subj, 1), ...
                repmat(string(bin_labels{b}), n_subj, 1), repmat(string(nets{k}), n_subj, 1), ...
                repmat(string(sprintf('%d-%d', wr(1), wr(end))), n_subj, 1), med, nval, ...
                'VariableNames', {'subject_id','age','group','task','window_bin','network', ...
                'windows_TR','median_vdfc','n_speed_values'})]; %#ok<AGROW>
        end
    end
    clear S;
end

writetable(T, out_csv);
fprintf('Wrote %d rows to %s\n', height(T), out_csv);
