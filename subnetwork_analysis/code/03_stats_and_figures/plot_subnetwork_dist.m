%% This compares distributions of vdfc values across different subnetworks and conditions

% the pipeline is as follows:
% The vdfc values extracted are binned for windows; and then sampled to have equal number for all states
% then the distributions are plotted for each subnetwork and condition
% the plotting is done in this fashion:
    % y axis is vdfc values; violin plots for three age groups with significant markers on top for age wise comparisn
    % x axis would have groups of three violin plots for each subnetworks;

clc;
clear;
close all;

%% Configuration
addpath('C:\Codes\Event_Horizon\dFCwalk-main');

% Demographics
movie_raw = load('C:\Datasets\Main\camcan_preproc_data_suman\movie_sorted.mat');
age = cell2mat(movie_raw.movie_sorted(:, 3));

% Age groups
group_names = {'Young', 'Middle', 'Old'};
group_masks = {
    age >= 18 & age <= 44, ...
    age >= 45 & age <= 65, ...
    age >= 66 & age <= 88 ...
};
group_colors = [0.20 0.42 0.63; 0.86 0.62 0.22; 0.62 0.25 0.45];

% Analysis setup
num_bins = 30;
violin_width = 0.40;
sig_bar_spacing_factor = 0.08;

% Toggle which bin to use: 1=Short, 2=Medium, 3=Long
active_window_bin = 1;
window_bin_labels = {'Short', 'Medium', 'Long'};
active_window_label = window_bin_labels{active_window_bin};

% Condition-specific window bins
window_bins_movie = {3:6, 7:24, 25:85};
window_bins_rest_smt = {3:8, 9:30, 31:107};

% Conditions (edit paths if needed)
conditions(1).name = 'smt';
conditions(1).file = 'C:\Datasets\Main\vdfc_variables\vdfc_results\vdFC_clear_run\vDFC_results_suman_smt_dtd_bp_3_30_all_subnetworks_1229_06042026.mat';
conditions(2).name = 'movie';
conditions(2).file = "C:\Datasets\Main\vdfc_variables\vdfc_results\vdFC_clear_run\vDFC_results_suman_movie_dtd_bp_3_30_all_subnetworks_1153_06042026.mat";
conditions(3).name = 'rest';
conditions(3).file = "C:\Datasets\Main\vdfc_variables\vdfc_results\vdFC_clear_run\vDFC_results_suman_rest_dtd_bp_3_30_all_subnetworks_1212_06042026.mat";

timestamp = datestr(now, 'ddmmyyyy_HHMM');

output_dir = 'C:\Datasets\Main\results\subnet_results\grouped_distributions';
if ~exist(output_dir, 'dir')
    mkdir(output_dir);
end

%% Load condition data
for c = 1:numel(conditions)
    fprintf('Loading %s...\n', conditions(c).name);
    conditions(c).data = load(conditions(c).file);
end
cond_plot_order = {'rest', 'movie', 'smt'};

% Store stats for CSV export
stats_speed = {};
stats_median = {};

%% Build single speed-series distribution figure (rows: rest/movie/smt)
if ~exist('cond_plot_order', 'var') || isempty(cond_plot_order)
    cond_plot_order = {'rest', 'movie', 'smt'};
end
if ~exist('stats_speed', 'var') || isempty(stats_speed)
    stats_speed = {};
end

fig = figure('Position', [80, 50, 1700, 1500], 'Color', 'w');
tiledlayout(3, 1, 'TileSpacing', 'compact', 'Padding', 'compact');

