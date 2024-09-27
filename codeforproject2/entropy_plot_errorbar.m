
% This script is used to create an errorbar plot of averaged
% entropy and standard deviation of Mahalanobis or Angular
% Angular obtained from the 'calc_stochastic_charac.m' script
% Input - entropy averaged value, standard deviation of entropy
% Output - Errorbar plot
% Example - Angular Distance entropy plot
subplot(2,1,1)

x = [1 2 3 4 5 6]; % x contains a vector with the total number of conditions or groups of subjects
y1 = [TOM_3_ent_PA TOM_4_ent_PA TOM_5_ent_PA TOM_7_ent_PA TOM_8_ent_PA TOM_adult_ent_PA];
err1 = [TOM_3_sd_PA TOM_4_sd_PA TOM_5_sd_PA TOM_7_sd_PA TOM_8_sd_PA TOM_adult_sd_PA];
y2 = [Pain_3_ent_PA Pain_4_ent_PA Pain_5_ent_PA Pain_7_ent_PA Pain_8_ent_PA Pain_adult_ent_PA];
err2 = [Pain_3_sd_PA Pain_4_sd_PA Pain_5_sd_PA Pain_7_sd_PA Pain_8_sd_PA Pain_adult_sd_PA];
errorbar(x,y1,err1, '-s', 'MarkerSize', 10,...
    'MarkerEdgeColor','blue','MarkerFaceColor',[0.65 0.85 0.90],'DisplayName','ToM')

hold on;
errorbar(x,y2,err2,'-s', 'MarkerSize', 10,...
    'MarkerEdgeColor','blue','MarkerFaceColor',[0.65 0.85 0.90],'DisplayName','Pain')
xlim([0 7]);
title('Angular Distance Entropy');
grid on;

% Example - Mahalanobis Distance entropy plot

subplot(2,1,2)

x = [1 2 3 4 5 6]; % x contains a vector with the total number of conditions or groups of subjects
y1 = [TOM_3_ent_mahal TOM_4_ent_mahal TOM_5_ent_mahal TOM_7_ent_mahal TOM_8_ent_mahal TOM_adult_ent_mahal];
err1 = [TOM_3_sd_mahal TOM_4_sd_mahal TOM_5_sd_mahal TOM_7_sd_mahal TOM_8_sd_mahal TOM_adult_sd_mahal];
y2 = [Pain_3_ent_mahal Pain_4_ent_mahal Pain_5_ent_mahal Pain_7_ent_mahal Pain_8_ent_mahal Pain_adult_ent_mahal];
err2 = [Pain_3_sd_mahal Pain_4_sd_mahal Pain_5_sd_mahal Pain_7_sd_mahal Pain_8_sd_mahal Pain_adult_sd_mahal];
errorbar(x,y1,err1, '-s', 'MarkerSize', 10,...
    'MarkerEdgeColor','blue','MarkerFaceColor',[0.65 0.85 0.90],'DisplayName','ToM')

hold on;
errorbar(x,y2,err2,'-s', 'MarkerSize', 10,...
    'MarkerEdgeColor','blue','MarkerFaceColor',[0.65 0.85 0.90],'DisplayName','Pain')
xlim([0 7]);
title('Mahalanobis Distance Entropy');
grid on;