### Code for parcellation and time series extraction from all of the ROIs ###


# import sys
# import subprocess

# packages = [
#     "nilearn",
#     "pandas",
#     "numpy",
#     "seaborn",
#     "matplotlib",
#     "ipywidgets",
#     "jupyter_rfb",
#     # os, re, sys, glob are built-in modules and do not need pip installation
# ]

# for pkg in packages:
#     subprocess.run(["pip3", "install", pkg], check=True)


# Importing necessary libraries

import os
import re
import sys
import time
import glob
import nilearn
import pandas as pd
import numpy as np
# import seaborn as sns
# import matplotlib
import nilearn.connectome
# import ipywidgets as widgets
# import matplotlib.pyplot as plt
# import jupyter_rfb


# from nilearn import masking
from nilearn.maskers import *

# start the timer
start_time = time.time()

# get the paths of the files

# data directories
base_data_dir = "/scratch/data/r23ab0003/dataset/camcan/raw_data/"  # the base data directory
# getting the files
folders = ['middle_mov_BIDS', 'young_mov_BIDS', 'old_mov_BIDS']
# roi file
roi = "/iitjhome/r23ab0003/roi_files/combined_mask.nii.gz"

# get all the files starting with "dswausub-CC" for each group
file_list = []
for folder in folders:
    data_dir = os.path.join(base_data_dir, folder)
    file_pattern = os.path.join(data_dir, "group*", "sub-CC*", "func", "dswausub-CC*.nii.gz")
    file_list.extend(glob.glob(file_pattern, recursive=True))

# file_pattern = os.path.join(data_dir, "dswausub-CC*.nii")
# save the 8 chars after "dswausub-" as the subject id
subject_ids = [file.split("-")[1][:8] for file in file_list]
# file_list = glob.glob(file_pattern,recursive=True)
# sort the files
# file_list.sort()
# get the number of files
num_files = len(file_list)

# setup nifti masker
masker = MultiNiftiLabelsMasker(labels_img=roi, standardize="psc", detrend=True, memory=None, verbose=3, n_jobs=100)

# masker.fit(file_list[0])

print("Masker fit done")
print("number of files", num_files)
# masker fit and get the time series

# get the time series for all subjects
time_series = masker.fit_transform(file_list)


# convert the time series to numpy array
time_series_all = np.array(time_series)

# save the time series to a file
time_series_file = "/iitjhome/r23ab0003/event_horizon/Event_Horizon/Work/data/time_series_allroi.npy"
np.save(time_series_file, time_series_all)

# save the subject ids to a .csv file
subject_ids_file = "/iitjhome/r23ab0003/event_horizon/Event_Horizon/Work/data/subject_ids.csv"
subject_ids_df = pd.DataFrame(subject_ids, columns=["subject_id"])
subject_ids_df.to_csv(subject_ids_file, index=False)

print("Time series saved to", time_series_file)
print("Subject ids saved to", subject_ids_file)

# print the shape of the time series
print("Time series shape", time_series_all.shape)
print("Subject ids shape", subject_ids_df.shape)

# print the subject ids
print(subject_ids_df)

end_time = time.time()
# print the time for the script to run
print("Script run time:", end_time - start_time)