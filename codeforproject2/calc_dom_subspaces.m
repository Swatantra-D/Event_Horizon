function calc_dom_subspaces

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%
% LEADING EIGENVECTOR DYNAMICS ANALYSIS
%
% This function processes the data for LEiDA
%
% - Loads the BOLD data from all subjects in a matrix of Time x Brain areas
% - Computes the BOLD phases via Hilbert transform
% - Calculates the iFC (or instantaneous BOLD coherence matrix)
% - Calculates the instantaneous Leading Eigenvector
% - Calculates the dominant subspace required for calculation
%   of temporal stability measures - Mahalanobis and Principle
%   Angular Distances
%
%
% Based on the code written by 
% Joana Cabral joana.cabral@psych.ox.ac.uk
%
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

% Get the BOLD data Subjects names
load sample_data.mat Subjects
N_sub=length(Subjects);

% Set parameters and preallocate variables
N=12; % Number of AAL brain areas considered
Tmax=169; % TR=2s, so total time is 350s
Phases=zeros(N,Tmax);
Leading_Eig=zeros(N_sub,Tmax,N);
Var_Eig=zeros(N_sub,Tmax);
FCD_eig =zeros(N_sub,Tmax-2,Tmax-2);

for s=1:N_sub
    % Load BOLD data and save it as "signaldata'
    disp(['  Subject ' num2str(s) ' from ' num2str(N_sub)])
    Subject=char(Subjects(s));
    load('sample_data.mat',Subject)
    eval(['signaldata = ' Subject '(:,1:N);']);
    eval(['clear ' Subject ';']);
    
    % Get the Phase of BOLD data
    for seed=1:N
        timeseriedata=demean(detrend(signaldata(:,seed)));
        Phases(seed,:) = angle(hilbert(timeseriedata));
    end
    
    % Get the iFC leading eigenvector at each time point 
    iFC=zeros(N);
    
    for t=1:Tmax
        for n=1:N
            for p=1:N
                iFC(n,p)=cos(adif(Phases(n,t),Phases(p,t)));
            end
        end
        
        % remove all rows with all nans
        iFC( all( isnan( iFC ), 2 ), : ) = [];
        iFC( :, all( isnan( iFC ), 1 ) ) = [];
        
        
        [COEFF,SCORE,LATENT] = pca(iFC);
        
        a(s,t,:) = LATENT/sum(LATENT);
        
        
        %considering the first 2 leading eigenvectors
        redDim = COEFF(:,1:2);
        redVec = iFC*redDim;
        Leading_subspace(s,t,:,:) = redVec;
    end
end

dom_sub = Leading_subspace;
save('dom_sub');
end