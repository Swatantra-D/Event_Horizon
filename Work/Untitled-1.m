%%
participant_data % this has participant age and gender in col 1 and 2, respectively

age = table2array(participant_data(:, 1)); % Extract age from the first column
sex = table2array(participant_data(:, 2)); % Extract sex
% Example: Define age groups if not already defined (3 groups)
young_mask = age >= 18 & age <= 44;
middle_mask = age >= 45 & age <= 65;
old_mask = age >= 66 & age <= 88;
disp('Data loaded and age groups defined.');

%% count the number of female in each group
num_female_young = sum(sex(young_mask) == "FEMALE"); % Assuming "Female" represents female
num_female_middle = sum(sex(middle_mask) == "FEMALE");
num_female_old = sum(sex(old_mask) == "FEMALE");
fprintf('Number of female participants in each age group:\n');
fprintf('Young: %d\n', num_female_young);
fprintf('Middle: %d\n', num_female_middle);
fprintf('Old: %d\n', num_female_old);

%% age mean and std per group
mean_age_young = mean(age(young_mask));
std_age_young = std(age(young_mask));
mean_age_middle = mean(age(middle_mask));
std_age_middle = std(age(middle_mask));
mean_age_old = mean(age(old_mask));
std_age_old = std(age(old_mask));
fprintf('Age statistics for each group:\n');
fprintf('Young: Mean = %.2f, Std = %.2f\n', mean_age_young, std_age_young);
fprintf('Middle: Mean = %.2f, Std = %.2f\n', mean_age_middle, std_age_middle);
fprintf('Old: Mean = %.2f, Std = %.2f\n', mean_age_old, std_age_old);