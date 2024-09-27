function ts=calc_temp_stability

% The following function computes angular distance/
% mahalanobis distance between dominant dFC subspaces 
%
% Input: 
% Data-variable (data_var) format: A cell array of dimension no_of_subjects X 2.
% Each cell contains {(subject_ID,time series)}. 
% timeseries matrix is of the dimension (timepoints X ROIs)
%
% T: timepoints
%
% leading_subspace: 4D matrix containing dominant dFC subspaces estimated per subject
% at every timepoint
% 
% Output:
% 2D Temporal dynamics matrix, where each entry is the angular 
%             distance/mahalanobis distance between dominant dFC subspaces,
%             averaged across all subejcts of dimension timepoint X timepoint
%
% 3D temporal dynamics matrices of every 
%     subject of the dimension no_of_subjects X timepoints X timepoints
%
% Temporal stability is deduced from the the temporal dynamics matrix that
% can be constructed using two alternative measures - Principal angle / 
% Mahalanobis distance b/w dominant dFC subspaces

T = 169;

load dom_sub.mat dom_sub
load sample_data.mat Subjects 

prompt='Input "1" - angular distance "2" - mahalanobis distance\n';
option=input(prompt);

% initialise the variables 
N_sub=length(Subjects);
Tmax=T;

% angular distance
if option==1
  for s=1:N_sub
     %Compute the principle angle between dominant dFC subspaces for each subject 
      %temporal dynamics matrix (TDM)
       disp('computing principle angle between dominant dFC subspace');
       for t=1:Tmax
          %dominant dFC at tx
           Mat1=squeeze(dom_sub(s,t,:,:));
            for t2=1:Tmax
              %dominant dFC at ty
               Mat2=squeeze(dom_sub(s,t2,:,:));
               TDM_eig(s,t,t2)=subspace(Mat1,Mat2);    
            end
       end
  end
  
  pa_project2_all=TDM_eig;
  save('pa_project2_all.mat','pa_project2_all');
 
  % TDM averaged across all subjects
  TDM=squeeze(mode(TDM_eig,1));
  pa_project2=TDM;
  save('pa_project2.mat','pa_project2');

  ts=TDM;
end


%mahalanobis distance

if option==2
   for s=1:N_sub
      %Compute the mahal distance between dominant dFC subspaces for each subject 
      %temporal dynamics matrix
      disp('computing mahal distance between dominant dFC subspace');
      for t1=1:Tmax
        %dominant dFC at tx
        Mat1=squeeze(dom_sub(s,t1,:,:));
          for t2=1:Tmax
            %dominant dFC at ty
            Mat2=squeeze(dom_sub(s,t2,:,:));
            TDM_eig(s,t1,t2,:)=mahal1(Mat2,Mat1);
          end
      end
   end


   % temporal dynamics matrix averaged across all subjects
   TDM=squeeze(mean(TDM_eig,4));
   mahal_project2_all=TDM;
   save('mahal_project2_all.mat','mahal_project2_all');
   TDM_mean=squeeze(mean(TDM,1)); % used to find entropy 
   mahal_project2=TDM_mean;
   save('mahal_project2.mat','mahal_project2');
   TDM_mode=squeeze(mode(TDM,1));

   ts = TDM_mode;
end
