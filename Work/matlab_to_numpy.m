clear all; close all; clc;

% Load the MAT file
mat_file = load("C:\Users\Swata\Downloads\Normalized_SC_with_subIDs.mat");

% Display available variables
disp('Available variables in MAT file:');
all_vars = fieldnames(mat_file);
for i = 1:length(all_vars)
    var = mat_file.(all_vars{i});
    fprintf('  %s: ', all_vars{i});
    if istable(var)
        fprintf('Table - %d rows, %d cols\n', height(var), width(var));
    elseif iscell(var)
        fprintf('Cell array - size: %s\n', mat2str(size(var)));
    else
        fprintf('Double/Numeric - size: %s\n', mat2str(size(var)));
    end
end

% Since Norm_SC is a double array (not a table), the metadata is likely separate
% Look for metadata variables
subject_ids = [];
subject_ids_with_age = [];
ages = [];
connectivity_array = [];

% Check if Norm_SC exists (the connectivity matrices)
if isfield(mat_file, 'Norm_SC')
    connectivity_data = mat_file.Norm_SC;
    fprintf('\nNorm_SC shape: %s\n', mat2str(size(connectivity_data)));
    
    % If it's already a 3D array, use it directly
    if ndims(connectivity_data) == 3
        connectivity_array = connectivity_data;
        n_subjects = size(connectivity_array, 3);
        fprintf('✓ Found 3D connectivity array with %d subjects\n', n_subjects);
    else
        % If it's 2D or other format, we need to reshape/interpret it
        fprintf('Warning: Norm_SC is not 3D. Shape: %s\n', mat2str(size(connectivity_data)));
    end
end

% Look for subject ID variables
if isfield(mat_file, 'Subject_IDs')
    subject_ids = mat_file.Subject_IDs;
    fprintf('Found Subject_IDs\n');
end

if isfield(mat_file, 'Subject_IDs_with_Age')
    subject_ids_with_age = mat_file.Subject_IDs_with_Age;
    fprintf('Found Subject_IDs_with_Age\n');
end

if isfield(mat_file, 'Age')
    ages = mat_file.Age;
    fprintf('Found Age\n');
end

% If metadata is still empty, check for alternative names
if isempty(subject_ids)
    for i = 1:length(all_vars)
        var_name = all_vars{i};
        if contains(lower(var_name), 'subject') || contains(lower(var_name), 'id')
            fprintf('Possible subject ID variable: %s\n', var_name);
        end
    end
end

% Debug: Show what we have
fprintf('\n%s\n', repmat('=', 1, 60));
fprintf('DEBUG - Current state:\n');
fprintf('  connectivity_array empty? %d\n', isempty(connectivity_array));
if ~isempty(connectivity_array)
    fprintf('  connectivity_array size: %s\n', mat2str(size(connectivity_array)));
end
fprintf('  subject_ids empty? %d\n', isempty(subject_ids));
if ~isempty(subject_ids)
    fprintf('  subject_ids size: %s\n', mat2str(size(subject_ids)));
end
fprintf('  ages empty? %d\n', isempty(ages));
if ~isempty(ages)
    fprintf('  ages size: %s\n', mat2str(size(ages)));
end
fprintf('%s\n', repmat('=', 1, 60));

% Create output directory
output_dir = 'C:\Users\Swata\Downloads\data';
if ~exist(output_dir, 'dir')
    mkdir(output_dir);
end

% ============ EXPORT 1: Metadata as CSV ============
fprintf('\n%s\n', repmat('=', 1, 60));
fprintf('Exporting metadata...\n');

