% This script creates violin plots for a. Frobenius (Euclidean)
% distance between ToM and Pain Mahalanobis or Angular Distance
% and b. Entropy for all subjects (not averaged), taking as
% inputs the outputs generated using the 
% 'frobenous_entropy_calc.m' script.
% The Frobenius Distance is not calculated for ToM, Pain and 
% All ROI groups, it is strictly computed between ToM and Pain
% ROI groups. Entropy violin plots can be generated for all 
% these three ROI groups.

%Part 1 - Plotting pdist for frobenius norm TOM vs Pain

%Load and rename all variables, calculate Euclidean distance
T_3 = TOM_3_5yrs_mahal_norm;
P_3 = Pain_3_5yrs_mahal_norm;
pdist_3_PA = pdist2(T_3,P_3);

T_7 = TOM_7_12yrs_mahal_norm;
P_7 = Pain_7_12yrs_mahal_norm;
pdist_7_PA = pdist2(T_7,P_7);

T_A = TOM_adult_mahal_norm;
P_A = Pain_adult_mahal_norm;
pdist_adult_PA = pdist2(T_A,P_A);

%create cell array for violin plot
pdist = {pdist_3_PA,pdist_7_PA,pdist_adult_PA};

%create violin plot
violin(pdist);




%part 2 - plotting entropy for PA and Mahal 

%Load, rename variables, zeros matrices
T_3 = TOM_3_5yrs_mahal_entropy;
P_3 = Pain_3_5yrs_mahal_entropy;
A_3 = All_3_5yrs_mahal_entropy;

T_7 = TOM_7_12yrs_mahal_entropy;
P_7 = Pain_7_12yrs_mahal_entropy;
A_7 = All_7_12yrs_mahal_entropy;

T_A = TOM_adult_mahal_entropy;
P_A = Pain_adult_mahal_entropy;
A_A = All_adult_mahal_entropy;

%create a cell array, plot cell array
Arr1 = {T_3,P_3,A_3,T_7,P_7,A_7,T_A,P_A,A_A};
violin(Arr1);
