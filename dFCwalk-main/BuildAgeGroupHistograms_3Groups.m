function [HistoYoung, HistoMiddle, HistoOld, ks_stat] = BuildAgeGroupHistograms_3Groups(SpeedsCell, Bins)
% Extract histogram data for three age groups using BuildSpeedHistogram method
% Age groups: Young (18-44), Middle (45-65), Old (66-88)

if nargin < 2
    Bins = 50;  % Default bins
end

% Initialize output structures
age_groups = {'Young (18-44)', 'Middle (45-65)', 'Old (66-88)'};
speed_data = SpeedsCell;  % Can be _movie, _rest, or _smt

for i = 1:3
    Speeds = speed_data{i};
    
    % Core histogram computation (from BuildSpeedHistogram)
    [Y, X] = hist(Speeds, Bins); 
    yyy = Y;  % Preserve original counts
    Y = Y ./ (sum(Y) * (X(2) - X(1)));  % Normalize to probability density
    
    % Store basic results
    Histo.BinCenters = X;
    Histo.BinCounts = Y;
    
    % Agresti-Coull confidence intervals
    nnn = 8 * length(Speeds);
    nn95 = nnn + 3.84;
    yy95 = (8 * yyy + 0.5 * 3.84) / nn95;
    delta95 = sqrt(3.84 * yy95 .* (1 - yy95) / nn95);
    Histo.BinCounts_low = (yy95 - delta95) / (X(2) - X(1));
    Histo.Bincounts_high = (yy95 + delta95) / (X(2) - X(1));
    
    % Assign to output variables
    switch i
        case 1
            HistoYoung = Histo;
        case 2
            HistoMiddle = Histo;
        case 3
            HistoOld = Histo;
    end
end

% Perform KS tests between groups
[~, p_young_middle] = kstest2(speed_data{1}, speed_data{2});
[~, p_middle_old] = kstest2(speed_data{2}, speed_data{3});
[~, p_young_old] = kstest2(speed_data{1}, speed_data{3});
ks_stat.Young_vs_Middle = p_young_middle;
ks_stat.Middle_vs_Old = p_middle_old;
ks_stat.Young_vs_Old = p_young_old;


fprintf('Histogram data extracted for three age groups\n');
end
