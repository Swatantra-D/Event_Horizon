%% plot age vs median speed with fitted correlation line

older_mask = old_mask;
elderly_mask = very_old_mask;

% Function to calculate stats for each group
function stats = calculate_group_stats(ages, speeds, group_mask)
    group_ages = ages(group_mask);
    group_speeds = speeds(group_mask);
    unique_ages = unique(group_ages);
    stats = [];
    
    for i = 1:length(unique_ages)
        current_age = unique_ages(i);
        age_mask = group_ages == current_age;
        
        speeds_at_age = group_speeds(age_mask);
        stats(i, 1) = current_age;
        stats(i, 2) = mean(speeds_at_age);
        stats(i, 3) = std(speeds_at_age);
        stats(i, 4) = length(speeds_at_age); % count
        stats(i, 5) = median(speeds_at_age);
        stats(i, 6) = prctile(speeds_at_age, 25);
        stats(i, 7) = prctile(speeds_at_age, 75);
        % calculate upper and lower bounds as mean + sd and mean - sd
        stats(i, 8) = stats(i, 2) + stats(i, 3); % upper bound
        stats(i, 9) = stats(i, 2) - stats(i, 3); % lower bound
    end
end

% Calculate stats for each age group and task
% Young group
age_stats_rest_young = calculate_group_stats(age, median_speed_rest, young_mask);
age_stats_movie_young = calculate_group_stats(age, median_speed_movie, young_mask);
age_stats_smt_young = calculate_group_stats(age, median_speed_smt, young_mask);

% Middle group
age_stats_rest_middle = calculate_group_stats(age, median_speed_rest, middle_mask);
age_stats_movie_middle = calculate_group_stats(age, median_speed_movie, middle_mask);
age_stats_smt_middle = calculate_group_stats(age, median_speed_smt, middle_mask);

% Older group
age_stats_rest_older = calculate_group_stats(age, median_speed_rest, older_mask);
age_stats_movie_older = calculate_group_stats(age, median_speed_movie, older_mask);
age_stats_smt_older = calculate_group_stats(age, median_speed_smt, older_mask);

% Elderly group
age_stats_rest_elderly = calculate_group_stats(age, median_speed_rest, elderly_mask);
age_stats_movie_elderly = calculate_group_stats(age, median_speed_movie, elderly_mask);
age_stats_smt_elderly = calculate_group_stats(age, median_speed_smt, elderly_mask);


%% Plot vdfc speeds vs age for each group with fitted lines

figure;

for i=1:12
    subplot(3,4,i);

    % 
    subplot(3,4,i);
    scatter(age(gr), median_speed_movie(young_mask), 'filled');
    hold on;
    % Add fit line
    mdl = fitlm(age(young_mask), median_speed_movie(young_mask));

    plot(age(young_mask), predict(mdl), 'r-', 'LineWidth', 2);
    fill([age_stats_rest_young(:,1); flipud(age_stats_rest(:,1))],[upper_bound_rest; flipud(lower_bound_rest)], ...
     [0.2 0.5 0.4], 'FaceAlpha', 0.3, 'EdgeColor', 'none','DisplayName', 'Mean ± SD');
    [rho_rest, p_spear_rest] = corr(age(:), median_speed_rest(:), 'Type', 'Spearman');
    xlabel('Age'); ylabel('Mean vdFC Speed');
    title(sprintf('Movie\nr=%.3f, p=%.2e', ));

end


%%%%%%%%%%

%%

%% Plot vdFC speeds vs age for each group with fitted lines
figure;

% Define group names and masksś
group_names = {'Young (18-35)', 'Middle (36-55)', 'Old (56-65)', 'Elderly (66-88)'};
group_masks = {young_mask, middle_mask, older_mask, elderly_mask};

% Define task names and data
task_names = {'Rest', 'Movie', 'SMT'};
task_data = {median_speed_rest, median_speed_movie, median_speed_smt};
task_stats = {
    {age_stats_rest_young, age_stats_rest_middle, age_stats_rest_older, age_stats_rest_elderly},
    {age_stats_movie_young, age_stats_movie_middle, age_stats_movie_older, age_stats_movie_elderly},
    {age_stats_smt_young, age_stats_smt_middle, age_stats_smt_older, age_stats_smt_elderly}
};

