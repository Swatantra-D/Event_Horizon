%% vdfc data plotting for middle window
% setup
clear all; close all; clc;
% Add dFCwalk toolbox to path if not already added
addpath('c:\Codes\Event_Horizon\dFCwalk-main\');
%% imports
movie_vdfc = load("C:\Datasets\Main\vdfc_variables\vdfc_results\vDFC_results_suman_movie_dtd.mat");
rst_vdfc = load("C:\Datasets\Main\vdfc_variables\vdfc_results\vDFC_results_suman_rst_dtd.mat");
smt_vdfc = load("C:\Datasets\Main\vdfc_variables\vdfc_results\vDFC_results_suman_smt_dtd.mat");
rst_raw = load("C:\Datasets\Main\camcan_preproc_data_suman\rest_sorted.mat");
movie_raw = load("C:\Datasets\Main\camcan_preproc_data_suman\movie_sorted.mat");
disp("loaded data");
age = movie_raw.movie_sorted(:,3); % age column
% convert age to numeric
age = cell2mat(age);
% image out dir
timestamp = datestr(now, 'yyyymmdd_HHMMSS');
output_dir = fullfile('C:\Datasets\Main\results', [timestamp 'vdfc_analysis_result']);
mkdir(output_dir);
% Access the variables loaded (assuming they are named consistently)
%% merge speed series columns per subject
speed_series_merged_movie = struct();
% Get the speed series data from movie_vdfc
all_speed_data = movie_vdfc.all_speed_series_movie; % Your 645 subjects data
% Get number of subjects
n_subj = size(all_speed_data.W8, 1); % Should be 645
% Merge all columns per subject (concatenate all windows for each subject)
merged_data = cell(n_subj, 1);
for subj = 1:n_subj
    subject_speeds = [];
    % Concatenate speed series from all windows (W6 to W25)
    for w = 6:25
        field_name = ['W' num2str(w)];
        if isfield(all_speed_data, field_name) && ~isempty(all_speed_data.(field_name){subj})
            subject_speeds = [subject_speeds; all_speed_data.(field_name){subj}];
        end
    end
    merged_data{subj} = subject_speeds;
end
% Store merged data
speed_series_merged_movie.all_windows = merged_data;
disp("Speed series merging completed - all windows combined per subject");

%% median per subject
median_speed_movie = zeros(n_subj, 1);
for subj = 1:n_subj
    median_speed_movie(subj) = median(speed_series_merged_movie.all_windows{subj});
end
%% plot age vs median speed with fitted correlation line
% Extract age data from movie_raw
% age = movie_raw.movie_sorted(:,3); % age column
% % convert age to numeric
% age = cell2mat(age);
% figure;
% scatter(age, median_speed_movie, 'filled');
% % Fit a linear regression model
% mdl = fitlm(age, median_speed_movie);
% % Plot the fitted line
% hold on;
% plot(mdl);
% xlabel('Age');
% ylabel('Median Speed');
% title('Age vs Median vdFC Speed');
% hold off;
%% do the same above for rest data
%% merge speed series columns per subject
speed_series_merged_rest = struct();
% Get the speed series data from rst_vdfc
all_speed_data = rst_vdfc.all_speed_series_movie; % Your 645 subjects data
% Get number of subjects
n_subj = size(all_speed_data.W8, 1); % Should be 645
% Merge all columns per subject (concatenate all windows for each subject)
merged_data = cell(n_subj, 1);
for subj = 1:n_subj
    subject_speeds = [];
    % Concatenate speed series from all windows (W6 to W25)
    for w = 7:30
        field_name = ['W' num2str(w)];
        if isfield(all_speed_data, field_name) && ~isempty(all_speed_data.(field_name){subj})
            subject_speeds = [subject_speeds; all_speed_data.(field_name){subj}];
        end
    end
    merged_data{subj} = subject_speeds;
end
% Store merged data
speed_series_merged_rest.all_windows = merged_data;
disp("Speed series merging completed - all windows combined per subject");

%% median per subject
median_speed_rest = zeros(n_subj, 1);
for subj = 1:n_subj
    median_speed_rest(subj) = median(speed_series_merged_rest.all_windows{subj});
end

%% merge speed series columns per subject
speed_series_merged_smt = struct();
% Get the speed series data from rst_vdfc
all_speed_data = smt_vdfc.all_speed_series_movie; % Your 645 subjects data
% Get number of subjects
n_subj = size(all_speed_data.W8, 1); % Should be 645
% Merge all columns per subject (concatenate all windows for each subject)
merged_data = cell(n_subj, 1);
for subj = 1:n_subj
    subject_speeds = [];
    % Concatenate speed series from all windows (W6 to W25)
    for w = 7:30
        field_name = ['W' num2str(w)];
        if isfield(all_speed_data, field_name) && ~isempty(all_speed_data.(field_name){subj})
            subject_speeds = [subject_speeds; all_speed_data.(field_name){subj}];
        end
    end
    merged_data{subj} = subject_speeds;
end
% Store merged data
speed_series_merged_smt.all_windows = merged_data;
disp("Speed series merging completed - all windows combined per subject");

%% median per subject
median_speed_smt = zeros(n_subj, 1);
for subj = 1:n_subj
    median_speed_smt(subj) = median(speed_series_merged_smt.all_windows{subj});
end
%% plot age vs median speed with fitted correlation line
age = movie_raw.movie_sorted(:,3); % age column
% convert age to numeric
age = cell2mat(age);
figure;
scatter(age, median_speed_rest, 'filled', 'DisplayName', 'Rest');
hold on;
scatter(age, median_speed_movie, 'DisplayName', 'Movie');
scatter(age, median_speed_smt, 'DisplayName', 'SMT');
% Fit a linear regression model
mdl = fitlm(age, median_speed_rest);
% Fit a linear regression model
mdl2 = fitlm(age, median_speed_movie);
mdl3 = fitlm(age, median_speed_smt);
% Plot the fitted line without confidence intervals
plot(age, predict(mdl), 'DisplayName', 'Rest Fit');
plot(age, predict(mdl2), 'DisplayName', 'Movie Fit');
plot(age, predict(mdl3), 'DisplayName', 'SMT Fit');
% Get p-values and R-squared values
p_rest = mdl.Coefficients.pValue(2); % p-value for slope
p_movie = mdl2.Coefficients.pValue(2);
p_smt = mdl3.Coefficients.pValue(2);
r2_rest = mdl.Rsquared.Ordinary;
r2_movie = mdl2.Rsquared.Ordinary;
r2_smt = mdl3.Rsquared.Ordinary;

% Spearman's correlation tests
[rho_rest, p_spear_rest] = corr(age, median_speed_rest, 'Type', 'Spearman');
[rho_movie, p_spear_movie] = corr(age, median_speed_movie, 'Type', 'Spearman');
[rho_smt, p_spear_smt] = corr(age, median_speed_smt, 'Type', 'Spearman');

% Display results
fprintf('Spearman Correlation Results:\n');
fprintf('Rest: rho = %.3f, p = %.3e\n', rho_rest, p_spear_rest);
fprintf('Movie: rho = %.3f, p = %.3e\n', rho_movie, p_spear_movie);
fprintf('SMT: rho = %.3f, p = %.3e\n', rho_smt, p_spear_smt);

% Add Spearman results to the plot text box
text_str_updated = sprintf('lm:\nRest: R² = %.3f, p = %.2e\nMovie: R² = %.3f, p = %.2e\nSMT: R² = %.3f, p = %.2e\n\nCC:\nRest: ρ = %.3f, p = %.2e\nMovie: ρ = %.3f, p = %.2e\nSMT: ρ = %.3f, p = %.2e', ...
    r2_rest, p_rest, r2_movie, p_movie, r2_smt, p_smt, ...
    rho_rest, p_spear_rest, rho_movie, p_spear_movie, rho_smt, p_spear_smt);

% Update the text box (replace the existing one)
text(0.02, 0.98, text_str_updated, 'Units', 'normalized', 'VerticalAlignment', 'top', ...
    'BackgroundColor', 'white', 'EdgeColor', 'black', 'FontSize', 9);
xlabel('Age');
ylabel('Median vdFC Speed');
title('Age vs Median vdFC Speed');
legend('show');
hold off;

%% binning the vdfc speeds for age groups

%group by age 
% Define age groups
% young_mask = age >= 18 & age <= 44;
% middle_mask = age >= 45 & age <= 65;
% old_mask = age >= 66 & age <= 88;
% % very_old_mask = age >= 86;

%group by age - four groups
young_mask = age >= 18 & age <= 35;
middle_mask = age >= 36 & age <= 55;
old_mask = age >= 56 & age <= 65;
very_old_mask = age >= 66;

% get the speeds for each group
young_speeds_movie = speed_series_merged_movie.all_windows(young_mask);
middle_speeds_movie = speed_series_merged_movie.all_windows(middle_mask);
old_speeds_movie = speed_series_merged_movie.all_windows(old_mask);
very_old_speeds_movie = speed_series_merged_movie.all_windows(very_old_mask);

young_speeds_rest = speed_series_merged_rest.all_windows(young_mask);
middle_speeds_rest = speed_series_merged_rest.all_windows(middle_mask);
old_speeds_rest = speed_series_merged_rest.all_windows(old_mask);
very_old_speeds_rest = speed_series_merged_rest.all_windows(very_old_mask);

young_speeds_smt = speed_series_merged_smt.all_windows(young_mask);
middle_speeds_smt = speed_series_merged_smt.all_windows(middle_mask);
old_speeds_smt = speed_series_merged_smt.all_windows(old_mask);
very_old_speeds_smt = speed_series_merged_smt.all_windows(very_old_mask);
disp("Grouped speeds by age");

%% plot distributions for movie data

% merge speeds into single arrays per group
young_speeds_movie = vertcat(young_speeds_movie{:});
middle_speeds_movie = vertcat(middle_speeds_movie{:});
old_speeds_movie = vertcat(old_speeds_movie{:});
very_old_speeds_movie = vertcat(very_old_speeds_movie{:});

young_speeds_rest = vertcat(young_speeds_rest{:});
middle_speeds_rest = vertcat(middle_speeds_rest{:});
old_speeds_rest = vertcat(old_speeds_rest{:});
very_old_speeds_rest = vertcat(very_old_speeds_rest{:});

young_speeds_smt = vertcat(young_speeds_smt{:});
middle_speeds_smt = vertcat(middle_speeds_smt{:});
old_speeds_smt = vertcat(old_speeds_smt{:});
very_old_speeds_smt = vertcat(very_old_speeds_smt{:});
disp("Merged speeds into single arrays per age group");

Labels = {'Young (18-34)', 'Middle (35-50)', 'Old (51-65)', 'Very Old (66-88)'};
% labels = {'Young (18-44)', 'Middle (45-65)', 'Old (66-88)'};
SpeedsCell_movie = {young_speeds_movie, middle_speeds_movie, old_speeds_movie, very_old_speeds_movie};
SpeedsCell_rest = {young_speeds_rest, middle_speeds_rest, old_speeds_rest, very_old_speeds_rest};
SpeedsCell_smt = {young_speeds_smt, middle_speeds_smt, old_speeds_smt, very_old_speeds_smt};

%% Plot movie vdFC distributions
% Create histograms for movie data
figure;
nbins = 100;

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
%% Plot distributions for Rest data
figure;

% Calculate histogram data for rest
[young_counts_rest, bin_edges_rest] = histcounts(young_speeds_rest, nbins, 'Normalization', 'probability');
bin_centers_rest = (bin_edges_rest(1:end-1) + bin_edges_rest(2:end)) / 2;

[middle_counts_rest, ~] = histcounts(middle_speeds_rest, bin_edges_rest, 'Normalization', 'probability');
[old_counts_rest, ~] = histcounts(old_speeds_rest, bin_edges_rest, 'Normalization', 'probability');
% [very_old_counts_rest, ~] = histcounts(very_old_speeds_rest, bin_edges_rest, 'Normalization', 'probability');

% Plot with custom styling for Rest data
% plot(bin_centers_rest, young_counts_rest, 'b-', 'LineWidth', 2, 'DisplayName', '18-34 yrs');
plot(bin_centers_rest, young_counts_rest, 'b-', 'LineWidth', 2, 'DisplayName', '18-44 yrs');
hold on;
% plot(bin_centers_rest, middle_counts_rest, 'r-', 'LineWidth', 2, 'DisplayName', '35-50 yrs');
plot(bin_centers_rest, middle_counts_rest, 'r-', 'LineWidth', 2, 'DisplayName', '45-65 yrs');
% plot(bin_centers_rest, old_counts_rest, 'g-', 'LineWidth', 2, 'DisplayName', '51-65 yrs');
plot(bin_centers_rest, old_counts_rest, 'g-', 'LineWidth', 2, 'DisplayName', '66-88 yrs');
% plot(bin_centers_rest, very_old_counts_rest, 'm-', 'LineWidth', 2, 'DisplayName', '66-88 yrs');
legend('show');
xlabel('dFC Speed');
ylabel('Frequency Density');
title('Rest: vdFC Speed Distribution by Age Groups');
grid on;
hold off;

% Save the plot to output dir
saveas(gcf, fullfile(output_dir, 'vdfc_distribution_three_groups_rest.png'));

%% Plot distributions for SMT data
figure;

% Calculate histogram data for SMT
[young_counts_smt, bin_edges_smt] = histcounts(young_speeds_smt, nbins, 'Normalization', 'probability');
bin_centers_smt = (bin_edges_smt(1:end-1) + bin_edges_smt(2:end)) / 2;

[middle_counts_smt, ~] = histcounts(middle_speeds_smt, bin_edges_smt, 'Normalization', 'probability');
[old_counts_smt, ~] = histcounts(old_speeds_smt, bin_edges_smt, 'Normalization', 'probability');
[very_old_counts_smt, ~] = histcounts(very_old_speeds_smt, bin_edges_smt, 'Normalization', 'probability');

% Plot with custom styling for SMT data
plot(bin_centers_smt, young_counts_smt, 'b-', 'LineWidth', 2, 'DisplayName', '18-34 yrs');
hold on;
plot(bin_centers_smt, middle_counts_smt, 'r-', 'LineWidth', 2, 'DisplayName', '35-50 yrs');
plot(bin_centers_smt, old_counts_smt, 'g-', 'LineWidth', 2, 'DisplayName', '51-65 yrs');
plot(bin_centers_smt, very_old_counts_smt, 'm-', 'LineWidth', 2, 'DisplayName', '66-88 yrs');
legend('show');
xlabel('dFC Speed');
ylabel('Frequency Density');
title('SMT: vdFC Speed Distribution by Age Groups');
grid on;
hold off;

% Save the plot to output dir
saveas(gcf, fullfile(output_dir, 'vdfc_distribution_all_groups_smt.png'));


%% Plot movie vdFC distributions as histograms
figure;
nbins = 100;

% Create overlapping histograms with transparency
colors = [0 0.4470 0.7410; 0.8500 0.3250 0.0980; 0.9290 0.6940 0.1250; 0.4940 0.1840 0.5560]; % Blue, Red, Yellow, Purple

histogram(young_speeds_smt, nbins, 'Normalization', 'probability', ...
         'FaceAlpha', 0.6, 'EdgeColor', 'none', 'FaceColor', colors(1,:), ...
         'DisplayName', '18-34 yrs');
hold on;
% histogram(middle_speeds_movie, nbins, 'Normalization', 'probability', ...
%          'FaceAlpha', 0.6, 'EdgeColor', 'none', 'FaceColor', colors(2,:), ...
%          'DisplayName', '35-50 yrs');
histogram(old_speeds_smt, nbins, 'Normalization', 'probability', ...
         'FaceAlpha', 0.6, 'EdgeColor', 'none', 'FaceColor', colors(3,:), ...
         'DisplayName', '51-65 yrs');
% histogram(very_old_speeds_movie, nbins, 'Normalization', 'probability', ...
%          'FaceAlpha', 0.6, 'EdgeColor', 'none', 'FaceColor', colors(4,:), ...
%          'DisplayName', '66-88 yrs');

xlabel('dFC Speed');
ylabel('Probability');
title('SMT: vdFC Speed Distribution by Age Groups');
legend('show', 'Location', 'best');
grid on;
hold off;

% Save the plot to output dir
saveas(gcf, fullfile(output_dir, 'vdfc_histogram_smt_YVO.png'));

%% Alternative: Side-by-side subplots for clearer visualization
figure;
nbins = 100;

subplot(2,2,1);
histogram(young_speeds_smt, nbins, 'Normalization', 'probability', 'FaceColor', colors(1,:));
title('Young (18-34 yrs)');
xlabel('dFC Speed');
xlim([0 0.5]);
ylim([0 0.16]);
ylabel('Probability');
grid on;

subplot(2,2,2);
histogram(middle_speeds_smt, nbins, 'Normalization', 'probability', 'FaceColor', colors(2,:));
title('Middle (35-50 yrs)');
xlabel('dFC Speed');
ylabel('Probability');
xlim([0 0.5]);
ylim([0 0.16]);
grid on;

subplot(2,2,3);
histogram(old_speeds_smt, nbins, 'Normalization', 'probability', 'FaceColor', colors(3,:));
title('Old (51-65 yrs)');
xlabel('dFC Speed');
ylabel('Probability');
xlim([0 0.5]);
ylim([0 0.16]);
grid on;

subplot(2,2,4);
histogram(very_old_speeds_smt, nbins, 'Normalization', 'probability', 'FaceColor', colors(4,:));
title('Very Old (66-88 yrs)');
xlabel('dFC Speed');
ylabel('Probability');
xlim([0 0.5]);
ylim([0 0.16]);
grid on;

sgtitle('SMT: vdFC Speed Distributions by Age Groups');

% Save the subplot version
saveas(gcf, fullfile(output_dir, 'vdfc_histogram_subplots_SMT.fig'));
saveas(gcf, fullfile(output_dir, 'vdfc_histogram_subplots_SMT.png'));

%% raincloud plots for movie data per age group
figure;
% Prepare data for raincloud plot
% age_groups = {'35-50 yrs', '35-50 yrs', '51-65 yrs', '66-88 yrs'};
age_groups = {'18-44 yrs', '45-65 yrs', '66-88 yrs'};
% all_data = {young_speeds_movie, middle_speeds_movie, old_speeds_movie, very_old_speeds_movie};
% all_data = {young_speeds_rest, middle_speeds_rest, old_speeds_rest, very_old_speeds_rest};
% all_data = {young_speeds_smt, middle_speeds_smt, old_speeds_smt, very_old_speeds_smt};
all_data = {young_speeds_movie, middle_speeds_movie, old_speeds_movie};
colors = [0 0.4470 0.7410; 0.8500 0.3250 0.0980; 0.9290 0.6940 0.1250; 0.4940 0.1840 0.5560]; % Blue, Red, Yellow, Purple


% Create raincloud-style plot with vertical orientation
for i = 1:3
    y_pos = i;
    data = all_data{i};

    % 1. Violin plot (probability density on the side) - horizontal
    [f, xi] = ksdensity(data);
    f_norm = f / max(f) * 0.3; % Normalize and scale
    
    % Plot violin horizontally (cloud part)
    fill([f_norm + y_pos, fliplr(-f_norm + y_pos)], [xi, fliplr(xi)], colors(i,:), ...
         'FaceAlpha', 0.6, 'EdgeColor', 'none');
    hold on;
    
    % 2. Box plot elements
    q25 = prctile(data, 25);
    q75 = prctile(data, 75);
    med = median(data);

    
    % Draw median line (horizontal)
    line([y_pos-0.3, y_pos+0.3], [med, med], 'Color', 'red', 'LineWidth', 2);
    
end

% Customize plot
set(gca, 'XTick', 1:3, 'XTickLabel', age_groups);
ylabel('vdFC Speed');
xlabel('Age Groups');
title('Movie: vdFC Speed Distribution by Age Groups');
% xlim([0.5, 0.5]);
ylim([-0.05,  0.2]);
grid on;
hold off;
saveas(gcf, fullfile(output_dir, 'raincloud_movie_three_groups_vdfc.png'));
saveas(gcf, fullfile(output_dir, 'raincloud_movie_three_groups_vdfc.fig'));


%% searching for gender based differences

% Load metadata and get matching subjects
metadata = readtable('C:\Datasets\Main\camCAN_data_ordered_as_sumans_data.csv');
subject_ids = movie_raw.movie_sorted(:,1);

% Get metadata subject IDs (last column) and gender info
metadata_subject_ids = metadata{:, end};
gender_info = metadata.Sex; % or whatever the gender column is named

% Find matching indices between subject_ids and metadata
[~, idx_subject_ids, idx_metadata] = intersect(subject_ids, metadata_subject_ids, 'stable');

% Get gender for matched subjects only
matched_gender = gender_info(idx_metadata);

% Get indices for male and female participants
male_idx = idx_subject_ids(strcmp(matched_gender, 'M') | strcmp(matched_gender, 'Male'));
female_idx = idx_subject_ids(strcmp(matched_gender, 'F') | strcmp(matched_gender, 'Female'));

% Display results
fprintf('Total matched subjects: %d\n', length(idx_subject_ids));
fprintf('Male participants: %d\n', length(male_idx));
fprintf('Female participants: %d\n', length(female_idx));
fprintf('First few male indices: '); disp(male_idx(1:min(5, length(male_idx)))');
fprintf('First few female indices: '); disp(female_idx(1:min(5, length(female_idx)))');

%% plot the median vdfc values vs age for male and female

% Get median speeds for male and female participants
male_median_movie = median_speed_movie(male_idx);
female_median_movie = median_speed_movie(female_idx);

male_median_rest = median_speed_rest(male_idx);
female_median_rest = median_speed_rest(female_idx);

male_median_smt = median_speed_smt(male_idx);
female_median_smt = median_speed_smt(female_idx);

% Get corresponding ages
male_age = age(male_idx);
female_age = age(female_idx);


% Plot scatter plots with fitted lines for all three tasks
figure;

% Movie task
subplot(2,2,1);
scatter(male_age, male_median_movie, 'b', 'filled', 'DisplayName', 'Male');
hold on;
scatter(female_age, female_median_movie, 'r', 'filled', 'DisplayName', 'Female');

% Fit linear models
mdl_male_movie = fitlm(male_age, male_median_movie);
mdl_female_movie = fitlm(female_age, female_median_movie);

% Plot fitted lines
plot(male_age, predict(mdl_male_movie), 'b-', 'LineWidth', 2, 'DisplayName', 'Male Fit');
plot(female_age, predict(mdl_female_movie), 'r-', 'LineWidth', 2, 'DisplayName', 'Female Fit');

% Get statistics
p_male_movie = mdl_male_movie.Coefficients.pValue(2);
p_female_movie = mdl_female_movie.Coefficients.pValue(2);
r2_male_movie = mdl_male_movie.Rsquared.Ordinary;
r2_female_movie = mdl_female_movie.Rsquared.Ordinary;

% Spearman correlation
[rho_male_movie, p_spear_male_movie] = corr(male_age, male_median_movie, 'Type', 'Spearman');
[rho_female_movie, p_spear_female_movie] = corr(female_age, female_median_movie, 'Type', 'Spearman');

xlabel('Age'); ylabel('Median vdFC Speed');
title('Movie Task: Male vs Female');
legend('show');

% Rest task
subplot(2,2,2);
scatter(male_age, male_median_rest, 'b', 'filled', 'DisplayName', 'Male');
hold on;
scatter(female_age, female_median_rest, 'r', 'filled', 'DisplayName', 'Female');

mdl_male_rest = fitlm(male_age, male_median_rest);
mdl_female_rest = fitlm(female_age, female_median_rest);

plot(male_age, predict(mdl_male_rest), 'b-', 'LineWidth', 2, 'DisplayName', 'Male Fit');
plot(female_age, predict(mdl_female_rest), 'r-', 'LineWidth', 2, 'DisplayName', 'Female Fit');

p_male_rest = mdl_male_rest.Coefficients.pValue(2);
p_female_rest = mdl_female_rest.Coefficients.pValue(2);
r2_male_rest = mdl_male_rest.Rsquared.Ordinary;
r2_female_rest = mdl_female_rest.Rsquared.Ordinary;

[rho_male_rest, p_spear_male_rest] = corr(male_age, male_median_rest, 'Type', 'Spearman');
[rho_female_rest, p_spear_female_rest] = corr(female_age, female_median_rest, 'Type', 'Spearman');

xlabel('Age'); ylabel('Median vdFC Speed');
title('Rest Task: Male vs Female');
legend('show');

% SMT task
subplot(2,2,3);
scatter(male_age, male_median_smt, 'b', 'filled', 'DisplayName', 'Male');
hold on;
scatter(female_age, female_median_smt, 'r', 'filled', 'DisplayName', 'Female');

mdl_male_smt = fitlm(male_age, male_median_smt);
mdl_female_smt = fitlm(female_age, female_median_smt);

plot(male_age, predict(mdl_male_smt), 'b-', 'LineWidth', 2, 'DisplayName', 'Male Fit');
plot(female_age, predict(mdl_female_smt), 'r-', 'LineWidth', 2, 'DisplayName', 'Female Fit');

p_male_smt = mdl_male_smt.Coefficients.pValue(2);
p_female_smt = mdl_female_smt.Coefficients.pValue(2);
r2_male_smt = mdl_male_smt.Rsquared.Ordinary;
r2_female_smt = mdl_female_smt.Rsquared.Ordinary;

[rho_male_smt, p_spear_male_smt] = corr(male_age, male_median_smt, 'Type', 'Spearman');
[rho_female_smt, p_spear_female_smt] = corr(female_age, female_median_smt, 'Type', 'Spearman');

xlabel('Age'); ylabel('Median vdFC Speed');
title('SMT Task: Male vs Female');
legend('show');

% Statistics summary
subplot(2,2,4);
axis off;

text_str = sprintf(['Linear Model Results:\n\n' ...
    'Movie:\n' ...
    'Male: R²=%.3f, p=%.2e\n' ...
    'Female: R²=%.3f, p=%.2e\n\n' ...
    'Rest:\n' ...
    'Male: R²=%.3f, p=%.2e\n' ...
    'Female: R²=%.3f, p=%.2e\n\n' ...
    'SMT:\n' ...
    'Male: R²=%.3f, p=%.2e\n' ...
    'Female: R²=%.3f, p=%.2e\n\n' ...
    'Spearman Correlations:\n' ...
    'Movie: M ρ=%.3f, F ρ=%.3f\n' ...
    'Rest: M ρ=%.3f, F ρ=%.3f\n' ...
    'SMT: M ρ=%.3f, F ρ=%.3f'], ...
    r2_male_movie, p_male_movie, r2_female_movie, p_female_movie, ...
    r2_male_rest, p_male_rest, r2_female_rest, p_female_rest, ...
    r2_male_smt, p_male_smt, r2_female_smt, p_female_smt, ...
    rho_male_movie, rho_female_movie, rho_male_rest, rho_female_rest, ...
    rho_male_smt, rho_female_smt);

text(0.1, 0.9, text_str, 'Units', 'normalized', 'VerticalAlignment', 'top', ...
    'FontSize', 9, 'BackgroundColor', 'white', 'EdgeColor', 'black');

sgtitle('Male vs Female: Age vs Median vdFC Speed with Linear Fits');

% Save plot
saveas(gcf, fullfile(output_dir, 'male_vs_female_linear_fits.png'));
saveas(gcf, fullfile(output_dir, 'male_vs_female_linear_fits.fig'));

% Print detailed results
fprintf('\n=== Linear Model Results: Male vs Female ===\n');
fprintf('Movie Task:\n');
fprintf('  Male: R² = %.3f, p = %.2e, ρ = %.3f\n', r2_male_movie, p_male_movie, rho_male_movie);
fprintf('  Female: R² = %.3f, p = %.2e, ρ = %.3f\n', r2_female_movie, p_female_movie, rho_female_movie);
fprintf('Rest Task:\n');
fprintf('  Male: R² = %.3f, p = %.2e, ρ = %.3f\n', r2_male_rest, p_male_rest, rho_male_rest);
fprintf('  Female: R² = %.3f, p = %.2e, ρ = %.3f\n', r2_female_rest, p_female_rest, rho_female_rest);
fprintf('SMT Task:\n');
fprintf('  Male: R² = %.3f, p = %.2e, ρ = %.3f\n', r2_male_smt, p_male_smt, rho_male_smt);
fprintf('  Female: R² = %.3f, p = %.2e, ρ = %.3f\n', r2_female_smt, p_female_smt, rho_female_smt);


%% Komogrov Smirnov test

tasks = {'Movie', 'Rest', 'SMT'};
tasks_data = {
    {young_speeds_movie, middle_speeds_movie, old_speeds_movie, very_old_speeds_movie},
    {young_speeds_rest, middle_speeds_rest, old_speeds_rest, very_old_speeds_rest},
    {young_speeds_smt, middle_speeds_smt, old_speeds_smt, very_old_speeds_smt}
};
age_groups = {'18-35 yrs', '36-55 yrs', '56-65 yrs', '66-88 yrs'};

fprintf('\n=== Kolmogorov-Smirnov Test Results ===\n\n');

% Initialize storage for results
results_table = {};
p_matrix = zeros(3, 6); % 3 tasks x 6 comparisons
comparison_labels = {};
row = 1;

% Loop through tasks and age group comparisons
for t = 1:3
    fprintf('%s Task:\n', tasks{t});
    comp_idx = 1;
    
    for i = 1:3
        for j = i+1:4
            [h, p, ks_stat] = kstest2(tasks_data{t}{i}, tasks_data{t}{j});
            
            % Store results for CSV
            results_table(row,:) = {tasks{t}, age_groups{i}, age_groups{j}, ks_stat, p, h};
            
            % Store p-values for heatmap
            p_matrix(t, comp_idx) = p;
            
            % Create comparison labels (only once)
            if t == 1
                comparison_labels{comp_idx} = sprintf('%s vs %s', ...
                    strrep(age_groups{i}, ' yrs', ''), strrep(age_groups{j}, ' yrs', ''));
            end
            
            % Determine significance
            if p < 0.001, sig = '***';
            elseif p < 0.01, sig = '**';
            elseif p < 0.05, sig = '*';
            else, sig = 'ns';
            end
            
            fprintf('  %s vs %s: KS=%.3f, p=%.2e %s\n', ...
                age_groups{i}, age_groups{j}, ks_stat, p, sig);
            
            row = row + 1;
            comp_idx = comp_idx + 1;
        end
    end
    fprintf('\n');
end

% Save results to CSV
results_tbl = cell2table(results_table, 'VariableNames', ...
    {'Task', 'Group1', 'Group2', 'KS_Statistic', 'p_value', 'Significant'});
csv_filename = fullfile(output_dir, 'KS_test_results_4groups.csv');
writetable(results_tbl, csv_filename);

% Create heatmap visualization
figure;
imagesc(-log10(p_matrix));
colormap(flipud(hot)); 
colorbar;
set(gca, 'XTick', 1:6, 'XTickLabel', comparison_labels, 'XTickLabelRotation', 45);
set(gca, 'YTick', 1:3, 'YTickLabel', tasks);
title('KS Test Results (-log_{10}(p-value))');
xlabel('Age Group Comparisons');
ylabel('Tasks');

% Add significance annotations
for i = 1:3
    for j = 1:6
        if p_matrix(i,j) < 0.001, txt = '***';
        elseif p_matrix(i,j) < 0.01, txt = '**';
        elseif p_matrix(i,j) < 0.05, txt = '*';
        else, txt = 'ns'; end
        text(j, i, txt, 'HorizontalAlignment', 'center', 'Color', 'white', ...
            'FontWeight', 'bold', 'FontSize', 10);
    end
end

% Save heatmap
heatmap_filename = fullfile(output_dir, 'KS_test_heatmap_4groups.png');
saveas(gcf, heatmap_filename);
saveas(gcf, fullfile(output_dir, 'KS_test_heatmap_4groups.fig'));

fprintf('*** p<0.001, ** p<0.01, * p<0.05, ns = not significant\n');
fprintf('Results saved to:\n');
fprintf('- CSV: %s\n', csv_filename);
fprintf('- Heatmap: %s\n', heatmap_filename);

%% Memory scores correlation with median vdFC values

% Extract memory scores from metadata for matched subjects
log_mem_del = metadata.Log_Mem_Del(idx_metadata);
long_mem_imm = metadata.Log_Mem_Imm(idx_metadata);

% Get median vdFC values for matched subjects
matched_median_movie = median_speed_movie(idx_subject_ids);
matched_median_rest = median_speed_rest(idx_subject_ids);
matched_median_smt = median_speed_smt(idx_subject_ids);

% Remove subjects with missing memory scores
valid_del = ~isnan(log_mem_del);
valid_imm = ~isnan(long_mem_imm);

fprintf('\n=== Memory Scores Correlation with Median vdFC ===\n');

% Log_Mem_Del correlations
fprintf('\nLog_Mem_Del Correlations:\n');
fprintf('Valid subjects with Log_Mem_Del scores: %d\n', sum(valid_del));

% Pearson correlations
[r_del_movie_p, p_del_movie_p] = corr(log_mem_del(valid_del), matched_median_movie(valid_del), 'Type', 'Pearson');
[r_del_rest_p, p_del_rest_p] = corr(log_mem_del(valid_del), matched_median_rest(valid_del), 'Type', 'Pearson');
[r_del_smt_p, p_del_smt_p] = corr(log_mem_del(valid_del), matched_median_smt(valid_del), 'Type', 'Pearson');

% Spearman correlations
[r_del_movie_s, p_del_movie_s] = corr(log_mem_del(valid_del), matched_median_movie(valid_del), 'Type', 'Spearman');
[r_del_rest_s, p_del_rest_s] = corr(log_mem_del(valid_del), matched_median_rest(valid_del), 'Type', 'Spearman');
[r_del_smt_s, p_del_smt_s] = corr(log_mem_del(valid_del), matched_median_smt(valid_del), 'Type', 'Spearman');

fprintf('Movie: Pearson r=%.3f (p=%.3e), Spearman ρ=%.3f (p=%.3e)\n', r_del_movie_p, p_del_movie_p, r_del_movie_s, p_del_movie_s);
fprintf('Rest:  Pearson r=%.3f (p=%.3e), Spearman ρ=%.3f (p=%.3e)\n', r_del_rest_p, p_del_rest_p, r_del_rest_s, p_del_rest_s);
fprintf('SMT:   Pearson r=%.3f (p=%.3e), Spearman ρ=%.3f (p=%.3e)\n', r_del_smt_p, p_del_smt_p, r_del_smt_s, p_del_smt_s);

% Long_Mem_Imm correlations
fprintf('\nLong_Mem_Imm Correlations:\n');
fprintf('Valid subjects with Long_Mem_Imm scores: %d\n', sum(valid_imm));

% Pearson correlations
[r_imm_movie_p, p_imm_movie_p] = corr(long_mem_imm(valid_imm), matched_median_movie(valid_imm), 'Type', 'Pearson');
[r_imm_rest_p, p_imm_rest_p] = corr(long_mem_imm(valid_imm), matched_median_rest(valid_imm), 'Type', 'Pearson');
[r_imm_smt_p, p_imm_smt_p] = corr(long_mem_imm(valid_imm), matched_median_smt(valid_imm), 'Type', 'Pearson');

% Spearman correlations
[r_imm_movie_s, p_imm_movie_s] = corr(long_mem_imm(valid_imm), matched_median_movie(valid_imm), 'Type', 'Spearman');
[r_imm_rest_s, p_imm_rest_s] = corr(long_mem_imm(valid_imm), matched_median_rest(valid_imm), 'Type', 'Spearman');
[r_imm_smt_s, p_imm_smt_s] = corr(long_mem_imm(valid_imm), matched_median_smt(valid_imm), 'Type', 'Spearman');

fprintf('Movie: Pearson r=%.3f (p=%.3e), Spearman ρ=%.3f (p=%.3e)\n', r_imm_movie_p, p_imm_movie_p, r_imm_movie_s, p_imm_movie_s);
fprintf('Rest:  Pearson r=%.3f (p=%.3e), Spearman ρ=%.3f (p=%.3e)\n', r_imm_rest_p, p_imm_rest_p, r_imm_rest_s, p_imm_rest_s);
fprintf('SMT:   Pearson r=%.3f (p=%.3e), Spearman ρ=%.3f (p=%.3e)\n', r_imm_smt_p, p_imm_smt_p, r_imm_smt_s, p_imm_smt_s);

%% Plot memory scores vs median vdFC with linear fits
figure;

% Log_Mem_Del plots
subplot(2,3,1);
scatter(log_mem_del(valid_del), matched_median_movie(valid_del), 'filled');
hold on;
% Add fit line
mdl = fitlm(log_mem_del(valid_del), matched_median_movie(valid_del));
plot(log_mem_del(valid_del), predict(mdl), 'r-', 'LineWidth', 2);
xlabel('Log Mem Del Score'); ylabel('Median vdFC Speed');
title(sprintf('Movie: Log Mem Del\nr=%.3f, p=%.2e', r_del_movie_p, p_del_movie_p));

subplot(2,3,2);
scatter(log_mem_del(valid_del), matched_median_rest(valid_del), 'filled');
hold on;
mdl = fitlm(log_mem_del(valid_del), matched_median_rest(valid_del));
plot(log_mem_del(valid_del), predict(mdl), 'r-', 'LineWidth', 2);
xlabel('Log Mem Del Score'); ylabel('Median vdFC Speed');
title(sprintf('Rest: Log Mem Del\nr=%.3f, p=%.2e', r_del_rest_p, p_del_rest_p));

subplot(2,3,3);
scatter(log_mem_del(valid_del), matched_median_smt(valid_del), 'filled');
hold on;
mdl = fitlm(log_mem_del(valid_del), matched_median_smt(valid_del));
plot(log_mem_del(valid_del), predict(mdl), 'r-', 'LineWidth', 2);
xlabel('Log Mem Del Score'); ylabel('Median vdFC Speed');
title(sprintf('SMT: Log Mem Del\nr=%.3f, p=%.2e', r_del_smt_p, p_del_smt_p));

% Long_Mem_Imm plots
subplot(2,3,4);
scatter(long_mem_imm(valid_imm), matched_median_movie(valid_imm), 'filled');
hold on;
mdl = fitlm(long_mem_imm(valid_imm), matched_median_movie(valid_imm));
plot(long_mem_imm(valid_imm), predict(mdl), 'r-', 'LineWidth', 2);
xlabel('Long Mem Imm Score'); ylabel('Median vdFC Speed');
title(sprintf('Movie: Long Mem Imm\nr=%.3f, p=%.2e', r_imm_movie_p, p_imm_movie_p));

subplot(2,3,5);
scatter(long_mem_imm(valid_imm), matched_median_rest(valid_imm), 'filled');
hold on;
mdl = fitlm(long_mem_imm(valid_imm), matched_median_rest(valid_imm));
plot(long_mem_imm(valid_imm), predict(mdl), 'r-', 'LineWidth', 2);
xlabel('Long Mem Imm Score'); ylabel('Median vdFC Speed');
title(sprintf('Rest: Long Mem Imm\nr=%.3f, p=%.2e', r_imm_rest_p, p_imm_rest_p));

subplot(2,3,6);
scatter(long_mem_imm(valid_imm), matched_median_smt(valid_imm), 'filled');
hold on;
mdl = fitlm(long_mem_imm(valid_imm), matched_median_smt(valid_imm));
plot(long_mem_imm(valid_imm), predict(mdl), 'r-', 'LineWidth', 2);
xlabel('Long Mem Imm Score'); ylabel('Median vdFC Speed');
title(sprintf('SMT: Long Mem Imm\nr=%.3f, p=%.2e', r_imm_smt_p, p_imm_smt_p));

sgtitle('Memory Scores vs Median vdFC Speed (LM)');

%% Save correlation results to CSV
memory_corr_results = {
    'Log_Mem_Del', 'Movie', r_del_movie_p, p_del_movie_p, r_del_movie_s, p_del_movie_s;
    'Log_Mem_Del', 'Rest', r_del_rest_p, p_del_rest_p, r_del_rest_s, p_del_rest_s;
    'Log_Mem_Del', 'SMT', r_del_smt_p, p_del_smt_p, r_del_smt_s, p_del_smt_s;
    'Long_Mem_Imm', 'Movie', r_imm_movie_p, p_imm_movie_p, r_imm_movie_s, p_imm_movie_s;
    'Long_Mem_Imm', 'Rest', r_imm_rest_p, p_imm_rest_p, r_imm_rest_s, p_imm_rest_s;
    'Long_Mem_Imm', 'SMT', r_imm_smt_p, p_imm_smt_p, r_imm_smt_s, p_imm_smt_s
};

memory_corr_table = cell2table(memory_corr_results, 'VariableNames', ...
    {'Memory_Score', 'Task', 'Pearson_r', 'Pearson_p', 'Spearman_rho', 'Spearman_p'});
writetable(memory_corr_table, fullfile(output_dir, 'memory_vdfc_correlations.csv'));

fprintf('\nResults saved to: %s\n', output_dir);

%% Memory scores correlation with median vdFC values by age groups

% Define age groups (using 3 groups for cleaner analysis)
young_mask_matched = age(idx_subject_ids) >= 18 & age(idx_subject_ids) <= 44;
middle_mask_matched = age(idx_subject_ids) >= 45 & age(idx_subject_ids) <= 65;
old_mask_matched = age(idx_subject_ids) >= 66 & age(idx_subject_ids) <= 88;

age_group_names = {'Young (18-44)', 'Middle (45-65)', 'Old (66-88)'};
age_masks = {young_mask_matched, middle_mask_matched, old_mask_matched};

% Extract memory scores from metadata for matched subjects
log_mem_del = metadata.Log_Mem_Del(idx_metadata);
long_mem_imm = metadata.Log_Mem_Imm(idx_metadata);

% Get median vdFC values for matched subjects
matched_median_movie = median_speed_movie(idx_subject_ids);
matched_median_rest = median_speed_rest(idx_subject_ids);
matched_median_smt = median_speed_smt(idx_subject_ids);

fprintf('\n=== Memory Scores Correlation by Age Groups ===\n');

% Initialize results storage
age_memory_results = {};
result_row = 1;

%% Analysis by age group
for group_idx = 1:3
    group_mask = age_masks{group_idx};
    group_name = age_group_names{group_idx};
    
    fprintf('\n--- %s ---\n', group_name);
    fprintf('Total subjects in group: %d\n', sum(group_mask));
    
    % Get data for this age group
    group_log_mem = log_mem_del(group_mask);
    group_long_mem = long_mem_imm(group_mask);
    group_movie = matched_median_movie(group_mask);
    group_rest = matched_median_rest(group_mask);
    group_smt = matched_median_smt(group_mask);
    
    % Valid data masks
    valid_del = ~isnan(group_log_mem);
    valid_imm = ~isnan(group_long_mem);
    
    fprintf('Subjects with Log_Mem_Del: %d\n', sum(valid_del));
    fprintf('Subjects with Long_Mem_Imm: %d\n', sum(valid_imm));
    
    % Log Memory Delayed correlations
    if sum(valid_del) > 10  % Only analyze if enough subjects
        fprintf('\nLog Memory Delayed Correlations:\n');
        
        [r_del_movie, p_del_movie] = corr(group_log_mem(valid_del), group_movie(valid_del), 'Type', 'Pearson');
        [r_del_rest, p_del_rest] = corr(group_log_mem(valid_del), group_rest(valid_del), 'Type', 'Pearson');
        [r_del_smt, p_del_smt] = corr(group_log_mem(valid_del), group_smt(valid_del), 'Type', 'Pearson');
        
        fprintf('Movie: r=%.3f, p=%.3e\n', r_del_movie, p_del_movie);
        fprintf('Rest:  r=%.3f, p=%.3e\n', r_del_rest, p_del_rest);
        fprintf('SMT:   r=%.3f, p=%.3e\n', r_del_smt, p_del_smt);
        
        % Store results
        age_memory_results(result_row,:) = {group_name, 'Log_Mem_Del', 'Movie', r_del_movie, p_del_movie, sum(valid_del)};
        age_memory_results(result_row+1,:) = {group_name, 'Log_Mem_Del', 'Rest', r_del_rest, p_del_rest, sum(valid_del)};
        age_memory_results(result_row+2,:) = {group_name, 'Log_Mem_Del', 'SMT', r_del_smt, p_del_smt, sum(valid_del)};
        result_row = result_row + 3;
    else
        fprintf('Insufficient data for Log_Mem_Del analysis\n');
    end
    
    % Long Memory Immediate correlations
    if sum(valid_imm) > 10  % Only analyze if enough subjects
        fprintf('\nLong Memory Immediate Correlations:\n');
        
        [r_imm_movie, p_imm_movie] = corr(group_long_mem(valid_imm), group_movie(valid_imm), 'Type', 'Pearson');
        [r_imm_rest, p_imm_rest] = corr(group_long_mem(valid_imm), group_rest(valid_imm), 'Type', 'Pearson');
        [r_imm_smt, p_imm_smt] = corr(group_long_mem(valid_imm), group_smt(valid_imm), 'Type', 'Pearson');
        
        fprintf('Movie: r=%.3f, p=%.3e\n', r_imm_movie, p_imm_movie);
        fprintf('Rest:  r=%.3f, p=%.3e\n', r_imm_rest, p_imm_rest);
        fprintf('SMT:   r=%.3f, p=%.3e\n', r_imm_smt, p_imm_smt);
        
        % Store results
        age_memory_results(result_row,:) = {group_name, 'Long_Mem_Imm', 'Movie', r_imm_movie, p_imm_movie, sum(valid_imm)};
        age_memory_results(result_row+1,:) = {group_name, 'Long_Mem_Imm', 'Rest', r_imm_rest, p_imm_rest, sum(valid_imm)};
        age_memory_results(result_row+2,:) = {group_name, 'Long_Mem_Imm', 'SMT', r_imm_smt, p_imm_smt, sum(valid_imm)};
        result_row = result_row + 3;
    else
        fprintf('Insufficient data for Long_Mem_Imm analysis\n');
    end
end

%% Create visualization for age group correlations
figure;

% Subplot counter
subplot_idx = 1;

for group_idx = 1:3
    group_mask = age_masks{group_idx};
    group_name = age_group_names{group_idx};
    
    % Get data for this age group
    group_log_mem = log_mem_del(group_mask);
    group_movie = matched_median_movie(group_mask);
    group_rest = matched_median_rest(group_mask);
    group_smt = matched_median_smt(group_mask);
    valid_del = ~isnan(group_log_mem);
    
    if sum(valid_del) > 10
        % Movie correlation for this age group
        subplot(3,3,subplot_idx);
        scatter(group_log_mem(valid_del), group_movie(valid_del), 'filled');
        hold on;
        mdl = fitlm(group_log_mem(valid_del), group_movie(valid_del));
        plot(group_log_mem(valid_del), predict(mdl), 'r-', 'LineWidth', 2);
        [r, p] = corr(group_log_mem(valid_del), group_movie(valid_del), 'Type', 'Pearson');
        xlabel('Log Mem Del Score'); ylabel('Median vdFC Speed');
        title(sprintf('%s: Movie\nr=%.3f, p=%.2e', group_name, r, p));
        
        % Rest correlation for this age group
        subplot(3,3,subplot_idx+1);
        scatter(group_log_mem(valid_del), group_rest(valid_del), 'filled');
        hold on;
        mdl = fitlm(group_log_mem(valid_del), group_rest(valid_del));
        plot(group_log_mem(valid_del), predict(mdl), 'r-', 'LineWidth', 2);
        [r, p] = corr(group_log_mem(valid_del), group_rest(valid_del), 'Type', 'Pearson');
        xlabel('Log Mem Del Score'); ylabel('Median vdFC Speed');
        title(sprintf('%s: Rest\nr=%.3f, p=%.2e', group_name, r, p));
        
        % SMT correlation for this age group
        subplot(3,3,subplot_idx+2);
        scatter(group_log_mem(valid_del), group_smt(valid_del), 'filled');
        hold on;
        mdl = fitlm(group_log_mem(valid_del), group_smt(valid_del));
        plot(group_log_mem(valid_del), predict(mdl), 'r-', 'LineWidth', 2);
        [r, p] = corr(group_log_mem(valid_del), group_smt(valid_del), 'Type', 'Pearson');
        xlabel('Log Mem Del Score'); ylabel('Median vdFC Speed');
        title(sprintf('%s: SMT\nr=%.3f, p=%.2e', group_name, r, p));
    end
    
    subplot_idx = subplot_idx + 3;
end

sgtitle('Log Memory Delayed vs Median vdFC Speed by Age Groups');

% Save plot
saveas(gcf, fullfile(output_dir, 'memory_vdfc_by_age_groups.png'));
saveas(gcf, fullfile(output_dir, 'memory_vdfc_by_age_groups.fig'));

%% Create summary heatmap of correlations by age group
% Extract correlation values for heatmap
tasks = {'Movie', 'Rest', 'SMT'};
corr_matrix = NaN(3, 3); % 3 age groups x 3 tasks

for group_idx = 1:3
    group_mask = age_masks{group_idx};
    group_log_mem = log_mem_del(group_mask);
    group_movie = matched_median_movie(group_mask);
    group_rest = matched_median_rest(group_mask);
    group_smt = matched_median_smt(group_mask);
    valid_del = ~isnan(group_log_mem);
    
    if sum(valid_del) > 10
        [r_movie, ~] = corr(group_log_mem(valid_del), group_movie(valid_del), 'Type', 'Pearson');
        [r_rest, ~] = corr(group_log_mem(valid_del), group_rest(valid_del), 'Type', 'Pearson');
        [r_smt, ~] = corr(group_log_mem(valid_del), group_smt(valid_del), 'Type', 'Pearson');
        
        corr_matrix(group_idx, 1) = r_movie;
        corr_matrix(group_idx, 2) = r_rest;
        corr_matrix(group_idx, 3) = r_smt;
    end
end

% Create heatmap
figure;
imagesc(corr_matrix);
colorbar;
caxis([-0.5, 0.5]);
set(gca, 'XTick', 1:3, 'XTickLabel', tasks);
set(gca, 'YTick', 1:3, 'YTickLabel', age_group_names);
title('Log Memory Delayed vs vdFC Correlations by Age Group');
xlabel('Tasks');
ylabel('Age Groups');

% Add correlation values as text
for i = 1:3
    for j = 1:3
        if ~isnan(corr_matrix(i,j))
            text(j, i, sprintf('%.3f', corr_matrix(i,j)), ...
                'HorizontalAlignment', 'center', 'Color', 'black', 'FontWeight', 'bold');
        else
            text(j, i, 'N/A', 'HorizontalAlignment', 'center', 'Color', 'gray');
        end
    end
end

% Save heatmap
saveas(gcf, fullfile(output_dir, 'memory_vdfc_correlation_heatmap_by_age.png'));
saveas(gcf, fullfile(output_dir, 'memory_vdfc_correlation_heatmap_by_age.fig'));

%% Save results to CSV
if ~isempty(age_memory_results)
    age_memory_table = cell2table(age_memory_results, 'VariableNames', ...
        {'Age_Group', 'Memory_Score', 'Task', 'Correlation_r', 'p_value', 'N_subjects'});
    writetable(age_memory_table, fullfile(output_dir, 'memory_vdfc_correlations_by_age.csv'));
    
    fprintf('\n=== Summary: Significant correlations by age group ===\n');
    sig_results = age_memory_table(age_memory_table.p_value < 0.05, :);
    if height(sig_results) > 0
        disp(sig_results);
    else
        fprintf('No significant correlations found.\n');
    end
else
    fprintf('No results to save.\n');
end

fprintf('\nAge group analysis completed! Results saved to: %s\n', output_dir);


%% do a simple long del memory and long imm memory vs age plot

% Get age for matched subjects
matched_age = age(idx_subject_ids);
% Extract memory scores from metadata for matched subjects
log_mem_del = metadata.Log_Mem_Del(idx_metadata);
long_mem_imm = metadata.Log_Mem_Imm(idx_metadata);
% Remove subjects with missing memory scores
valid_del = ~isnan(log_mem_del);
valid_imm = ~isnan(long_mem_imm);

figure;
% Log Memory Delayed plot
subplot(1,2,1);
scatter(matched_age(valid_del), log_mem_del(valid_del), 'filled', 'DisplayName', 'Log Mem Del');
hold on;
% Fit linear model
mdl_del = fitlm(matched_age(valid_del), log_mem_del(valid_del));
plot(matched_age(valid_del), predict(mdl_del), 'r-', 'LineWidth', 2, 'DisplayName', 'Linear Fit');
% Get statistics
[r_del, p_del] = corr(matched_age(valid_del), log_mem_del(valid_del), 'Type', 'Pearson');
r2_del = mdl_del.Rsquared.Ordinary;
xlabel('Age');
ylabel('Long Memory Delayed Score');
title(sprintf('Long Memory Delayed vs Age\nr=%.3f, p=%.2e, R²=%.3f', r_del, p_del, r2_del));
legend('show');
grid on;
% Long Memory Immediate plot
subplot(1,2,2);
scatter(matched_age(valid_imm), long_mem_imm(valid_imm), 'filled', 'DisplayName', 'Long Mem Imm');
hold on;
% Fit linear model
mdl_imm = fitlm(matched_age(valid_imm), long_mem_imm(valid_imm));
plot(matched_age(valid_imm), predict(mdl_imm), 'g-', 'LineWidth', 2, 'DisplayName', 'Linear Fit');
% Get statistics
[r_imm, p_imm] = corr(matched_age(valid_imm), long_mem_imm(valid_imm), 'Type', 'Pearson');
r2_imm = mdl_imm.Rsquared.Ordinary;
xlabel('Age');
ylabel('Long Memory Immediate Score');
title(sprintf('Long Memory Immediate vs Age\nr=%.3f, p=%.2e, R²=%.3f', r_imm, p_imm, r2_imm));
legend('show');
grid on;
sgtitle('Memory Scores vs Age');
% Save plot
saveas(gcf, fullfile(output_dir, 'memory_scores_vs_age.png'));
saveas(gcf, fullfile(output_dir, 'memory_scores_vs_age.fig'));
% Print summary
% fprintf('\n=== Memory Scores vs Age ===\n');
% fprintf('Long Memory Delayed: n=%d, r=%.3f, p=%.3e, R²=%.3f\n', sum(valid_del), r_del, p_del, r2_del);
% fprintf('Long Memory Immediate: n=%d, r=%.3f, p=%.3e, R²=%.3f\n', sum(valid_imm), r_imm, p_imm, r2_imm);