for row_idx = 1:numel(cond_plot_order)
    cond_name = cond_plot_order{row_idx};
    c_idx = find(strcmpi({conditions.name}, cond_name), 1);

    ax = nexttile;
    hold(ax, 'on');

    if isempty(c_idx)
        text(0.5, 0.5, sprintf('Condition "%s" not found.', cond_name), ...
            'Units', 'normalized', 'HorizontalAlignment', 'center', 'FontSize', 14);
        axis(ax, 'off');
        continue;
    end

    ts_vdfc = conditions(c_idx).data;
    [window_range, window_label] = get_window_config(cond_name, active_window_bin, ...
        window_bins_movie, window_bins_rest_smt, window_bin_labels);
    networks = fieldnames(ts_vdfc.all_subnetworks_results);

    all_vals_for_ylim = [];
    x_tick_pos = [];
    plotted_networks = {};

    for net_idx = 1:numel(networks)
        net_name = networks{net_idx};

        if ~isfield(ts_vdfc.all_subnetworks_results.(net_name), 'all_speed_series')
            continue;
        end

        speed_series_struct = ts_vdfc.all_subnetworks_results.(net_name).all_speed_series;
        speed_cells_merged = merge_speed_series_window_range(speed_series_struct, window_range, numel(age));

        group_values = cell(1, 3);
        for g = 1:3
            group_subject_cells = speed_cells_merged(group_masks{g});
            group_subject_cells = group_subject_cells(~cellfun(@isempty, group_subject_cells));
            if isempty(group_subject_cells)
                group_values{g} = [];
            else
                group_values{g} = vertcat(group_subject_cells{:});
                group_values{g} = group_values{g}(:);
                group_values{g} = group_values{g}(~isnan(group_values{g}));
            end
        end

        if any(cellfun(@isempty, group_values))
            continue;
        end

        all_vals_for_ylim = [all_vals_for_ylim; group_values{1}; group_values{2}; group_values{3}]; %#ok<AGROW>

        base_x = (net_idx - 1) * 4;
        xpos = base_x + [1 2 3];
        x_tick_pos(end + 1) = mean(xpos); %#ok<AGROW>
        plotted_networks{end + 1} = net_name; %#ok<AGROW>

        for g = 1:3
            plot_single_violin(group_values{g}, xpos(g), group_colors(g, :), violin_width);
        end

        % For this first plot, test pooled speed-series values per age group.
        [p12, p23, p13] = pairwise_ranksum_fdr(group_values);

        fprintf('[Speed][%s][%s][%s] pYM=%.4e, pMO=%.4e, pYO=%.4e (FDR)\n', ...
            upper(cond_name), window_label, net_name, p12, p23, p13);

        stats_speed(end + 1, :) = {cond_name, window_label, net_name, p12, p23, p13}; %#ok<AGROW>

        local_max = max([group_values{1}; group_values{2}; group_values{3}]);
        local_min = min([group_values{1}; group_values{2}; group_values{3}]);
        y_span = max(local_max - local_min, eps);
        y0 = local_max + 0.04 * y_span;
        step = sig_bar_spacing_factor * y_span;

        add_sig_bar(xpos(1), xpos(2), y0, p12);
        add_sig_bar(xpos(2), xpos(3), y0 + step, p23);
        add_sig_bar(xpos(1), xpos(3), y0 + 2 * step, p13);
    end

    if isempty(all_vals_for_ylim)
        text(0.5, 0.5, sprintf('No plottable data for %s.', cond_name), ...
            'Units', 'normalized', 'HorizontalAlignment', 'center', 'FontSize', 14);
        axis(ax, 'off');
        continue;
    end

    if strcmpi(cond_name, 'movie')
        ylabel('vdFC values', 'FontSize', 16, 'FontWeight', 'bold');
    else
        ylabel('');
    end
    title(sprintf('%s (%s)', upper(cond_name), window_label), 'FontSize', 16, 'FontWeight', 'bold');

    xticks(x_tick_pos);
    xticklabels(plotted_networks);
    set(ax, 'XTickLabelRotation', 30, 'FontSize', 14, 'LineWidth', 1.1);
    xlim([0, numel(networks) * 4]);

    y_min = min(all_vals_for_ylim);
    y_max = max(all_vals_for_ylim);
    margin = 0.25 * max(y_max - y_min, eps);
    ylim([y_min - 0.05 * margin, y_max + margin]);
    box off;
    grid off;

    if row_idx == 1
        h1 = patch(NaN, NaN, group_colors(1, :), 'FaceAlpha', 0.45, 'EdgeColor', 'none');
        h2 = patch(NaN, NaN, group_colors(2, :), 'FaceAlpha', 0.45, 'EdgeColor', 'none');
        h3 = patch(NaN, NaN, group_colors(3, :), 'FaceAlpha', 0.45, 'EdgeColor', 'none');
        legend([h1 h2 h3], group_names, 'Location', 'northeastoutside');
    end

    if row_idx == numel(cond_plot_order)
        xlabel('Subnetworks', 'FontSize', 16, 'FontWeight', 'bold');
    end