% Colors for each age group
colors = [0 0.4470 0.7410; 0.8500 0.3250 0.0980; 0.9290 0.6940 0.1250; 0.4940 0.1840 0.5560];

% Loop through 12 subplots (3 tasks × 4 age groups)
for task_idx = 1:3
    for group_idx = 1:4
        
        subplot_num = (task_idx-1)*4 + group_idx;
        subplot(3, 4, subplot_num);
        
        % Get current data
        current_mask = group_masks{group_idx};
        current_speeds = task_data{task_idx};
        current_speeds = current_speeds(current_mask);
        current_stats = task_stats{task_idx}{group_idx};
        
        group_ages = age(current_mask);
        group_speeds = current_speeds(current_mask);
        
        % Scatter plot
        scatter(group_ages, group_speeds, 30, colors(group_idx,:), 'filled');
        hold on;
        
        % Fit line
        mdl = fitlm(group_ages, group_speeds);
        age_range = linspace(min(group_ages), max(group_ages), 100)';
        plot(age_range, predict(mdl, age_range), 'k-', 'LineWidth', 2);
        
        % Shaded area (mean ± SD)
        upper_bound = current_stats(:,8);
        lower_bound = current_stats(:,9);
        fill([current_stats(:,1); flipud(current_stats(:,1))], ...
             [upper_bound; flipud(lower_bound)], ...
             colors(group_idx,:), 'FaceAlpha', 0.3, 'EdgeColor', 'none');
        
        % Calculate correlation
        [rho, p_val] = corr(group_ages, group_speeds, 'Type', 'Spearman');
        r2 = mdl.Rsquared.Ordinary;
        
        % Title
        title(sprintf('%s: %s\nρ=%.3f, p=%.2e, R²=%.3f', ...
            group_names{group_idx}, task_names{task_idx}, rho, p_val, r2), 'FontSize', 9);
        
        % Labels
        if group_idx == 1
            ylabel('Mean vdFC Speed');
        end
        if task_idx == 3
            xlabel('Age');
        end
        
        grid on;
        hold off;
    end
end

% Overall title
sgtitle('Age vs Mean vdFC Speed by Task and Age Group (Mean ± SD)', 'FontSize', 14);

% Save
saveas(gcf, fullfile(output_dir, 'age_vs_vdfc_by_task_and_group.png'));
saveas(gcf, fullfile(output_dir, 'age_vs_vdfc_by_task_and_group.fig'));

fprintf('Plot saved to: %s\n', output_dir);
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%% plot with fitted lines and shaded sd area
figure;

scatter(age, median_speed_rest, 'DisplayName', 'Rest');
hold on;
% scatter(age, median_speed_movie, 'DisplayName', 'Movie');
% scatter(age, median_speed_smt, 'DisplayName', 'SMT');

% plot sd
upper_bound_smt = age_stats_smt(:,2) + age_stats_smt(:,3);  % mean + std
lower_bound_smt = age_stats_smt(:,2) - age_stats_smt(:,3);  % mean - std
upper_bound_movie = age_stats_movie(:,2) + age_stats_movie(:,3);  % mean + std
lower_bound_movie = age_stats_movie(:,2) - age_stats_movie(:,3);  % mean - std
upper_bound_rest = age_stats_rest(:,2) + age_stats_rest(:,3);  % mean + std
lower_bound_rest = age_stats_rest(:,2) - age_stats_rest(:,3);  % mean - std

% get iqr upper and lower bounds
% upper_bound_rest = age_stats_rest(:,6);  % Q1
% lower_bound_rest = age_stats_rest(:,7);  % Q3
% upper_bound_movie = age_stats_movie(:,6);  % Q1
% lower_bound_movie = age_stats_movie(:,7);  % Q3
% upper_bound_smt = age_stats_smt(:,6);  % Q1
% lower_bound_smt = age_stats_smt(:,7);  % Q3

% Create filled area

fill([age_stats_rest(:,1); flipud(age_stats_rest(:,1))],[upper_bound_rest; flipud(lower_bound_rest)], ...
     [0.2 0.5 0.4], 'FaceAlpha', 0.3, 'EdgeColor', 'none','DisplayName', 'Mean ± SD');
