### Code for parcellation and time series extraction from the PMN atlas ###


import sys
import subprocess

packages = [
    "nilearn",
    "pandas",
    "numpy",
    "seaborn",
    "matplotlib",
    "ipywidgets",
    "jupyter_rfb",
    # os, re, sys, glob are built-in modules and do not need pip installation
]

for pkg in packages:
    subprocess.run(["pip3", "install", pkg], check=True)


# Importing necessary libraries

import os
import re
import sys
import glob
import nilearn
import pandas as pd
import numpy as np
import seaborn as sns
import matplotlib
import nilearn.connectome
import ipywidgets as widgets
import matplotlib.pyplot as plt
import jupyter_rfb


from nilearn import plotting
from nilearn import masking
from IPython.display import display
from nilearn.maskers import *
from nilearn.connectome import ConnectivityMeasure



# get the paths of the files

data_dir = "/scratch/data/r23ab0003/dataset/camcan/raw_data/middle_mov_BIDS/"

roi_file = "/iitjhome/r23ab0003/roi_files/PM_voxel_clusters.nii"

# get all the files starting with "dswausub-CC"
file_pattern = os.path.join(data_dir, "dswausub-CC*.nii")
file_list = glob.glob(file_pattern,recursive=True)
# sort the files
file_list.sort()
# get the number of files
num_files = len(file_list)

# setup nifti masker
masker = NiftiLabelsMasker(labels_img=roi_file, standardize="psc", memory='nilearn_cache', verbose=1)

# masker fit and get the time series
# time_series_all = []
# for file in file_list:
#     time_series = masker.fit_transform(file)
#     time_series_all.append(time_series)

# # convert the time series to numpy array
# time_series_all = np.array(time_series_all)

# # save the time series to a file
# time_series_file = "/scratch/data/r23ab0003/dataset/camcan/raw_data/middle_mov_BIDS/Middle_age_PMN_time_series.npy"
# np.save(time_series_file, time_series_all)