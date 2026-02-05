%%%%% calculate idfc %%%%% 
%   - Read the BOLD data from the folders and computes the BOLD phases
%   - Calculate the instantaneous BOLD synchronization matrix

% data = load("C:\Datasets\Main\sumans_data\timeseries_115_suman_movie_dtd.mat");
data = load("C:\Datasets\Main\sumans_data\timeseries_115_suman_rst_dtd_std.mat");
addpath('C:\Codes\Event_Horizon\Work');
timestamp = datestr(now, 'yyyymmdd_HHMMSS');
output_dir = fullfile('C:\Datasets\Main\results', [timestamp 'ivdfc_analysis_result']);
mkdir(output_dir);
cd(output_dir);

TS =  data.time_series_data_rst_dtd; % TS is a cell array with the BOLD signals of each subject
%%%%%%%%%%%% fix this before run
TR = 1.97; % repetition time of the fMRI acquisition
%%%%%%%%%%%%%
n_Subjects = length(TS); % number of subjects
[Tmax, N_areas] = size(squeeze(TS(1,:,:))); % get Tmax and N_areas from the first subject

% Bandpass filter settings
fnq=1/(2*TR);                 % Nyquist frequency
flp = .02;                    % lowpass frequency of filter (Hz)
fhi = 0.1;                    % highpass
Wn=[flp/fnq fhi/fnq];         % butterworth bandpass non-dimensional frequency
k=2;                          % 2nd order butterworth filter
[bfilt,afilt]=butter(k,Wn);   % construct the filter
clear fnq flp fhi Wn k

iFC_all = cell(n_Subjects, 1);
Leading_Eig=zeros(n_Subjects,Tmax,N_areas);
Var_Eig=zeros(n_Subjects,Tmax);
FCD_eig =zeros(n_Subjects,Tmax-2,Tmax-2);
Leading_subspace = zeros(n_Subjects,Tmax,N_areas,3);


for s=1:n_Subjects
        % Get the BOLD signals from this subject in this task
        BOLD = TS(s,:,:);
        BOLD = squeeze(BOLD);

        % [Tmax]=size(BOLD,2); Get Tmax here, if it changes between scans
        Phase_BOLD=zeros(N_areas,Tmax);
        
        % Preallocate iFC for this subject (3D matrix: N_areas x N_areas x Tmax)
        iFC_subject = zeros(N_areas, N_areas, Tmax);

        % Get the BOLD phase using the Hilbert transform
        for seed=1:N_areas
            BOLD(:,seed)=BOLD(:,seed)-mean(BOLD(:,seed));
            signal_filt =filtfilt(bfilt,afilt,BOLD(:,seed));
            Phase_BOLD(seed,:) = angle(hilbert(signal_filt));
        end
        
        for t=1:Tmax
            
            %Calculate the Instantaneous FC (BOLD Phase Synchrony)
            iFC=zeros(N_areas);
            for n=1:N_areas
                for p=1:N_areas
                    % iFC(n,p)=cos(Phase_BOLD(n,t)-Phase_BOLD(p,t));
                    if abs(Phase_BOLD(n,t)-Phase_BOLD(p,t))>pi
                        c=2*pi-abs(Phase_BOLD(n,t)-Phase_BOLD(p,t));
                    else
                        c=abs(Phase_BOLD(n,t)-Phase_BOLD(p,t));
                    end
                    iFC(n,p)=cos(c);
                end
            end
            
            % Save iFC matrix for this timepoint
            % remove all nans from iFC
            iFC(isnan(iFC)) = 0;
            iFC_subject(:,:,t) = iFC;
            
            % Extract Dominant dFCs using PCA
            [COEFF, SCORE, LATENT] = pca(iFC);
            
            % Percentage of variance explained by principle components
            Var_Eig(s,t) = LATENT(1)/sum(LATENT);
            
            % Consider first three leading eigen vectors
            redDim = COEFF(:,1:3);
            redVec = iFC*redDim;
            Leading_subspace(s,t,:,:) = redVec;
        end
        % iFC_all{s} = iFC_subject;
        Leading_Eig(s,:,:) = squeeze(Leading_subspace(s,:,:,1));
        disp(['Subject ' num2str(s) ' processed.']);
    end