% fill([age_stats_movie(:,1); flipud(age_stats_movie(:,1))],[upper_bound_movie; flipud(lower_bound_movie)],...
%    [0.8 0.8 0.8], 'FaceAlpha', 0.3, 'EdgeColor', 'none','DisplayName', 'Mean ± SD');
% fill([age_stats_smt(:,1); flipud(age_stats_smt(:,1))],[upper_bound_smt; flipud(lower_bound_smt)], ...
%      [0.8 0.8 0.8], 'FaceAlpha', 0.3, 'EdgeColor', 'none','DisplayName', 'Mean ± SD');

% fill([age_stats_rest(:,1); flipud(age_stats_rest(:,1))],[upper_bound_rest; flipud(lower_bound_rest)],[0.8 0.8 0.8], 'FaceAlpha', 0.3, 'EdgeColor', 'none', 'DisplayName', 'IQR');
% fill([age_stats_movie(:,1); flipud(age_stats_movie(:,1))],[upper_bound_movie; flipud(lower_bound_movie)],[0.8 0.8 0.8], 'FaceAlpha', 0.3, 'EdgeColor', 'none','DisplayName', 'IQR');
% fill([age_stats_smt(:,1); flipud(age_stats_smt(:,1))],[upper_bound_smt; flipud(lower_bound_smt)],[0.8 0.8 0.8], 'FaceAlpha', 0.3, 'EdgeColor', 'none','DisplayName', 'IQR');

% Fit a linear regression model
mdl = fitlm(age, median_speed_rest);
% Fit a linear regression model
mdl2 = fitlm(age, median_speed_movie);
mdl3 = fitlm(age, median_speed_smt);

% Plot the fitted line without confidence intervals
plot(age, predict(mdl), 'DisplayName', 'Rest fit');
plot(age, predict(mdl2), 'DisplayName', 'Movie fit');
plot(age, predict(mdl3), 'DisplayName', 'SMT fit');

% Get p-values and R-squared values
p_rest = mdl.Coefficients.pValue(2); % p-value for slope
p_movie = mdl2.Coefficients.pValue(2);
p_smt = mdl3.Coefficients.pValue(2);
r2_rest = mdl.Rsquared.Ordinary;
r2_movie = mdl2.Rsquared.Ordinary;
r2_smt = mdl3.Rsquared.Ordinary;

% Spearman's correlation tests (ensure column vectors)
[rho_rest, p_spear_rest] = corr(age(:), median_speed_rest(:), 'Type', 'Spearman');
[rho_movie, p_spear_movie] = corr(age(:), median_speed_movie(:), 'Type', 'Spearman');
[rho_smt, p_spear_smt] = corr(age(:), median_speed_smt(:), 'Type', 'Spearman');

% Display results
fprintf('Spearman Correlation Results:\n');
fprintf('Rest: rho = %.3f, p = %.3e\n', rho_rest, p_spear_rest);
% fprintf('Movie: rho = %.3f, p = %.3e\n', rho_movie, p_spear_movie);
% fprintf('SMT: rho = %.3f, p = %.3e\n', rho_smt, p_spear_smt);

% Add Spearman results to the plot text box
text_str_updated = sprintf('Linear fit:\nRest: R² = %.3f, p = %.2e\nMovie: R² = %.3f, p = %.2e\nSMT: R² = %.3f, p = %.2e\n\nSpearman correlation:\nRest: ρ = %.3f, p = %.2e\nMovie: ρ = %.3f, p = %.2e\nSMT: ρ = %.3f, p = %.2e', ...
    r2_rest, p_rest, r2_movie, p_movie, r2_smt, p_smt, ...
    rho_rest, p_spear_rest, rho_movie, p_spear_movie, rho_smt, p_spear_smt);
% TextBox
text(0.02, 0.3, text_str_updated, 'Units', 'normalized', 'VerticalAlignment', 'top', ...
    'BackgroundColor', 'white','color','black', 'EdgeColor', 'black', 'FontSize', 10);
xlabel('Age');
ylabel('mean vdFC Speeds');
xlim([16 90]);
% title('Age vs Median vdFC Speed');
% title('Age vs vdFC Speeds');
legend('show');
hold off;