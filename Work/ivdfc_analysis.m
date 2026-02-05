%% ivdfc data plotting
% setup
clear all; close all; clc;
% Add dFCwalk toolbox to path if not already added
addpath('c:\Codes\Event_Horizon\dFCwalk-main\');
%% instantiate vdfc
movie_vdfc = load("C:\Datasets\Main\vdfc_variables\vdfc_results\vdFC_clear_run\vidFC_movie_phase.mat");
movie_vdfc_speeds = movie_vdfc.vidFC_speeds{2};
% rst_vdfc = load("C:\Datasets\Main\vdfc_variables\vdfc_results\vidFC_rst_suman_nisha2.mat");
% rst_vdfc = load("C:\Datasets\Main\vdfc_variables\vdfc_results\vidFC_rst_suman_nisha_nanremoved.mat");
% rst_vdfc_speeds = rst_vdfc.vidFC_speeds_rst{2};
smt_vdfc = load("C:\Datasets\Main\vdfc_variables\vdfc_results\vdFC_clear_run\vidFC_smt_phase.mat");
smt_vdfc_speeds = smt_vdfc.vidFC_speeds{2};
movie_raw = load("C:\Datasets\Main\camcan_preproc_data_suman\movie_sorted.mat");

movie_vdfc_median = movie_vdfc.vidFC_speeds{1};
% rst_vdfc_median = rst_vdfc.vidFC_speeds_rst{1};
smt_vdfc_median = smt_vdfc.vidFC_speeds{1};


disp("loaded data");
age = movie_raw.movie_sorted(:,3); % age column
% convert age to numeric
age = cell2mat(age);
% image out dir
timestamp = datestr(now, 'yyyymmdd_HHMMSS');
output_dir = fullfile('C:\Datasets\Main\results', [timestamp 'ivdfc_analysis_result']);
mkdir(output_dir);
cd(output_dir);

%% define some variables
n_subj = 645;

%% speeds 
speeds_movie = movie_vdfc_speeds;
% speeds_rest = rst_vdfc_speeds;
speeds_smt = smt_vdfc_speeds;

clear movie_vdfc_speeds smt_vdfc_speeds;

mean_speed_movie = zeros(n_subj, 1);
% mean_speed_rest = zeros(n_subj, 1);
mean_speed_smt = zeros(n_subj, 1);

for subj = 1:n_subj
    mean_speed_movie(subj) = mean(speeds_movie{subj});
    % rst_spd =  speeds_rest{subj};
    % rst_spd = rst_spd(1:192);
    % mean_speed_rest(subj) = mean(rst_spd);
    smt_spd = speeds_smt{subj};
    % smt_spd = smt_spd(1:192);
    mean_speed_smt(subj) = mean(smt_spd);
end

disp("mean speeds extracted");

%% plot age vs mean speed with fitted correlation line
age = movie_raw.movie_sorted(:,3); % age column
% convert age to numeric
age = cell2mat(age);
% calculate standard deviation 
unique_ages = unique(age);
age_stats_smt = [];
age_stats_movie = [];
age_stats_rest = [];

% for median run this
mean_speed_smt = cell2mat(smt_vdfc_median);
mean_speed_movie = cell2mat(movie_vdfc_median);

for i = 1:length(unique_ages)
    current_age = unique_ages(i);
    age_mask = age == current_age;
    
    % Rest stats
    % rest_speeds_at_age = mean_speed_rest(age_mask);
    % age_stats_rest(i, 1) = current_age;
    % age_stats_rest(i, 2) = mean(rest_speeds_at_age);
    % age_stats_rest(i, 3) = std(rest_speeds_at_age);
    % age_stats_rest(i, 4) = length(rest_speeds_at_age); % count
    % % rest mean and iqr
    % age_stats_rest(i, 5) = median(rest_speeds_at_age);
    % age_stats_rest(i, 6) = prctile(rest_speeds_at_age, 25);
    % age_stats_rest(i, 7) = prctile(rest_speeds_at_age, 75);

    % Movie stats
    movie_speeds_at_age = mean_speed_movie(age_mask);
    age_stats_movie(i, 1) = current_age;
    age_stats_movie(i, 2) = mean(movie_speeds_at_age);
    age_stats_movie(i, 3) = std(movie_speeds_at_age);
    age_stats_movie(i, 4) = length(movie_speeds_at_age); % count
    % movie mean and iqr
    age_stats_movie(i, 5) = median(movie_speeds_at_age);
    age_stats_movie(i, 6) = prctile(movie_speeds_at_age, 25);
    age_stats_movie(i, 7) = prctile(movie_speeds_at_age, 75);

    % SMT stats
    smt_speeds_at_age = mean_speed_smt(age_mask);
    age_stats_smt(i, 1) = current_age;
    age_stats_smt(i, 2) = mean(smt_speeds_at_age);
    age_stats_smt(i, 3) = std(smt_speeds_at_age);
    age_stats_smt(i, 4) = length(smt_speeds_at_age); % count
    % smt mean and iqr
    age_stats_smt(i, 5) = median(smt_speeds_at_age);
    age_stats_smt(i, 6) = prctile(smt_speeds_at_age, 25);
    age_stats_smt(i, 7) = prctile(smt_speeds_at_age, 75);

end


%% plot with fitted lines and shaded sd area
figure;


mean_speed_smt = cell2mat(smt_vdfc_median);
mean_speed_movie = cell2mat(movie_vdfc_median);
% scatter(age, mean_speed_rest, 'DisplayName', 'Rest');
hold on;
scatter(age, mean_speed_movie, 'DisplayName', 'Movie');
scatter(age, mean_speed_smt, 'DisplayName', 'SMT');



% scatter(age, cell2mat(movie_vdfc_median), 'DisplayName', 'Movie');

% plot sd
upper_bound_smt = age_stats_smt(:,2) + age_stats_smt(:,3);  % mean + std
lower_bound_smt = age_stats_smt(:,2) - age_stats_smt(:,3);  % mean - std
upper_bound_movie = age_stats_movie(:,2) + age_stats_movie(:,3);  % mean + std
lower_bound_movie = age_stats_movie(:,2) - age_stats_movie(:,3);  % mean - std
% upper_bound_rest = age_stats_rest(:,2) + age_stats_rest(:,3);  % mean + std
% lower_bound_rest = age_stats_rest(:,2) - age_stats_rest(:,3);  % mean - std

% get iqr upper and lower bounds
% upper_bound_rest = age_stats_rest(:,6);  % Q1
% lower_bound_rest = age_stats_rest(:,7);  % Q3
% upper_bound_movie = age_stats_movie(:,6);  % Q1
% lower_bound_movie = age_stats_movie(:,7);  % Q3
% upper_bound_smt = age_stats_smt(:,6);  % Q1
% lower_bound_smt = age_stats_smt(:,7);  % Q3

% Create filled area

% fill([age_stats_rest(:,1); flipud(age_stats_rest(:,1))],[upper_bound_rest; flipud(lower_bound_rest)], ...
%      [0.8 0.8 0.8], 'FaceAlpha', 0.3, 'EdgeColor', 'none','DisplayName', 'Mean ± SD');
fill([age_stats_movie(:,1); flipud(age_stats_movie(:,1))],[upper_bound_movie; flipud(lower_bound_movie)],...
   [0.8 0.8 0.8], 'FaceAlpha', 0.3, 'EdgeColor', 'none','DisplayName', 'Mean ± SD');
fill([age_stats_smt(:,1); flipud(age_stats_smt(:,1))],[upper_bound_smt; flipud(lower_bound_smt)], ...
     [0.8 0.8 0.8], 'FaceAlpha', 0.3, 'EdgeColor', 'none','DisplayName', 'Mean ± SD');

% fill([age_stats_rest(:,1); flipud(age_stats_rest(:,1))],[upper_bound_rest; flipud(lower_bound_rest)],[0.8 0.8 0.8], 'FaceAlpha', 0.3, 'EdgeColor', 'none', 'DisplayName', 'IQR');
% fill([age_stats_movie(:,1); flipud(age_stats_movie(:,1))],[upper_bound_movie; flipud(lower_bound_movie)],[0.8 0.8 0.8], 'FaceAlpha', 0.3, 'EdgeColor', 'none','DisplayName', 'IQR');
% fill([age_stats_smt(:,1); flipud(age_stats_smt(:,1))],[upper_bound_smt; flipud(lower_bound_smt)],[0.8 0.8 0.8], 'FaceAlpha', 0.3, 'EdgeColor', 'none','DisplayName', 'IQR');

% Fit a linear regression model
% mdl = fitlm(age, mean_speed_rest);
% Fit a linear regression model
mdl2 = fitlm(age, mean_speed_movie);
mdl3 = fitlm(age, mean_speed_smt);

% Plot the fitted line without confidence intervals
% plot(age, predict(mdl), 'DisplayName', 'Rest fit');
plot(age, predict(mdl2), 'DisplayName', 'Movie fit');
plot(age, predict(mdl3), 'DisplayName', 'SMT fit');

% Get p-values and R-squared values
% p_rest = mdl.Coefficients.pValue(2); % p-value for slope
p_movie = mdl2.Coefficients.pValue(2);
p_smt = mdl3.Coefficients.pValue(2);
% r2_rest = mdl.Rsquared.Ordinary;
r2_movie = mdl2.Rsquared.Ordinary;
r2_smt = mdl3.Rsquared.Ordinary;

% Spearman's correlation tests (ensure column vectors)
% [rho_rest, p_spear_rest] = corr(age(:), mean_speed_rest(:), 'Type', 'Spearman');
[rho_movie, p_spear_movie] = corr(age(:), mean_speed_movie(:), 'Type', 'Spearman');
[rho_smt, p_spear_smt] = corr(age(:), mean_speed_smt(:), 'Type', 'Spearman');

% Display results
fprintf('Spearman Correlation Results:\n');
% fprintf('Rest: rho = %.3f, p = %.3e\n', rho_rest, p_spear_rest);
% fprintf('Movie: rho = %.3f, p = %.3e\n', rho_movie, p_spear_movie);
% fprintf('SMT: rho = %.3f, p = %.3e\n', rho_smt, p_spear_smt);

% Add Spearman results to the plot text box
% text_str_updated = sprintf('Linear fit:\nRest: R² = %.3f, p = %.2e\nMovie: R² = %.3f, p = %.2e\nSMT: R² = %.3f, p = %.2e\n\nSpearman correlation:\nRest: ρ = %.3f, p = %.2e\nMovie: ρ = %.3f, p = %.2e\nSMT: ρ = %.3f, p = %.2e', ...
%     r2_rest, p_rest, r2_movie, p_movie, r2_smt, p_smt, ...
%     rho_rest, p_spear_rest, rho_movie, p_spear_movie, rho_smt, p_spear_smt);

text_str_updated = sprintf('Linear fit:\nMovie: R² = %.3f, p = %.2e\nSMT: R² = %.3f, p = %.2e\n\nSpearman correlation:\nMovie: ρ = %.3f, p = %.2e\nSMT: ρ = %.3f, p = %.2e', ...
    r2_movie, p_movie, r2_smt, p_smt, ...
    rho_movie, p_spear_movie, rho_smt, p_spear_smt);

% TextBox
text(0.02, 0.3, text_str_updated, 'Units', 'normalized', 'VerticalAlignment', 'top', ...
    'BackgroundColor', 'white','color','black', 'EdgeColor', 'black', 'FontSize', 10);
xlabel('Age');
ylabel('median vdFC Speeds');
% xlim([16 90]);
% title('Age vs mean vdFC Speed');
% title('Age vs vdFC Speeds');
legend('show');
hold off;
% print slope values
fprintf('Slope values:\n');
fprintf('Movie: %.6f\n', mdl2.Coefficients.Estimate(2));
fprintf('SMT: %.6f\n', mdl3.Coefficients.Estimate(2));


%% group by age - four groups
young_mask = age >= 18 & age <= 34;
middle_mask = age >= 35 & age <= 50;
old_mask = age >= 51 & age <= 65;
very_old_mask = age >= 66;

%% merge speed series of all subjects into a single vector for each group
young_speeds_movie = speeds_movie(young_mask);
middle_speeds_movie = speeds_movie(middle_mask);
old_speeds_movie = speeds_movie(old_mask);
very_old_speeds_movie = speeds_movie(very_old_mask);

% young_speeds_rest = speeds_rest(young_mask);
% middle_speeds_rest = speeds_rest(middle_mask);
% old_speeds_rest = speeds_rest(old_mask);
% very_old_speeds_rest = speeds_rest(very_old_mask);

young_speeds_smt = speeds_smt(young_mask);
middle_speeds_smt = speeds_smt(middle_mask);
old_speeds_smt = speeds_smt(old_mask);
very_old_speeds_smt = speeds_smt(very_old_mask);

disp("speeds filtered by age groups");

%% merge all speed series into single vector for each group
young_speeds_movie_all = cell2mat(young_speeds_movie);
middle_speeds_movie_all = cell2mat(middle_speeds_movie);
old_speeds_movie_all = cell2mat(old_speeds_movie);
very_old_speeds_movie_all = cell2mat(very_old_speeds_movie);

% young_speeds_rest_all = cell2mat(young_speeds_rest);
% middle_speeds_rest_all = cell2mat(middle_speeds_rest);
% old_speeds_rest_all = cell2mat(old_speeds_rest);
% very_old_speeds_rest_all = cell2mat(very_old_speeds_rest);

young_speeds_smt_all = cell2mat(young_speeds_smt);
middle_speeds_smt_all = cell2mat(middle_speeds_smt);
old_speeds_smt_all = cell2mat(old_speeds_smt);
very_old_speeds_smt_all = cell2mat(very_old_speeds_smt);
disp("all speeds merged into single vectors");

Labels = {'Young (18-34)', 'Middle (35-50)', 'Old (51-65)', 'Very Old (66-88)'};
% labels = {'Young (18-44)', 'Middle (45-65)', 'Old (66-88)'};
SpeedsAll_movie = {young_speeds_movie_all, middle_speeds_movie_all, old_speeds_movie_all, very_old_speeds_movie_all};
% SpeedsAll_rest = {young_speeds_rest_all, middle_speeds_rest_all, old_speeds_rest_all, very_old_speeds_rest_all};
SpeedsAll_smt = {young_speeds_smt_all, middle_speeds_smt_all, old_speeds_smt_all, very_old_speeds_smt_all};

%% Normalized histograms for each group and task
% [HistoYoung, HistoMiddle, HistoOld, HistoVeryOld] = BuildAgeGroupHistograms(SpeedsCell_movie, 50);
% figure;
[HistoYoung, HistoMiddle, HistoOld, HistoVeryOld] = BuildAgeGroupHistograms(SpeedsAll_movie, 20);
PlotAllAgeGroupsHistograms(HistoYoung, HistoMiddle, HistoOld, HistoVeryOld);

%% Plot movie vdFC distributions
% Create histograms for movie data
figure;
nbins = 20;

% Calculate histogram data manually
[young_counts_movie, bin_edges] = histcounts(young_speeds_movie, nbins, 'Normalization', 'probability');
[middle_counts_movie, ~] = histcounts(middle_speeds_movie, bin_edges, 'Normalization', 'probability');
[old_counts_movie, ~] = histcounts(old_speeds_movie, bin_edges, 'Normalization', 'probability');
% [very_old_counts_movie, ~] = histcounts(very_old_speeds_movie, bin_edges, 'Normalization', 'probability');
bin_centers_movie = (bin_edges(1:end-1) + bin_edges(2:end)) / 2;

% Plot with custom styling for Movie data
% plot(bin_centers_movie, young_counts_movie, 'b-', 'LineWidth', 2, 'DisplayName', '18-34 yrs');
plot(bin_centers_movie, young_counts_movie, 'b-', 'LineWidth', 2, 'DisplayName', '18-44 yrs');
hold on;
% plot(bin_centers_movie, middle_counts_movie, 'r-', 'LineWidth', 2, 'DisplayName', '35-50 yrs');
plot(bin_centers_movie, middle_counts_movie, 'r-', 'LineWidth', 2, 'DisplayName', '45-65 yrs');
% plot(bin_centers_movie, old_counts_movie, 'g-', 'LineWidth', 2, 'DisplayName', '51-65 yrs');
plot(bin_centers_movie, old_counts_movie, 'g-', 'LineWidth', 2, 'DisplayName', '66-88 yrs');
% plot(bin_centers_movie, very_old_counts_movie, 'm-', 'LineWidth', 2, 'DisplayName', '66-88 yrs');
legend('show');
xlabel('dFC Speed');
ylabel('Frequency Density');
title('Movie: vdFC Speed Distribution by Age Groups');
grid on;
hold off;

% Save the plot to output dir
saveas(gcf, fullfile(output_dir, 'vdfc_distribution_three_groups_movie.png'));


%% plot median speeds for tasks with age

figure;
scatter(age, cell2mat(movie_vdfc_median), 'filled', 'DisplayName', 'Movie');
hold on;
scatter(age, cell2mat(smt_vdfc_median), 'filled', 'DisplayName', 'SMT');

% fit linear models
mdl_movie = fitlm(age, cell2mat(movie_vdfc_median));
mdl_smt = fitlm(age, cell2mat(smt_vdfc_median));

% extract slope values
slope_movie = mdl_movie.Coefficients.Estimate(2);
slope_smt = mdl_smt.Coefficients.Estimate(2);

fprintf('Slope values:\n');
fprintf('Movie: %.6f\n', slope_movie);
fprintf('SMT: %.6f\n', slope_smt);

% plot fitted lines
plot(age, predict(mdl_movie), 'DisplayName', 'Movie fit');
plot(age, predict(mdl_smt), 'DisplayName', 'SMT fit');

% show fit stats
r2_movie = mdl_movie.Rsquared.Ordinary;
% r2_smt = mdl_smt.Rsquared.Ordinary;
p_movie = mdl_movie.Coefficients.pValue(2);
p_smt = mdl_smt.Coefficients.pValue(2);
% text_str = sprintf('Movie: R² = %.3f, p = %.2e\nSMT: R² = %.3f, p = %.2e', ...
%     r2_movie, p_movie, r2_smt, p_smt);
% TextBox
% text(0.02, 0.3, text_str, 'Units', 'normalized', 'VerticalAlignment', 'top', ...
%     'BackgroundColor', 'white','color','black', 'EdgeColor', 'black', 'FontSize', 10);
