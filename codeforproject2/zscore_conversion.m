% This script is used to convert 3D temporal stability matrices
% obtained from the 'calc_temp_stability.m' script into a 2D
% z-scored matrix of size (N,T^2), where N = no. of subjects
% and T^2 = no. of timepoints squared.
% The z-scored matrices can be further used for statistical
% significance tests.

%zscore conversion of 3D temporal stability matrices
a = mahal_project2_all; %load the 3D matrix
N = 15; %no. of subjects
T = 169; %no. of timepoints
T_2 = T.^2;
z = zeros(N,T_2);
%b = zeros(T.^2,N);

%z-score analysis per subject
for n=1:N
    a_n = a(n,:,:);
    a_n = squeeze(a_n);
    z_n = zscore(a_n,0,'all');
    z_n_f = z_n(:);
    z(n,:) = z_n_f;
end

TOM_FB_fail_mahal_zscore = z;