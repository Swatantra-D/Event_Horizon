function [HistoYoung, HistoMiddle, HistoOld, HistoVeryOld] = BuildAgeGroupHistograms(SpeedsCell_movie, Bins)
% Extract histogram data for four age groups using BuildSpeedHistogram method

if nargin < 2
    Bins = 50;  % Default bins
end

% Initialize output structures
age_groups = {'Young Adults (18-35)', 'Middle Elderly (36-50)', 'Middle Late (51-65)', 'Older Adults (66-88)'};
speed_data = SpeedsCell_movie;  % Can change to _rest or _smt

for i = 1:4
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
        case 4
            HistoVeryOld = Histo;
    end
end

fprintf('Histogram data extracted for all four age groups\n');
end
