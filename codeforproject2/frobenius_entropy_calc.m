% This script is used to calculate Frobenius norm and Entropy
% from the 3D Mahalanobis or Angular Distance matrix computed
% from the 'calc_temp_stability.m' script. The output is 
% Frobenius norm and Entropy for all subjects in a group.
% This output can be further used to generate violin plots
% using the 'violin.m' function.

%Frobenius norm

a = mahal_project2_all;
S = 33; % no. of subjects in the group
b = zeros(1,S);

for i=1:S
    a_i = a(i,:,:);
    a_i = squeeze(a_i);
    fro_norm = norm(a_i,"fro");
    b(1,i) = fro_norm;
end

All_adult_mahal_norm = b;


%Entropy

c = n_mahal_project2_all_TOM_8_12yrs;
S = 34;
d = zeros(1,S);

for i=1:S
    c_i = c(i,:,:);
    c_i = squeeze(c_i);
    norm = c_i/max(abs(c_i));
    d_i = entropy(norm);
    d(1,i) = d_i;
end

n_TOM_8_12yrs_mahal_entropy_new = d;
