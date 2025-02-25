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
#         2. The roi data is to be imported and
#            - mask data is to be fixed        # using the desican atlas for default now
#            - time series is to be extracted
#                                                  Tried importing scefar and destriux: both of them don't include the subcortical regions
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
# ROIs: AMY, TP, aPHC*, PRC*, isthmus, MTG, VC (Lateral Occipital Lingual Gyrus, Cuneus)

# Indices from the Desikan-Killiany atlas
# 6   L_cuneus_cortex
# 7   L_entorhinal_cortex
# 11  L_isthmus-cingulate_cortex
# 12  L_lateral_occipital_cortex
# 14  L_lingual_gyrus
# 16  L_middle_temporal_gyrus
# 17  L_parahippocampal_gyrus
# 26  L_precuneus_cortex
# 34  L_temporal_pole

# other
# ROI for AMY, aPHC, PRC
# AMY can be found from harvard oxford subcortical atlas | or at neurovault
# aPHC is found at neurovault
# PRC is found | Neurovault 

# data directories
base_data_dir = "/scratch/data/r23ab0003/dataset/camcan/raw_data/"  # the base data directory
# getting the files
folders = ['middle_mov_BIDS', 'young_mov_BIDS', 'old_mov_BIDS']



## roi files

## pmn rois
pmn_roi = "/iitjhome/r23ab0003/roi_files/PM_voxel_clusters.nii"    # the roi file for the PMN atlas

## rest of the cortical roi from the desikan killiany atlas
# getting only the necessary rois
# this would require to download the atlas and making of individual roi masks

## 





# get the paths of the files