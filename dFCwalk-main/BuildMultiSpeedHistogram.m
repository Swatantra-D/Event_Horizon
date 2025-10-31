function Histo = BuildMultiSpeedHistogram(SpeedsCell, Labels, Bins, plotting, colors)

% FUNCTION Histo = BuildMultiSpeedHistogram(SpeedsCell, Labels, Bins, plotting, colors)
% This function takes multiple speed distributions and plots them on the same figure
% 
% INPUTS:
% SpeedsCell - cell array where each cell contains a vector of dFC speeds
% Labels - cell array of strings for legend labels (same length as SpeedsCell)
% Bins - (optional) number of bins or bin centers (default: 20)
% plotting - (optional) 1 to plot, 0 to suppress (default: 1)
% colors - (optional) cell array of colors for each distribution
%
% OUTPUT:
% Histo - structure array containing histogram data for each distribution
%
% Example: 
% SpeedsCell = {young_speeds, old_speeds, middle_speeds};
% Labels = {'18-34 yrs', '51-65 yrs', '35-50 yrs'};
% histo = BuildMultiSpeedHistogram(SpeedsCell, Labels, 20);

if (nargin < 1)
    disp('You should provide at least a cell array of dFC speeds')
    return
end
if (nargin < 2)
    Labels = {};
    for i = 1:length(SpeedsCell)
        Labels{i} = sprintf('Group %d', i);
    end
end
if (nargin < 3)
    Bins = 20;
end
if (nargin < 4)
    plotting = 0; % Default: no plotting
end
if (nargin < 5)
    % Default colors
    colors = {'b', 'r', 'g', 'm', 'c', 'k', 'y', [0.5 0.5 0.5]};
    % Extend with random colors if needed
    while length(colors) < length(SpeedsCell)
        colors{end+1} = rand(1,3);
    end
end

% Validate inputs
if length(SpeedsCell) ~= length(Labels)
    error('SpeedsCell and Labels must have the same length');
end

% Find common bin range across all distributions
all_speeds = [];
for i = 1:length(SpeedsCell)
    all_speeds = [all_speeds; SpeedsCell{i}(:)];
end

% Determine bins
if length(Bins) == 1
    % Create bins from min to max of all data
    bin_edges = linspace(min(all_speeds), max(all_speeds), Bins+1);
    bin_centers = (bin_edges(1:end-1) + bin_edges(2:end)) / 2;
else
    bin_centers = Bins;
    bin_width = bin_centers(2) - bin_centers(1);
    bin_edges = [bin_centers - bin_width/2, bin_centers(end) + bin_width/2];
end

% Initialize output structure
Histo = struct();

% Compute histograms for each distribution
for i = 1:length(SpeedsCell)
    speeds = SpeedsCell{i}(:);
    
    % Compute histogram
    [Y, X] = hist(speeds, bin_centers);
    yyy = Y;
    Y = Y./(sum(Y)*(X(2)-X(1)));
    
    % Store results
    Histo(i).BinCenters = X;
    Histo(i).BinCounts = Y;
    Histo(i).Label = Labels{i};
    Histo(i).Color = colors{i};
    
    % Agresti-Coull Interval calculation
    nnn = 8*length(speeds);
    nn95 = nnn + 3.84;
    yy95 = (8*yyy + 0.5*3.84)/nn95;
    delta95 = sqrt(3.84*yy95.*(1-yy95)/nn95);
    Histo(i).BinCounts_low = (yy95-delta95)/(X(2)-X(1));
    Histo(i).BinCounts_high = (yy95+delta95)/(X(2)-X(1));
end

% Plot if requested
if (plotting)
    figure;
    hold on;
    set(gcf, 'Visible', 'on'); % Ensure figure is visible
    
    for i = 1:length(SpeedsCell)
        % Plot filled area with transparency
        x_fill = [Histo(i).BinCenters, fliplr(Histo(i).BinCenters)];
        y_fill = [Histo(i).BinCounts, zeros(size(Histo(i).BinCounts))];
        [x_fill, sort_idx] = sort(x_fill);
        y_fill = y_fill(sort_idx);
        fill(x_fill, y_fill, Histo(i).Color, 'FaceAlpha', 0.3, 'EdgeColor', Histo(i).Color, ...
             'LineWidth', 1.5, 'DisplayName', Histo(i).Label);
    end
    % Remove this extra 'end' line
    
    % Add confidence intervals as dashed lines (optional)
    for i = 1:length(SpeedsCell)
        plot(Histo(i).BinCenters, Histo(i).BinCounts_low, '--', ...
             'Color', Histo(i).Color, 'LineWidth', 1, 'HandleVisibility', 'off');
        plot(Histo(i).BinCenters, Histo(i).BinCounts_high, '--', ...
             'Color', Histo(i).Color, 'LineWidth', 1, 'HandleVisibility', 'off');
    end
    
    hold off;
    
    % Formatting
    xlabel('dFC Speed');
    ylabel('Frequency');
    title('dFC Speed Distributions');
    legend('show', 'Location', 'best');
    grid on;
    
    % Set nice axis limits
    xlim([min(bin_centers) - (bin_centers(2)-bin_centers(1)), ...
          max(bin_centers) + (bin_centers(2)-bin_centers(1))]);
end