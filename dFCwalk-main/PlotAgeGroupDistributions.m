function PlotAgeGroupDistributions(speed_series_merged, window_type, age_ranges)

% FUNCTION PlotAgeGroupDistributions(speed_series_merged, window_type, age_ranges)
% Plots dFC speed distributions for all age groups in a single figure
%
% INPUTS:
% speed_series_merged - structure containing merged speed series for each group
% window_type - 'short', 'medium', or 'long'
% age_ranges - (optional) cell array of age range labels
%
% Example:
% age_ranges = {'18-34', '35-50', '51-65', '66-88'};
% PlotAgeGroupDistributions(speed_series_merged, 'long', age_ranges);

if nargin < 3
    age_ranges = {'Young', 'Middle', 'Old', 'Very Old'};
end

% Extract speed data for each group
groups = {'young', 'middle', 'old', 'very_old'};
SpeedsCell = {};
Labels = {};

for i = 1:length(groups)
    field_name = [groups{i} '_' window_type];
    
    if isfield(speed_series_merged, field_name)
        % Concatenate all subjects' speeds for this group
        group_speeds = [];
        data = speed_series_merged.(field_name);
        
        for subj = 1:length(data)
            if ~isempty(data{subj})
                group_speeds = [group_speeds; data{subj}(:)];
            end
        end
        
        SpeedsCell{end+1} = group_speeds;
        Labels{end+1} = [age_ranges{i} ' yrs'];
    end
end

% Define colors for age groups
colors = {[0.2 0.6 1], [0.9 0.6 0.2], [0.3 0.8 0.3], [0.8 0.3 0.8]};

% Plot using the multi-histogram function
Histo = BuildMultiSpeedHistogram(SpeedsCell, Labels, 50, 1, colors);

% Update title based on window type
switch window_type
    case 'short'
        title_str = 'Short Window (3-6 TR): dFC Speed Distributions';
    case 'medium'
        title_str = 'Medium Window (7-24 TR): dFC Speed Distributions';
    case 'long'
        title_str = 'Long Window (25-85 TR): dFC Speed Distributions';
    otherwise
        title_str = [upper(window_type(1)) window_type(2:end) ' Window: dFC Speed Distributions'];
end

title(title_str);

% Add summary statistics to the plot
fprintf('\n=== %s Window Statistics ===\n', upper(window_type));
for i = 1:length(SpeedsCell)
    fprintf('%s: mean=%.4f, std=%.4f, n=%d\n', ...
        Labels{i}, mean(SpeedsCell{i}), std(SpeedsCell{i}), length(SpeedsCell{i}));
end

end