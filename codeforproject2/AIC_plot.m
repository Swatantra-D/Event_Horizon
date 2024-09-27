% This script is used to generate AIC plots for average
% Mahalanobis and Angular Distance matrices, obtained from
% 'calc_temp_stability.m' script. Takes for input a 2D
% temporal stability matrix generated using the 
% 'calc_temp_stability.m' script.

%AIC plots for mahalanobis distance matrices

mahal_project2_y=diag(n_mahal_project2,1);

figure;
for ii = 1:83
    sys_mod=ar(mahal_project2_y,ii);
    AIC(ii)=sys_mod.Report.Fit.AIC;
    clear sys_mod;
end
plot(AIC,'LineWidth',1.25)
xlim([0 83]);
title('AIC-derived Model Order - 8-12yrs TOM ROIs Mahal');
xlabel('model order');
ylabel('AIC');


%AIC plots for angular distance matrices

pa_project2_y=diag(pa_project2,1);

figure;
for ii = 1:83
    sys_mod=ar(pa_project2_y,ii);
    AIC(ii)=sys_mod.Report.Fit.AIC;
    clear sys_mod;
end
plot(AIC,'LineWidth',1.25)
xlim([0 83]);
title('AIC-derived Model Order - 8-12yrs TOM ROIs PA');
xlabel('model order');
ylabel('AIC');

