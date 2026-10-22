%% Run temporal-dynamics analysis for a 3-D input array
% Input data must have dimensions: subjects x timepoints x ROIs.
% Run this script from the codeforproject2 folder.

clearvars;
close all;

scriptFolder = fileparts(mfilename('fullpath'));

input = load("C:\Datasets\Main\TS_p25ai0202\time_series_1\TS_HCP_common_subjects.mat");
data = input.aligned_timeseries.movie_ts;  % Change to the desired condition: rest_ts, movie_ts, or smt_ts.

if size(data, 1) < 30
    error('The input data must contain at least 30 subjects.');
end
data = data(end-29:end, :, :);  % Use only the last 30 subjects.

dominantSubspaceFile = fullfile(scriptFolder, 'dom_sub.mat');
calculateDominantSubspaces = true;

if any(calculateDominantSubspaces(:))
    if ndims(data) ~= 3
        error('Input data must have dimensions: subjects x timepoints x ROIs.');
    end
    if any(~isfinite(data(:)))
        error('Input data contains NaN or Inf values.');
    end

    data = double(data);
    [nSubjects, nTimepoints, nRegions] = size(data);
    dom_sub = zeros(nSubjects, nTimepoints, nRegions, 2);

    % Calculate the two-dimensional dominant subspace at every timepoint.
    for subject = 1:nSubjects
        fprintf('Dominant subspace: subject %d of %d\n', subject, nSubjects);
        phases = zeros(nRegions, nTimepoints);

        for region = 1:nRegions
            timeSeries = squeeze(data(subject, :, region));
            phases(region, :) = angle(hilbert(detrend(timeSeries - mean(timeSeries))));
        end

        for timepoint = 1:nTimepoints
            instantaneousFC = cos(phases(:, timepoint) - phases(:, timepoint)');
            [coeff, ~, ~] = pca(instantaneousFC);
            dominantDirections = coeff(:, 1:2);
            dom_sub(subject, timepoint, :, :) = instantaneousFC * dominantDirections;
        end
    end

    save(dominantSubspaceFile, 'dom_sub', '-v7.3');
else
    loaded = load(dominantSubspaceFile, 'dom_sub');
    dom_sub = loaded.dom_sub;
end

if ndims(dom_sub) ~= 4
    error('dom_sub must have dimensions: subjects x timepoints x ROIs x 2.');
end

%% Load the numeric dominant-subspace array if using an existing file.
loaded = load("C:\Codes\dom_sub.mat", 'dom_sub');
dom_sub = loaded.dom_sub;
[nSubjects, nTimepoints, ~, ~] = size(dom_sub);

angular_all = zeros(nSubjects, nTimepoints, nTimepoints);
mahalanobis_all = zeros(nSubjects, nTimepoints, nTimepoints);

for subject = 1:nSubjects
    fprintf('Subject %d of %d\n', subject, nSubjects);

    for time1 = 1:nTimepoints
        subspace1 = squeeze(dom_sub(subject, time1, :, :));

        for time2 = 1:nTimepoints
            subspace2 = squeeze(dom_sub(subject, time2, :, :));

            % Principal-angle distance between the two dominant subspaces.
            angular_all(subject, time1, time2) = subspace(subspace1, subspace2);

            % mahal1 returns one distance per ROI row; average those distances.
            mahal_distances = mahal1(subspace2, subspace1);
            mahalanobis_all(subject, time1, time2) = mean(mahal_distances);
        end
    end
end

% Group-level matrices: mean across subjects.
angular_group = squeeze(mean(angular_all, 1));
mahalanobis_group = squeeze(mean(mahalanobis_all, 1));

% Preserve the names used by the other scripts in this folder.
pa_project2_all = angular_all;
pa_project2 = angular_group;
mahal_project2_all = mahalanobis_all;
mahal_project2 = mahalanobis_group;

save(fullfile(scriptFolder, 'temporal_dynamics_results.mat'), ...
    'pa_project2_all', 'pa_project2', ...
    'mahal_project2_all', 'mahal_project2');

figure('Name', 'Temporal dynamics matrices');
subplot(1, 2, 1);
imagesc(pa_project2);
axis square;
colorbar;
xlabel('Time point');
ylabel('Time point');
title('Group angular distance');

subplot(1, 2, 2);
imagesc(mahal_project2);
axis square;
colorbar;
xlabel('Time point');
ylabel('Time point');
title('Group Mahalanobis distance');
sgtitle('Group-level temporal dynamics matrices');

fprintf('\nSaved temporal_dynamics_results.mat\n');
fprintf('Group matrix size: %d x %d\n', nTimepoints, nTimepoints);
fprintf('Subject matrix size: %d x %d x %d\n', ...
    nSubjects, nTimepoints, nTimepoints);

function distances = mahal1(Y, X)
% Calculate squared Mahalanobis distances for rows of Y relative to X.
    [nRowsX, nColumnsX] = size(X);
    [nRowsY, nColumnsY] = size(Y);

    if nColumnsX ~= nColumnsY
        error('X and Y must have the same number of columns.');
    end
    if nRowsX < nColumnsX
        error('X must have at least as many rows as columns.');
    end
    if ~isreal(X) || ~isreal(Y)
        error('X and Y must contain real values.');
    end

    meanX = mean(X, 1);
    centeredX = X - meanX(ones(nRowsX, 1), :);
    centeredY = Y - meanX(ones(nRowsY, 1), :);
    [~, R] = qr(centeredX, 0);

    transformedY = pinv(R') * centeredY';
    distances = sum(transformedY .* transformedY, 1)' * (nRowsX - 1);
end