%% Save dominant subspaces at the created output directory
dom_sub = Leading_subspace;
save(fullfile(output_dir, 'dominant_subspaces_rest.mat'), 'dom_sub', 'Leading_Eig', 'Var_Eig', '-v7.3');
% save(fullfile(output_dir, 'idFC_all_rest.mat'), 'iFC_all','-v7.3');
% clear all the large variables
clear iFC_subject iFC_all Leading_subspace Leading_Eig Var_Eig;
%% load dominant subspaces
load(fullfile(output_dir, 'dominant_subspaces_rest.mat'));
%% Prepare data in toolbox format for temporal stability analysis
addpath('C:\Codes\dfcstability_toolbox');
disp('Preparing data for dFC stability toolbox...');

% Create data_var in the format expected by toolbox: {subject_ID, timeseries}
data_var = cell(n_Subjects, 2);
for s = 1:n_Subjects
    data_var{s, 1} = s; % subject ID
    data_var{s, 2} = squeeze(TS(s,:,:)); % timeseries (timepoints x regions)
end
%% Compute temporal stability using toolbox function
disp('Computing temporal stability (TDM) using calc_temp_stability...');
% Option 1: angular distance (principal angles)
[TDM_rst_avg, TDM_rst_all_data] = calc_temp_stability(data_var, Tmax, dom_sub);