end

% sgtitle(sprintf('vdFC Distribution by Subnetwork and Age Group (%s)', window_label), ...
%     'FontSize', 18, 'FontWeight', 'bold');

out_png = fullfile(output_dir, sprintf('vdFC_dist_all_conditions_%s_%s.png', window_label, timestamp));
out_fig = fullfile(output_dir, sprintf('vdFC_dist_all_conditions_%s_%s.fig', window_label, timestamp));

drawnow;
fprintf('Showing combined speed-series figure (rest/movie/smt). Press any key in MATLAB Command Window to save...\n');
saveas(fig, out_png);
saveas(fig, out_fig);
fprintf('Saved: %s\n', out_png);
close(fig);

fprintf('\nDone. Combined speed-series plot saved in: %s\n', output_dir);

% Save FDR-corrected pairwise p-values for speed-series distribution.
if ~isempty(stats_speed)
    tbl_speed = cell2table(stats_speed, 'VariableNames', ...
        {'Condition', 'WindowBin', 'Subnetwork', 'P_Young_vs_Middle', 'P_Middle_vs_Old', 'P_Young_vs_Old'});
    csv_speed = fullfile(output_dir, sprintf('fdr_stats_speed_%s_%s.csv', active_window_label, timestamp));
    writetable(tbl_speed, csv_speed);
    fprintf('Saved CSV: %s\n', csv_speed);
end

%% Build single binned-median distribution figure (rows: rest/movie/smt)
if ~exist('cond_plot_order', 'var') || isempty(cond_plot_order)
    cond_plot_order = {'rest', 'movie', 'smt'};
end
if ~exist('stats_median', 'var') || isempty(stats_median)
    stats_median = {};
end

fig = figure('Position', [80, 50, 1700, 1500], 'Color', 'w');
tiledlayout(3, 1, 'TileSpacing', 'compact', 'Padding', 'compact');

