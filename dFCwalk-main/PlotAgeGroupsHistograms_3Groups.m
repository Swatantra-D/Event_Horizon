function figHandle = PlotAgeGroupsHistograms_3Groups(HistoYoung, HistoMiddle, HistoOld)
% Plot all three age group histograms on the same plot
% Age groups: Young (18-44), Middle (45-65), Old (66-88)

% Define colors for each age group
colors = [0 0.4470 0.7410;      % Blue - Young
          0.8500 0.3250 0.0980;  % Red - Middle  
          0.4940 0.1840 0.5560]; % Purple - Old

age_names = {'Young (18-44)', 'Middle (45-65)', 'Old (66-88)'};
histos = {HistoYoung, HistoMiddle, HistoOld};

figHandle = figure();
hold on;

% Plot each age group
for i = 1:3
    Histo = histos{i};
    col = colors(i,:);
    
    % Extract data
    c = Histo.BinCenters;
    lo = Histo.BinCounts_low;
    hi = Histo.Bincounts_high;
    
    % Plot filled confidence area (more transparent)
    h = fill([c fliplr(c)], [lo fliplr(hi)], col);
    set(h, 'FaceAlpha', 0.25, 'EdgeColor', 'none', 'HandleVisibility', 'off');  % More transparent
    
    % Plot main histogram line
    plot(c, Histo.BinCounts, '-', 'Color', col, 'LineWidth', 7, ...
         'DisplayName', age_names{i});
end

% Formatting
box off;
set(gca, 'FontSize', 30, 'FontWeight', 'bold', 'LineWidth', 3);
% xlabel('vdFC', 'FontSize', 40, 'FontWeight', 'bold');
% ylabel('Frequency', 'FontSize', 40, 'FontWeight', 'bold');
ylim([-0.5 max(ylim)*1.05]);  % 5% padding above max
% legend('show', 'Location', 'northeast');
% grid on;
hold on;
end

% Usage:
% [HistoYoung, HistoMiddle, HistoOld] = BuildAgeGroupHistograms_3Groups(SpeedsCell_movie, 50);
% PlotAgeGroupsHistograms_3Groups(HistoYoung, HistoMiddle, HistoOld);
