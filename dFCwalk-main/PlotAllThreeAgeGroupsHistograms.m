function PlotAllAgeGroupsHistograms(HistoYoung, HistoMiddle, HistoOld, SpeedsCell)
% Plot all three age group histograms on the same plot
% SpeedsCell is optional - if provided, performs KS test and shows results

% Define colors for each age group
colors = [0 0.4470 0.7410;      % Blue - Young
          0.8500 0.3250 0.0980;  % Red - Middle  
        %   0.9290 0.6940 0.1250;  % Yellow - Old
          0.4940 0.1840 0.5560]; % Purple - Old

age_names = {'Young (18-44)', 'Middle (45-65)', 'Old (66-88)'};
histos = {HistoYoung, HistoMiddle, HistoOld};

figure;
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

% Perform KS tests if SpeedsCell is provided
if nargin > 3 && ~isempty(SpeedsCell)
    % Extract speed data for each group
    young_data = SpeedsCell{1};
    middle_data = SpeedsCell{2};
    old_data = SpeedsCell{3};
    
    % Perform pairwise KS tests
    [~, p_young_middle] = kstest2(young_data, middle_data);
    [~, p_middle_old] = kstest2(middle_data, old_data);
    [~, p_young_old] = kstest2(young_data, old_data);
    
    % Create significance markers
    sig_ym = get_sig_marker(p_young_middle);
    sig_mo = get_sig_marker(p_middle_old);
    sig_yo = get_sig_marker(p_young_old);
    
    % Create text for textbox
    text_str = {'\bf{KS Test Results:}'
                ''
                sprintf('Young vs Middle: p=%.4f %s', p_young_middle, sig_ym)
                sprintf('Middle vs Old: p=%.4f %s', p_middle_old, sig_mo)
                sprintf('Young vs Old: p=%.4f %s', p_young_old, sig_yo)
                ''
                '\it{*p<0.05, **p<0.01, ***p<0.001}'};
    
    % Add textbox with results
    annotation('textbox', [0.15, 0.65, 0.25, 0.25], ...
               'String', text_str, ...
               'FitBoxToText', 'on', ...
               'BackgroundColor', 'w', ...
               'EdgeColor', 'k', ...
               'FontSize', 10, ...
               'LineWidth', 1.5);
    
    % Print to console
    fprintf('\n=== KS Test Results ===\n');
    fprintf('Young vs Middle: p = %.4f %s\n', p_young_middle, sig_ym);
    fprintf('Middle vs Old: p = %.4f %s\n', p_middle_old, sig_mo);
    fprintf('Young vs Old: p = %.4f %s\n', p_young_old, sig_yo);
    fprintf('======================\n\n');
end

hold off;

end

% Helper function for significance markers
function marker = get_sig_marker(p)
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

% Usage:
% [HistoYoung, HistoMiddle, HistoOld] = BuildAgeGroupHistograms_3Groups(SpeedsCell_movie, 50);
% PlotAllAgeGroupsHistograms(HistoYoung, HistoMiddle, HistoOld, SpeedsCell_movie);