if ~isempty(subject_ids) && ~isempty(ages)
    % Convert to cell strings if needed
    if iscell(subject_ids)
        sid_cell = subject_ids;
    else
        sid_cell = cellfun(@num2str, num2cell(subject_ids), 'UniformOutput', false);
    end
    
    if iscell(subject_ids_with_age)
        sia_cell = subject_ids_with_age;
    else
        sia_cell = cellfun(@num2str, num2cell(subject_ids_with_age), 'UniformOutput', false);
    end
    
    if isvector(ages)
        ages_vec = ages(:);
    else
        ages_vec = ages;
    end
    
    metadata_table = table(sid_cell, sia_cell, ages_vec, ...
        'VariableNames', {'Subject_ID', 'Subject_ID_with_Age', 'Age'});
    
    csv_path = fullfile(output_dir, 'metadata.csv');
    fprintf('Saving metadata to CSV: %s\n', csv_path);
    writetable(metadata_table, csv_path);
    fprintf('✓ Metadata CSV exported\n');
else
    fprintf('Warning: Metadata not found. Skipping metadata CSV.\n');
end

% ============ EXPORT 2: Connectivity matrices ============
fprintf('\n%s\n', repmat('=', 1, 60));
fprintf('Exporting connectivity matrices...\n');

if ~isempty(connectivity_array)
    % Verify dimensions
    fprintf('Connectivity array size: %d x %d x %d\n', size(connectivity_array, 1), size(connectivity_array, 2), size(connectivity_array, 3));
    
    matrices_mat_path = fullfile(output_dir, 'connectivity_matrices.mat');
    fprintf('Saving to: %s\n', matrices_mat_path);
    
    if ~isempty(subject_ids)
        save(matrices_mat_path, 'connectivity_array', 'subject_ids', 'subject_ids_with_age', 'ages', '-v7.3');
    else
        save(matrices_mat_path, 'connectivity_array', '-v7.3');
    end
    fprintf('✓ Connectivity matrices MAT file exported\n');
else
    fprintf('Error: Could not find connectivity matrices!\n');
end

% ============ SUMMARY ============
fprintf('\n%s\n', repmat('=', 1, 60));
fprintf('EXPORT COMPLETE!\n');
fprintf('%s\n\n', repmat('=', 1, 60));
fprintf('Files created in: %s\n\n', fullfile(pwd, output_dir));
fprintf('  1. metadata.csv (if metadata found)\n');
fprintf('  2. connectivity_matrices.mat\n');

fprintf('\n%s\n', repmat('=', 1, 60));
fprintf('HOW TO USE IN PYTHON (with scipy.io):\n');
fprintf('%s\n\n', repmat('=', 1, 60));
fprintf('import scipy.io as sio\n');
fprintf('import pandas as pd\n\n');
fprintf('# Load metadata\n');
fprintf('metadata = pd.read_csv(''data_exported/metadata.csv'')\n\n');
fprintf('# Load matrices\n');
fprintf('data = sio.loadmat(''data_exported/connectivity_matrices.mat'')\n');
fprintf('connectivity_array = data[''connectivity_array'']\n');
fprintf('print(''Shape:'', connectivity_array.shape)  %% Should be (68, 68, 639)\n\n');
fprintf('# Access single matrix\n');
fprintf('matrix_1 = connectivity_array[:, :, 0]\n');

%% 
% Load the MAT file
% Load the MAT file
mat_file = load("C:\Users\Swata\Downloads\Normalized_SC_with_subIDs.mat");

sub_id = mat_file.Norm_SC{:, 1};
age = mat_file.Norm_SC{:, 3};
sc_matrix = mat_file.Norm_SC{:, 4};

%% export the data
output_dir = 'C:\Users\Swata\Downloads\data';
if ~exist(output_dir, 'dir')
    mkdir(output_dir);
end

% export age and subject id as csv
age_table = table(sub_id, age, 'VariableNames', {'Subject_ID', 'Age'});
csv_path = fullfile(output_dir, 'metadata.csv');
writetable(age_table, csv_path);
% export the connectivity matrices as .mat file
mat_path = fullfile(output_dir, 'connectivity_matrices.mat');
save(mat_path, 'sc_matrix');