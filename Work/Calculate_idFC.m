%%%%% calculate idfc %%%%% 
%   - Read the BOLD data from the folders and computes the BOLD phases
%   - Calculate the instantaneous BOLD synchronization matrix

% data = load("C:\Datasets\Main\sumans_data\timeseries_115_suman_movie_dtd.mat");
data = load("C:\Datasets\Main\sumans_data\timeseries_115_suman_rst_dtd_std.mat");
addpath('C:\Codes\Event_Horizon\Work');


TS =  data.time_series_data_rst_dtd; % TS is a cell array with the BOLD signals of each subject
%%%%%%%%%%%%% fix this before run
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
            signal_filt = signal_filt';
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
        end
        iFC_all{s} = iFC_subject;
        disp(['Subject ' num2str(s) ' processed.']);
    end
%% plot iFC for one subject and one timepoint with slider
% subject_to_plot = 5;
% iFC_subject = iFC_all{subject_to_plot};

% fig = figure('Name', 'iFC Viewer');
% ax = axes('Position', [0.1 0.2 0.8 0.7]);
% img = imagesc(iFC_subject(:,:,1), [-1 1]);
% colorbar; colormap jet; axis square;
% title(['Subject ' num2str(subject_to_plot) ' - Timepoint 1/' num2str(Tmax)]);
% xlabel('Brain Area'); ylabel('Brain Area');

% uicontrol('Style', 'slider', 'Min', 1, 'Max', Tmax, 'Value', 1, ...
%     'Position', [100 20 400 20], 'SliderStep', [1/(Tmax-1), 10/(Tmax-1)], ...
%     'Callback', @(src,~) updatePlot(src, iFC_subject, img, ax, subject_to_plot, Tmax));

% function updatePlot(slider, iFC_subject, img, ax, subj, Tmax)
%     t = round(slider.Value);
%     set(img, 'CData', iFC_subject(:,:,t));
%     title(ax, ['Subject ' num2str(subj) ' - Timepoint ' num2str(t) '/' num2str(Tmax)]);
% end

%% save iFC_all
% idFC_movie = iFC_all;
% clear idFC_all;
% save('C:\Datasets\Main\sumans_data\idFC_all_movie.mat', 'idFC_movie','-v7.3');

%% calculate vdFC values

addpath('C:\Codes\Event_Horizon\dFCwalk-main');

all_speeds = cell(n_Subjects, 1);
all_speed_series = cell(n_Subjects, 1);

for s = 1:n_Subjects

    iFC_sub = iFC_all{s}; % get the iFC for this subject
    [speeds, speed_series] =  dFC_Speeds(iFC_sub,1); % calculate the vdFC speeds
    all_speed_series{s} = speed_series; % store the speed series
    all_speeds{s} = speeds; % store the median speed
    disp(['Subject ' num2str(s) ' vdFC speed calculated.']); % display progress
end

vidFC_speeds{1} = all_speeds;
vidFC_speeds{2} = all_speed_series;

%% save vdFC speeds
vidFC_speeds_rst = vidFC_speeds;
save('C:\Datasets\Main\vdfc_variables\vdfc_results\vidFC_rst_suman_nisha_nanremoved.mat', 'vidFC_speeds_rst');
%%