for row_idx = 1:numel(cond_plot_order)
    cond_name = cond_plot_order{row_idx};
    c_idx = find(strcmpi({conditions.name}, cond_name), 1);

    ax = nexttile;
    hold(ax, 'on');

    if isempty(c_idx)
        text(0.5, 0.5, sprintf('Condition "%s" not found.', cond_name), ...
            'Units', 'normalized', 'HorizontalAlignment', 'center', 'FontSize', 14);
        axis(ax, 'off');
        continue;
    end

    ts_vdfc = conditions(c_idx).data;
    [window_range, window_label] = get_window_config(cond_name, active_window_bin, ...
        window_bins_movie, window_bins_rest_smt, window_bin_labels);
    networks = fieldnames(ts_vdfc.all_subnetworks_results);

    all_vals_for_ylim = [];
    x_tick_pos = [];
    plotted_networks = {};

    for net_idx = 1:numel(networks)
        net_name = networks{net_idx};

        if ~isfield(ts_vdfc.all_subnetworks_results.(net_name), 'all_speed_series')
            continue;
        end

        speed_series_struct = ts_vdfc.all_subnetworks_results.(net_name).all_speed_series;
        speed_cells_merged = merge_speed_series_window_range(speed_series_struct, window_range, numel(age));

        subj_medians = nan(numel(age), 1);
        for subj = 1:numel(age)
            subj_medians(subj) = subject_binned_median(speed_cells_merged{subj}, num_bins);
        end

        group_values = cell(1, 3);
        for g = 1:3
            grp = subj_medians(group_masks{g});
            grp = grp(~isnan(grp));
            group_values{g} = grp(:);
        end

        if any(cellfun(@isempty, group_values))
            continue;
        end

        all_vals_for_ylim = [all_vals_for_ylim; group_values{1}; group_values{2}; group_values{3}]; %#ok<AGROW>

        base_x = (net_idx - 1) * 4;
        xpos = base_x + [1 2 3];
        x_tick_pos(end + 1) = mean(xpos); %#ok<AGROW>
        plotted_networks{end + 1} = net_name; %#ok<AGROW>

        for g = 1:3
            plot_single_violin(group_values{g}, xpos(g), group_colors(g, :), violin_width);
        end

        [p12, p23, p13] = pairwise_ranksum_fdr(group_values);

        local_max = max([group_values{1}; group_values{2}; group_values{3}]);
        local_min = min([group_values{1}; group_values{2}; group_values{3}]);
        y_span = max(local_max - local_min, eps);
        y0 = local_max + 0.04 * y_span;
        step = sig_bar_spacing_factor * y_span;

        add_sig_bar(xpos(1), xpos(2), y0, p12);
        add_sig_bar(xpos(2), xpos(3), y0 + step, p23);
        add_sig_bar(xpos(1), xpos(3), y0 + 2 * step, p13);

        fprintf('[Median][%s][%s][%s] pYM=%.4e, pMO=%.4e, pYO=%.4e (FDR)\n', ...
            upper(cond_name), window_label, net_name, p12, p23, p13);

        stats_median(end + 1, :) = {cond_name, window_label, net_name, p12, p23, p13}; %#ok<AGROW>

    end

    if isempty(all_vals_for_ylim)
        text(0.5, 0.5, sprintf('No plottable median data for %s.', cond_name), ...
            'Units', 'normalized', 'HorizontalAlignment', 'center', 'FontSize', 14);
        axis(ax, 'off');
        continue;
    end

    if strcmpi(cond_name, 'movie')
        ylabel('median vdFC', 'FontSize', 16, 'FontWeight', 'bold');
    else
        ylabel('');
    end
    title(sprintf('%s (%s)', upper(cond_name), window_label), 'FontSize', 16, 'FontWeight', 'bold');

    xticks(x_tick_pos);
    xticklabels(plotted_networks);
    set(ax, 'XTickLabelRotation', 30, 'FontSize', 14, 'LineWidth', 1.1);
    xlim([0, numel(networks) * 4]);

    y_min = min(all_vals_for_ylim);
    y_max = max(all_vals_for_ylim);
    margin = 0.25 * max(y_max - y_min, eps);
    ylim([y_min - 0.05 * margin, y_max + margin]);
    box off;
    grid off;

    if row_idx == 1
        h1 = patch(NaN, NaN, group_colors(1, :), 'FaceAlpha', 0.45, 'EdgeColor', 'none');
        h2 = patch(NaN, NaN, group_colors(2, :), 'FaceAlpha', 0.45, 'EdgeColor', 'none');
        h3 = patch(NaN, NaN, group_colors(3, :), 'FaceAlpha', 0.45, 'EdgeColor', 'none');
        legend([h1 h2 h3], group_names, 'Location', 'northeastoutside');
    end

    if row_idx == numel(cond_plot_order)
        xlabel('Subnetworks', 'FontSize', 16, 'FontWeight', 'bold');
    end
end

% sgtitle(sprintf('Subject-wise Binned Median vdFC by Subnetwork and Age Group (%s)', window_label), ...
%     'FontSize', 18, 'FontWeight', 'bold');

out_png = fullfile(output_dir, sprintf('vdFC_binned_median_dist_all_conditions_%s_%s.png', window_label, timestamp));
out_fig = fullfile(output_dir, sprintf('vdFC_binned_median_dist_all_conditions_%s_%s.fig', window_label, timestamp));

drawnow;
fprintf('Showing combined binned-median figure (rest/movie/smt). Press any key in MATLAB Command Window to save...\n');
saveas(fig, out_png);
saveas(fig, out_fig);
fprintf('Saved: %s\n', out_png);
close(fig);

fprintf('\nDone. Combined binned-median plot saved in: %s\n', output_dir);

% Save FDR-corrected pairwise p-values for median distribution.
if ~isempty(stats_median)
    tbl_median = cell2table(stats_median, 'VariableNames', ...
        {'Condition', 'WindowBin', 'Subnetwork', 'P_Young_vs_Middle', 'P_Middle_vs_Old', 'P_Young_vs_Old'});
    csv_median = fullfile(output_dir, sprintf('fdr_stats_median_%s_%s.csv', active_window_label, timestamp));
    writetable(tbl_median, csv_median);
    fprintf('Saved CSV: %s\n', csv_median);
end


%% subnetwork violins with median values


%% Local functions
function speed_cells_merged = merge_speed_series_window_range(speed_series_struct, window_range, n_subj)
% Merge speed-series values across a specified window range for each subject.

    speed_cells_merged = cell(n_subj, 1);
    for subj = 1:n_subj
        subj_values = [];
        for w = window_range
            fname = ['W' num2str(w)];
            if ~isfield(speed_series_struct, fname)
                continue;
            end

            this_window_cells = speed_series_struct.(fname);
            if numel(this_window_cells) < subj || isempty(this_window_cells{subj})
                continue;
            end

            subj_values = [subj_values; this_window_cells{subj}(:)]; %#ok<AGROW>
        end
        speed_cells_merged{subj} = subj_values;
    end
