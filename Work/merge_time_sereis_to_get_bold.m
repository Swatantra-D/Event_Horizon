%% 
% This script is used to merge the time series of the functional images to get the BOLD signal
%%

%%
% add script to path
addpath('C:\Codes\Event_Horizon\Work')
% add spm path
% addpath('C:\MatlabToolboxes\spm12');
% filepath
path = 'C:\Datasets\CamCAN\Data_Old_movie';
outpath = 'C:\Datasets\output_4d';
% number of folders
all_files = dir(path);
all_dir = all_files([all_files(:).isdir]);
n = numel(all_dir);
% get names of all folders
folders = {all_dir.name};
% loop over the folders and merge the time series save the output in the same folder
for i = 3:5 % starts from 3 to not take . and .. folders
    % get the folder name
    folder_name = folders{i};
    % get the path
    folder_path = fullfile({path}, {folder_name});
    % go to the functional folder
    func_path = fullfile(folder_path, '\func');
    func_path = cell2mat(func_path);
    cd(func_path);
    % get the list of files starting with 'swarf'
    files = dir('swarf*.nii');
    % get the full paths of the files
    file_paths = fullfile({files.folder}, {files.name});
    % sort all file names
    file_paths = sort(file_paths);
    % let's check the folder name
    disp(folder_name);
    % save path and name the files as "swarf" + subject + "_task-Movie_bold.nii"
    save_path = fullfile(func_path, strcat('swarf', folder_name, '_task-Movie_bold.nii'));
    % save_path = cell2mat(save_path);
    % use spm_files_merg function for the files
    spm_file_merge(file_paths,save_path);
    % spm_files_merg(file_paths);
    
end
%%

% print the last three numbers of all files in file_paths
% for i = 1:length(file_paths)
%     % get the file name
%     file_name = file_paths{i};
%     % get the last three numbers
%     last_three = file_name(end-6:end-4);
%     % print the last three numbers
%     disp(last_three);
% end