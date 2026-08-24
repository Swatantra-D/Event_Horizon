%%%%% calculate idfc %%%%%
%   Extract vdFC values from precomputed iFC matrices
idFC_data{1} = "/iitjhome/r23ab0003/vdfc_results/idFC_all_movie.mat";
idFC_data{2} = "/iitjhome/r23ab0003/vdfc_results/idFC_all_smt.mat";
% data{3} = load("/iitjhome/r23ab0003/vdfc_results/idFC_all_rst.mat");
addpath("/iitjhome/r23ab0003/event_horizon/Event_Horizon/Work");
addpath("/iitjhome/r23ab0003/event_horizon/Event_Horizon/dFCwalk-main");

output_path = "/iitjhome/r23ab0003/vdfc_results";

for idx = 1:2 % for movie and smt
    data = load(idFC_data{idx});

    % initialize vdfc speeds storage
    n_Subjects = length(data.iFC_all);

    all_speeds = cell(n_Subjects, 1);
    all_speed_series = cell(n_Subjects, 1);
    all_MC = cell(n_Subjects, 1);

    % calculate vdFC speeds for each subject
    for s = 1:n_Subjects
        iFC_sub = data.iFC_all{s}; % get the iFC for this subject
        [speeds, speed_series] =  dFC_Speeds(iFC_sub,1); % calculate the vdFC speeds
        all_MC{s} = dFCstream2MC(iFC_sub,0); % calciulate the MCs for this subject and store
        all_speed_series{s} = speed_series; % store the speed series
        all_speeds{s} = speeds; % store the median speed
        disp(['Subject ' num2str(s) ' vdFC speed calculated.']); % display progress
    end
    vidFC_speeds{1} = all_speeds;
    vidFC_speeds{2} = all_speed_series;
    MCs = all_MC;

    clear all_speeds all_speed_series all_MC data; % clear large variables for memroy management

    if idx == 1
        save(fullfile(output_path, 'vidFC_movie_phase.mat'), 'vidFC_speeds');
        save(fullfile(output_path, 'MCs_movie_phase.mat'), 'MCs');
    elseif idx == 2
        save(fullfile(output_path, 'vidFC_smt_phase.mat'), 'vidFC_speeds');
        save(fullfile(output_path, 'MCs_smt_phase.mat'), 'MCs');
    elseif idx == 3
        save(fullfile(output_path, 'vidFC_rst_phase.mat'), 'vidFC_speeds');
        save(fullfile(output_path, 'MCs_rst_phase.mat'), 'MCs');
    end
    clear vidFC_speeds MCs; % clear large variables for memroy management
end