end

function med_val = subject_binned_median(subject_values, ~)
% Compute per-subject median from merged values (no balancing).

    med_val = NaN;
    if isempty(subject_values)
        return;
    end

    vals = subject_values(:);
    vals = vals(~isnan(vals));
    if isempty(vals)
        return;
    end

    med_val = median(vals);
end

function plot_single_violin(y, xpos, color_rgb, violin_width)
% Draw one violin with median and jittered samples.

    if isempty(y)
        return;
    end

    [f, xi] = ksdensity(y);
    f = f(:);
    xi = xi(:);
    if max(f) <= 0
        return;
    end

    f = (f ./ max(f)) * violin_width;
    fill([xpos - f; flipud(xpos + f)], [xi; flipud(xi)], color_rgb, ...
        'FaceAlpha', 0.45, 'EdgeColor', color_rgb, 'LineWidth', 0.8);

    med_y = median(y);
    plot([xpos - 0.12, xpos + 0.12], [med_y, med_y], 'k-', 'LineWidth', 2.0);
end

function [p12_fdr, p23_fdr, p13_fdr] = pairwise_ranksum_fdr(group_values)
% Pairwise rank-sum tests (subject-level) with BH-FDR correction.

    pvals = nan(3, 1);

    g1 = group_values{1};
    g2 = group_values{2};
    g3 = group_values{3};

    if ~isempty(g1) && ~isempty(g2)
        pvals(1) = ranksum(g1, g2);
    end
    if ~isempty(g2) && ~isempty(g3)
        pvals(2) = ranksum(g2, g3);
    end
    if ~isempty(g1) && ~isempty(g3)
        pvals(3) = ranksum(g1, g3);
    end

    pvals_fdr = fdr_bh(pvals);
    p12_fdr = pvals_fdr(1);
    p23_fdr = pvals_fdr(2);
    p13_fdr = pvals_fdr(3);
end

function p_adj = fdr_bh(p)
% Benjamini-Hochberg FDR correction.

    p_adj = nan(size(p));
    valid = ~isnan(p);
    if ~any(valid)
        return;
    end

    pv = p(valid);
    [ps, idx] = sort(pv);
    m = numel(ps);

    q = ps .* m ./ (1:m)';
    q = flipud(cummin(flipud(q)));
    q(q > 1) = 1;

    q_unsorted = nan(size(ps));
    q_unsorted(idx) = q;
    p_adj(valid) = q_unsorted;
end

function add_sig_bar(x1, x2, y, p)
    if isnan(p) || p >= 0.05
        return;
    end

    plot([x1 x1 x2 x2], [y y*1.003 y*1.003 y], 'k-', 'LineWidth', 1.1);
    text(mean([x1, x2]), y * 1.006, p_to_marker(p), 'HorizontalAlignment', 'center', ...
        'FontWeight', 'bold', 'FontSize', 11);
end

function marker = p_to_marker(p)
    if p < 0.001
        marker = '***';
    elseif p < 0.01
        marker = '**';
    elseif p < 0.05
        marker = '*';
    else
        marker = 'ns';
    end
end

function [window_range, window_label] = get_window_config(cond_name, active_window_bin, ...
    window_bins_movie, window_bins_rest_smt, window_bin_labels)
% Select condition-aware bin windows and human-readable bin label.

    if active_window_bin < 1 || active_window_bin > numel(window_bin_labels)
        error('active_window_bin must be 1 (Short), 2 (Medium), or 3 (Long).');
    end

    cond = lower(cond_name);
    if contains(cond, 'movie')
        bins = window_bins_movie;
    elseif contains(cond, 'rest') || contains(cond, 'rst') || contains(cond, 'smt')
        bins = window_bins_rest_smt;
    else
        bins = window_bins_rest_smt;
        warning('Unknown condition "%s". Using rest/smt window bins.', cond_name);
    end

    window_range = bins{active_window_bin};
    window_label = window_bin_labels{active_window_bin};
end