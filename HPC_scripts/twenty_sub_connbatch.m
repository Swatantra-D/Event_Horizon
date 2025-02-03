%% This script is used to run preprocessing of 20 subjects in batches of 4 subjects at a time with conn toolbox

% add spm and conn to path
addpath('/iitjhome/r23ab0003/softwares/spm12');
addpath('/iitjhome/r23ab0003/softwares/conn');

% Define the folder containing the subjects
data_folder = '/scratch/data/r23ab0003/dataset/camcan/raw_data/conn_test4';

% Get list of subjects (assuming there are at least 20 subjects)
subjects = dir(fullfile(data_folder, 'sub-*'));
num_subjects = length(subjects);
batch_size = 3;

for batch_start = 1:batch_size:num_subjects
    batch_end = min(batch_start + batch_size - 1, num_subjects);
    current_batch = subjects(batch_start:batch_end);
    
    % Create batch structure
    clear batch;
    batch.filename = fullfile(data_folder, ['conn_project_batch_', num2str(batch_start), '.mat']);
    batch.Setup.isnew = 1;
    batch.Setup.nsubjects = length(current_batch);
    batch.Setup.RT = 2.470; % Repetition time (TR), adjust as necessary

    for i = 1:length(current_batch)
        subject_folder = fullfile(data_folder, current_batch(i).name);

        % Define functional and anatomical data
        func_files = dir(fullfile(subject_folder, 'func', '*.nii.gz'));
        anat_files = dir(fullfile(subject_folder, 'anat', '*T1w.nii.gz'));

        % Functional data
        batch.Setup.functionals{i}{1} = fullfile(subject_folder, 'func', {func_files.name});

        % Anatomical data
        batch.Setup.structurals{i} = fullfile(subject_folder, 'anat', {anat_files.name});

    end

    % Add Movie condition
    batch.Setup.conditions.names{1} = 'Movie';
    batch.Setup.conditions.onsets{1}{1} = 0;
    batch.Setup.conditions.durations{1}{1} = Inf;

    % Run default preprocessing pipeline
    batch.Setup.preprocessing.steps = {'default_mni','functional_coregister_affine'};
    batch.Setup.preprocessing.sliceorder = 'descending';

    % Finalize the default pipelines
    batch.Setup.done = 1;
    batch.Preprocessing.done = 1;

    % Add default denoising parameters
    batch.Denoising.filter = [0.008, 0.1];
    batch.Denoising.override = 1;  % Ensure the specified denoising settings override any existing settings
    batch.Denoising.despiking = 1;
    batch.Denoising.detrending = 1;
    batch.Denoising.confounds.names = {'White Matter','CSF','Motion','Scrubbing'};
    batch.Denoising.done = 1;

    % Measure preprocessing time
    tic;
    conn_batch(batch);
    elapsed_time = toc;

    % Save and log results
    disp(['Preprocessing completed for subjects ', num2str(batch_start), ' to ', num2str(batch_end)]);
    disp(['Elapsed time: ', num2str(elapsed_time), ' seconds']);

end
