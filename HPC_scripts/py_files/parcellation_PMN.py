### Code for parcellation and time series extraction from the PMN atlas ###
import os
import re
import sys
import glob
import nilearn
import pandas as pd
import numpy as np
import matplotlib
import nilearn.connectome



from nilearn import masking
from nilearn.maskers import *



# get the paths of the files

data_dir = "/scratch/data/r23ab0003/dataset/camcan/raw_data/middle_mov_BIDS/middle_wau_and_rp_all"
confounds_dir = "/scratch/data/r23ab0003/dataset/camcan/raw_data/middle_mov_BIDS/middle_wau_and_rp_all"
roi_file = "/iitjhome/r23ab0003/roi_files/PM_voxel_clusters.nii"

rp_files = glob.glob(os.path.join(confounds_dir, '**', 'rp_sub*.txt'), recursive=True)
bold_files = glob.glob(os.path.join(data_dir, '**', 'wausub*.nii.gz'), recursive=True)

# sort the files
rp_files.sort()
bold_files.sort()
# get the number of files
num_files = len(rp_files)
print("Number of files: ", num_files)
print('this is working')

# # get the coordinates from Rose A Cooper's 2021 paper
# pmn_coords = [(-26.98,-26.46,-13.6),
#             (-5.48,-65.72,34.38),
#             (-7.94,-42.02,35.68),
#             (-7.02,55.14,-1.9),
#             (-26.12,-37.88,-14.04),
#             (-10.06,-54.62,11.06),
#             (-46.96,-68.38,29.04),
#             (-35.28,-80.92,36.28)]

# labels = ['pHipp','Prec','PCC','MPFC','PHC','RSC','aAG','pAG']

# # setup nifti masker
# masker = NiftiSpheresMasker(
    
#     pmn_coords, # these are the x,y,z coordinates of the regions given in the paper
#     radius=5, # in mm | this value is adjusted since each 
#     # region consists of 100 adjoining voxels,
#     # calculatin told 5.8mm radius but keeping it 5mm 
#     # so that the sphere doenst exceed the actual region
#     smoothing_fwhm=6, # in mm | this value is adjusted since the original data is smoothed with 6mm kernel
#     standardize='psc', # standardize the time series
#     standardize_confounds=True,
#     detrend=True,
#     low_pass=0.1,
#     high_pass=0.008,
#     t_r=2.470,
#     # memory='nilearn_catch2',
#     # memory_level=5,
#     verbose=0,
#     clean__butterworth__padtype="even",  # kwarg to modify Butterworth filter
# )

# # masker fit and get the time series
# time_series_all = []
# for i in range(len(bold_files)):
#     time_series_all.append(masker.fit_transform(bold_files[i], confounds=rp_files[i]))
#     print("done with young subject: ", [i])

# # # convert the time series to numpy array
# time_series_all = np.array(time_series_all)

# # # save the time series to a file
# time_series_file = "/scratch/data/r23ab0003/dataset/camcan/raw_data/middle_mov_BIDS/Middle_age_PMN_time_series.npy"
# np.save(time_series_file, time_series_all)