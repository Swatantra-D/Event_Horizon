% Define group names and masks

% young_mask = age >= 18 & age <= 27;
% middle_mask = age >= 46 & age <= 55;
% old_mask = age >= 75 & age <= 84;
young_mask = age >= 18 & age <= 34;
middle_mask = age >= 35 & age <= 50;
old_mask = age >= 51 & age <= 65;
very_old_mask = age >= 66;
% age groups three groups
% young_mask = age >= 18 & age <= 44;
% middle_mask = age >= 45 & age <= 65;
% old_mask = age >= 66 & age <= 88;
group_names = {'Young (18-35)', 'Middle (35-50)', 'Old (51-65)', 'Elderly (66-88)'}; % names 
% group_names = {'Young (18-44)', 'Middle (45-65)', 'Old (65-88)'};
% group_names = {'Young (18-27)', 'Middle (46-55)', 'Old (75-84)'}; % names
group_masks = {young_mask, middle_mask, old_mask, very_old_mask}; % masks to itterate over

% Define task names and data
task_names = {'Rest', 'Movie', 'SMT'}; % tasks
task_data = {median_speed_rest, median_speed_movie, median_speed_smt}; % task data

% age variable is saved as age
age = movie_raw.movie_sorted(:,3); % age column
% convert age to numeric
age = cell2mat(age);

figure;

for task = 1:3
    for group = 1:4

        subplot_num = (task-1)*4 + group;
        subplot(3, 4, subplot_num);
        hold on;

        % vdfc speed data for current task
        mean_speed = task_data{task};
        mean_speed = mean_speed(group_masks{group});

        ages_group = age(group_masks{group});
        unique_ages = unique(ages_group);
        age_stats = [];

        for i = 1:length(unique_ages)
            current_age = unique_ages(i);
            age_mask = ages_group == current_age;
            speeds_at_age = mean_speed(age_mask);
            age_stats(i, 1) = current_age;
            age_stats(i, 2) = mean(speeds_at_age);
            age_stats(i, 3) = std(speeds_at_age);
        end

        % calculating the bounds for the filled area
        upper_bound = age_stats(:,2) + age_stats(:,3);
        lower_bound = age_stats(:,2) - age_stats(:,3);
        scatter(ages_group, mean_speed, 'filled'); % scatter plot of age vs mean speeds
        fill([age_stats(:,1); flipud(age_stats(:,1))],[upper_bound; flipud(lower_bound)],...
            [0.5 0.2 0.4], 'FaceAlpha', 0.3, 'EdgeColor','none');
        mdl = fitlm(ages_group, mean_speed);
        plot(ages_group, predict(mdl, ages_group), 'r-', 'LineWidth', 2);
        p_task = mdl.Coefficients.pValue(2);
        r2_task = mdl.Rsquared.Ordinary;
        % Spearman correlation śśśś
        [rho_task, p_spear_task] = corr(ages_group(:), mean_speed(:), 'Type', 'Spearman');

        % filepath: c:\Codes\Event_Horizon\Work\figure1.m
        text_str_updated = sprintf('%s - %s\nLinear fit: R² = %.3f, p = %.2e\nSpearman: ρ = %.3f, p = %.2e', ...
        group_names{group}, task_names{task}, r2_task, p_task, rho_task, p_spear_task);
        % TextBox
        text(0.02, 0.3, text_str_updated, 'Units', 'normalized', 'VerticalAlignment', 'top', ...
            'BackgroundColor', 'white','color','black', 'EdgeColor', 'black', 'FontSize', 10);

        % Labels
        if group == 1
            ylabel('Mean vdFC Speed');
        end
        if task == 3
            xlabel('Age');
        end
    end 
end