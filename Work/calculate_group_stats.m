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