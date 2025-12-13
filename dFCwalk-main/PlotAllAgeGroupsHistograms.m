function PlotAllAgeGroupsHistograms(HistoYoung, HistoMiddle, HistoOld, HistoVeryOld)
% Plot all four age group histograms on the same plot

% Define colors for each age group
colors = [0 0.4470 0.7410;      % Blue - Young
          0.8500 0.3250 0.0980;  % Red - Middle  
          0.9290 0.6940 0.1250;  % Yellow - Old
          0.4940 0.1840 0.5560]; % Purple - Very Old

age_names = {'Young (18-35)', 'Middle (36-55)', 'Old (56-65)', 'Very Old (66-88)'};
histos = {HistoYoung, HistoMiddle, HistoOld, HistoVeryOld};

figure;
hold on;

% Plot each age group
for i = 1:4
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
    plot(c, Histo.BinCounts, '-', 'Color', col, 'LineWidth', 2, ...
         'DisplayName', age_names{i});
end

% Formatting
box off;
set(gca, 'FontSize', 15);
xlabel('dFC Speed');
ylabel('Frequency');
title('vdFC Distribution');
legend('show', 'Location', 'best');
grid on;
hold off;

end

% Usage:
% [HistoYoung, HistoMiddle, HistoOld, HistoVeryOld] = BuildAgeGroupHistograms(SpeedsCell_movie, 50);
% PlotAllAgeGroupsHistograms(HistoYoung, HistoMiddle, HistoOld, HistoVeryOld);