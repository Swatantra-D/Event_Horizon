clc; clear; close all;

% -----------------------------
% User settings
% -----------------------------
taskName = "rest";  % change to "movie" or "smt" if needed
taskDataPath = "C:\Datasets\Main\vdfc_variables\vdfc_results\vdFC_clear_run\vDFC_results_RH_W3_107_npo_bp_20sub145218092026.mat";  % path to the .mat file containing all_speed_series for the task
% taskDataPath = "C:\Datasets\Main\vdfc_variables\vdfc_results\vdFC_clear_run\vdFC_results_RH_W3_107_bp_20sub151018092026.mat";  % path to the .mat file containing all_speed_series for the task
subjectIdPath = "C:\Users\Swata\Downloads\timeseries_24\timeseries\new_smol_rest_conn\sub_ids_rest_hcp_2026-09-17_20-43-05.csv";
outputPath = "C:\Datasets\Main\vdfc_variables\vdfc_results\vdFC_clear_run";
outputFile = fullfile(outputPath, "vdfc_central_tendency_" + taskName + "_rest20_nobp.xlsx");

%%-----------------------------
% Load task data
% -----------------------------
taskData = load(taskDataPath);

% Use the task-specific variable structure
if isfield(taskData, "all_speed_series")
    allSpeedSeries = taskData.all_speed_series;
else
    error("The loaded file does not contain the expected 'all_speed_series' variable.");
end

% -----------------------------
% Load subject IDs
% -----------------------------
subjTable = readtable(subjectIdPath);
subjectIDs = cellstr(string(subjTable{:,1}));

nSubj = numel(subjectIDs);

%% -----------------------------
% Window bins for one task
%% -----------------------------
if strcmp(taskName, "rest")
    windowBins = {3:8, 8:30, 31:107};
    windowLabels = {'Short', 'Medium', 'Long'};
elseif strcmp(taskName, "movie")
    windowBins = {3:6, 7:24, 25:85};
    windowLabels = {'Short', 'Medium', 'Long'};
elseif strcmp(taskName, "smt")
    windowBins = {3:8, 8:30, 31:107};
    windowLabels = {'Short', 'Medium', 'Long'};
else
    error("Unsupported taskName. Use 'rest', 'movie', or 'smt'.");
end

% -----------------------------
% Compute mean, median, SD for each subject and window
% -----------------------------
results = cell(0, 6);

rowIdx = 1;
for binIdx = 1:numel(windowBins)
    binRange = windowBins{binIdx};
    binLabel = windowLabels{binIdx};

    for subj = 1:nSubj
        speeds = [];

        for w = binRange
            fieldName = ['W' num2str(w)];
            if isfield(allSpeedSeries, fieldName) && ~isempty(allSpeedSeries.(fieldName){subj})
                speeds = [speeds; allSpeedSeries.(fieldName){subj}];
            end
        end

        if isempty(speeds)
            meanVal = NaN;
            medianVal = NaN;
            sdVal = NaN;
        else
            meanVal = mean(speeds);
            medianVal = median(speeds);
            sdVal = std(speeds);
        end

        results{rowIdx, 1} = subjectIDs{subj};
        results{rowIdx, 2} = taskName;
        results{rowIdx, 3} = binLabel;
        results{rowIdx, 4} = meanVal;
        results{rowIdx, 5} = medianVal;
        results{rowIdx, 6} = sdVal;

        rowIdx = rowIdx + 1;
    end
end

% -----------------------------
% Export to Excel
% -----------------------------
outputTable = cell2table(results, ...
    'VariableNames', {'ID', 'condition', 'window', 'vdfc_mean', 'vdfc_median', 'vdfc_sd'});

writetable(outputTable, outputFile);

fprintf("Saved single-task results to:\n%s\n", outputFile);
fprintf("Rows written: %d\n", height(outputTable));