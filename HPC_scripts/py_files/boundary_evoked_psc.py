### This script is used to calculate the boundary evoked PSC for the ROI's ###

#   The nifti files are denoised 


#     GPT suggested that we get PSC for two conditions and then subtract them to get the boundary evoked PSC
#     The two conditions are: 
#         1. At the boundary
#         2. Between the boundaries
#         
#         Might need to install specific tools:
#         check what kind of troubles are there
#
#         Getting started with parcellation
#         The parcellation requires denoised smoothed preprocessed data | which is done
#         1. the data is needed to be imported
#
#         



# library imports
import os
import sys
import time
import scipy
import nilearn
import numpy as np
import pandas as pd
import nibabel as nib
import seaborn as sns
# import nltools as nlt
# import nistats as nst
import matplotlib.pyplot as plt



## data imports ##
# ROIs: AMY, TP, aPHC, PRC, isthmus, MTG, VC (Lateral Occipital Lingual Gyrus, Cuneus)

roi_file = "/iitjhome/r23ab0003/roi_files/PM_voxel_clusters.nii"
base_data_dir = "/scratch/data/r23ab0003/dataset/camcan/raw_data/"
files = ['middle_mov_BIDS', 'young_mov_BIDS', 'old_mov_BIDS']

# get the paths of the files