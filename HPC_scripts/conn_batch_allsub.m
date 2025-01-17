%% This script is used to run preprocessing of all the subjects within the folder with conn toolbox

% Load CONN toolbox
conn_module('init');

% Define the folder containing the subjects
data_folder = '/path/to/data_folder';
output_folder = '/path/to/output_folder';

% Get list of subjects
subjects = dir(fullfile(data_folder, 'sub-*'));
num_subjects = length(subjects);
batch_size = 25;

for batch_start = 1:batch_size:num_subjects
    batch_end = min(batch_start + batch_size - 1, num_subjects);
    current_batch = subjects(batch_start:batch_end);
    
    % Create batch structure
    clear batch;
    batch.filename = fullfile(output_folder, ['conn_project_batch_', num2str(batch_start), '.mat']);
    batch.Setup.isnew = 1;
    batch.Setup.nsubjects = length(current_batch);
    batch.Setup.RT = 2.470; % Repetition time (TR), adjust as necessary

    for i = 1:length(current_batch)
        subject_folder = fullfile(data_folder, current_batch(i).name);
        output_subject_folder = fullfile(output_folder, current_batch(i).name);

        % Create output folder if it doesn't exist
        if ~exist(output_subject_folder, 'dir')
            mkdir(output_subject_folder);
        end

        % Create func and anat subfolders inside output_subject_folder
        mkdir(fullfile(output_subject_folder, 'func'));
        mkdir(fullfile(output_subject_folder, 'anat'));

        % Define functional and anatomical data
        func_files = dir(fullfile(subject_folder, 'func', '*.nii.gz'));
        anat_files = dir(fullfile(subject_folder, 'anat', '*.nii.gz'));

        % Functional data
        batch.Setup.functionals{i}{1} = fullfile(subject_folder, 'func', {func_files.name});

        % Anatomical data
        batch.Setup.structurals{i} = fullfile(subject_folder, 'anat', {anat_files.name});
    end

    % Run default preprocessing pipeline
    batch.Setup.preprocessing.steps = {'default_mni'};
    batch.Setup.preprocessing.sliceorder = 'descending';

    % Finalize the default pipelines
    batch.Setup.done = 1;
    batch.Preprocessing.done = 1;

    % Measure preprocessing time
    tic;
    conn_batch(batch);
    elapsed_time = toc;

    % Save and log results
    disp(['Preprocessing completed for subjects ', num2str(batch_start), ' to ', num2str(batch_end)]);
    disp(['Elapsed time: ', num2str(elapsed_time), ' seconds']);

    % Cleanup unzipped .nii files
    for i = 1:length(current_batch)
        subject_folder = fullfile(data_folder, current_batch(i).name);
        delete(fullfile(subject_folder, 'func', '*.nii'));
        delete(fullfile(subject_folder, 'anat', '*.nii'));
    end
end