save(fullfile(output_dir, 'TDM_avg_rst.mat'), 'TDM_rst_avg', '-v7.3');
save(fullfile(output_dir, 'TDM_all_rst.mat'), 'TDM_rst_all_data', '-v7.3');
% The toolbox also saves TDM_eig (all subjects) with hardcoded name
% Load it to get individual subject TDMs (ignore the "young" in filename - it's just toolbox default)
% TDM_rst_all_data = load('pa_restyoung_all.mat');
% TDM_rst_all = TDM_rst_all_data.pa_restyoung_all; % n_Subjects x Tmax x Tmax

%% save TDMs
save(fullfile(output_dir, 'stability_analysis_movie.mat'), 'TDM_rst_avg', 'TDM_rst_all', '-v7.3');  
clear dom_sub data_var ;
%% split the TDM in age groups
% Load age group masks
movie_raw = load("C:\Datasets\Main\camcan_preproc_data_suman\movie_sorted.mat");
age = movie_raw.movie_sorted(:,3); % age column
% convert age to numeric
age = cell2mat(age);

% tdm upload
TDM_rst_all_data = load("C:\Datasets\Main\vdfc_variables\vdfc_results\vdFC_clear_run\TDM_results\TDM_all_movie_angular.mat");
TDM_rst_all_data = TDM_rst_all_data.TDM_mov_all_data; % n_Subjects x Tmax x Tmax

young_mask = age >= 18 & age <= 34;
middle_mask = age >= 35 & age <= 50;
old_mask = age >= 51 & age <= 65;
very_old_mask = age >= 66;
disp('masks created');

%% split TDMs
TDM_movie_young = TDM_rst_all_data(young_mask, :, :);
TDM_movie_middle = TDM_rst_all_data(middle_mask, :, :);
TDM_movie_old = TDM_rst_all_data(old_mask, :, :);
TDM_movie_very_old = TDM_rst_all_data(very_old_mask, :, :);

%% Compute per-subject entropy for each age group
disp('Computing per-subject entropy for each age group...');

% Young group
n_young = size(TDM_movie_young, 1);
e_young = zeros(n_young, 1);
for i = 1:n_young
    tdm_subj = squeeze(TDM_movie_young(i,:,:));
    tdm_norm = tdm_subj / max(abs(tdm_subj(:)));
    e_young(i) = entropy(tdm_norm);
end

% Middle group
n_middle = size(TDM_movie_middle, 1);
e_middle = zeros(n_middle, 1);
for i = 1:n_middle
    tdm_subj = squeeze(TDM_movie_middle(i,:,:));
    tdm_norm = tdm_subj / max(abs(tdm_subj(:)));
    e_middle(i) = entropy(tdm_norm);
end

% Old group
n_old = size(TDM_movie_old, 1);
e_old = zeros(n_old, 1);
for i = 1:n_old
    tdm_subj = squeeze(TDM_movie_old(i,:,:));
    tdm_norm = tdm_subj / max(abs(tdm_subj(:)));
    e_old(i) = entropy(tdm_norm);
end

% Very old group
n_very_old = size(TDM_movie_very_old, 1);
e_very_old = zeros(n_very_old, 1);
for i = 1:n_very_old
    tdm_subj = squeeze(TDM_movie_very_old(i,:,:));
    tdm_norm = tdm_subj / max(abs(tdm_subj(:)));
    e_very_old(i) = entropy(tdm_norm);
end

% Display summary statistics
disp(['Young (18-34): Mean = ' num2str(mean(e_young)) ', SD = ' num2str(std(e_young)) ', N = ' num2str(n_young)]);
disp(['Middle (35-50): Mean = ' num2str(mean(e_middle)) ', SD = ' num2str(std(e_middle)) ', N = ' num2str(n_middle)]);
disp(['Old (51-65): Mean = ' num2str(mean(e_old)) ', SD = ' num2str(std(e_old)) ', N = ' num2str(n_old)]);
disp(['Very Old (66+): Mean = ' num2str(mean(e_very_old)) ', SD = ' num2str(std(e_very_old)) ', N = ' num2str(n_very_old)]);


%% save iFC_all
% idFC_movie = iFC_all;
% clear idFC_all;
% save('C:\Datasets\Main\sumans_data\idFC_all_movie

%% Create violin plot for entropy distributions (alternative method)
figure('Name', 'Entropy Across Age Groups', 'Position', [100 100 1000 600]);

% Prepare data for plotting
group_names = {'Young (18-34)', 'Middle (35-50)', 'Old (51-65)', 'Very Old (66+)'};
entropy_data = {e_young, e_middle, e_old, e_very_old};
colors = [0.2 0.6 0.8; 0.4 0.8 0.4; 0.9 0.6 0.2; 0.8 0.3 0.3];

% Option 1: Use boxplot (simpler, always works)
all_entropy = [e_young; e_middle; e_old; e_very_old];
group_labels = [repmat({'Young (18-34)'}, n_young, 1); ...
                repmat({'Middle (35-50)'}, n_middle, 1); ...
                repmat({'Old (51-65)'}, n_old, 1); ...
                repmat({'Very Old (66+)'}, n_very_old, 1)];

boxplot(all_entropy, group_labels, 'Colors', colors, 'Widths', 0.5);
ylabel('Entropy', 'FontSize', 14, 'FontWeight', 'bold');
xlabel('Age Group', 'FontSize', 14, 'FontWeight', 'bold');
title('Temporal Dynamics Matrix Entropy Distribution by Age Group: Movie', 'FontSize', 12, 'FontWeight', 'bold');
grid on;
set(gca, 'FontSize', 12);

% Add mean markers
hold on;
% means = [mean(e_young), mean(e_middle), mean(e_old), mean(e_very_old)];
% x_pos = 1:4;
% plot(x_pos, means, 'rd', 'MarkerSize', 12, 'MarkerFaceColor', 'r', 'LineWidth', 2);
hold off;

%% plot all entropy as continuous scatter 
figure('Name', 'Entropy Scatter Plot Across Age Groups', 'Position', [150 150 1200 600]);
hold on;
entropy = vertcat(e_young, e_middle, e_old, e_very_old);

scatter(age,entropy)
mdl = fitlm(age, entropy);
xlabel('Age', 'FontSize', 14, 'FontWeight', 'bold');
ylabel('Entropy', 'FontSize', 14, 'FontWeight', 'bold');
plot(mdl);
title('Temporal Dynamics Matrix Entropy by Age: Movie', 'FontSize', 12, 'FontWeight', 'bold');
% hold off;
% plot p value

%% do a 5 years binning and plot
figure('Name', 'Entropy Binned Scatter Plot Across Age Groups', 'Position', [200 200 1200 600]);
hold on;
bin_edges = 15:5:80;
bin_centers = bin_edges(1:end-1) + diff(bin_edges)/2;

binned_entropy = zeros(length(bin_centers), 1);;
for i = 1:length(bin_centers)
    bin_mask = age >= bin_edges(i) & age < bin_edges(i+1);
    binned_entropy(i) = mean(entropy(bin_mask));
end
scatter(bin_centers, binned_entropy, 'filled', 'MarkerFaceColor', 'b');
xlabel('Age Bins (5 years)', 'FontSize', 14, 'FontWeight', 'bold');
ylabel('Mean Entropy', 'FontSize', 14, 'FontWeight', 'bold');
title('Binned Temporal Dynamics Matrix Entropy by Age: Movie', 'FontSize', 12, 'FontWeight', 'bold');


%% fit a polynomial curve to the scatter plot
p = polyfit(age, entropy, 2); % 2nd degree polynomial
x_fit = linspace(min(age), max(age), 100);
y_fit = polyval(p, x_fit);
plot(x_fit, y_fit, 'r-', 'LineWidth', 2);
legend('Entropy Data', 'Polynomial Fit (Degree 2)');