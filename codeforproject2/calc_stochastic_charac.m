function [ent,sd,e_mahal_project2] = calc_stochastic_charac(mahal_project2_all, mahal_project2)
% 
% Input: 
% 2D and 3D temporal dynamics matrices
%
% Output:
% Entropy averaged across all subjects 
% Standard deviation of entropy
% 1D vector (1 X no_subjects) containing entropy of each subject
%
% The entropy averaged and standard deviation can be used to
% plot an errorbar plot using the script 'entropy_plot_errorbar.m'


% computing entropy
a=zeros(1,1);
s=zeros(1,1);

x_normalized = mahal_project2/max(abs(mahal_project2));
a(1,1)=entropy(x_normalized);

for i=1:33 %number of subjects
  mahal_project2_all_1=squeeze(mahal_project2_all(i,:,:));
  mahal_project2_norm=mahal_project2_all_1/max(abs(mahal_project2_all_1));
  e_mahal_project2(i)=entropy(mahal_project2_norm);
end

s(1,1)=std(e_mahal_project2);


ent=a;
sd=s;

save('entropy_mahal.mat','a');
save('entropy_sd_mahal.mat','s');

