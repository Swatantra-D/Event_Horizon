%% This script is used to run preprocessing of subjects one at a time with conn toolbox

% add spm and conn to path
addpath('/iitjhome/r23ab0003/softwares/spm12');
addpath('/iitjhome/r23ab0003/softwares/conn');

% Define the folder containing the subjects
data_folder = '/scratch/data/r23ab0003/dataset/camcan/raw_data/conn_test3';

% Get list of subjects
subjects = dir(fullfile(data_folder, 'sub-*'));
num_subjects = length(subjects);

for i = 1:num_subjects
    subject_folder = fullfile(data_folder, subjects(i).name);
    
    % Define functional and anatomical data
    func_files = dir(fullfile(subject_folder, 'func', '*.nii.gz'));
    anat_files = dir(fullfile(subject_folder, 'anat', '*T1w.nii.gz'));
    
    % Create batch structure
    clear batch;
    batch.filename = fullfile(subject_folder, 'conn_project.mat');
    batch.Setup.isnew = 1;
    batch.Setup.nsubjects = 1;
    batch.Setup.RT = 2.470; % Repetition time (TR), adjust as necessary
    
    % Functional data
    batch.Setup.functionals{1}{1} = fullfile(subject_folder, 'func', {func_files.name});
    
    % Anatomical data
    batch.Setup.structurals{1} = fullfile(subject_folder, 'anat', {anat_files.name});
    
    % Define "Rest" condition
    batch.Setup.conditions.names{1} = 'Rest';
    batch.Setup.conditions.onsets{1}{1} = 0;
    batch.Setup.conditions.durations{1}{1} = Inf;
    
    % Run default preprocessing pipeline
    batch.Setup.preprocessing.steps = {'default_mni'};
    batch.Setup.preprocessing.sliceorder = 'descending';
    
    % Finalize the default pipelines
    batch.Setup.done = 1;
    batch.Preprocessing.done = 1;
    
    % Add default denoising settings
    batch.Denoising.filter = [0.008, 0.1];
    batch.Denoising.override = 1;  % Ensure the specified denoising settings override any existing settings
    batch.Denoising.despiking = 1;
    batch.Denoising.detrending = 1;
    batch.Denoising.confounds.names = {'White Matter','CSF','Motion','Scrubbing','conditions'};
    batch.Denoising.done = 1;
    
    % Measure preprocessing time
    tic;
    conn_batch(batch);
    elapsed_time = toc;
    
    % Save and log results
    disp(['Preprocessing completed for subject: ', subjects(i).name]);
    disp(['Elapsed time: ', num2str(elapsed_time), ' seconds']);
    
end