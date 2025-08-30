## Code for parcellation and time series extraction from all of the ROIs ###

import os
import re
import sys
import time
import glob
import nilearn
import tempfile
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
from joblib import Memory

# start the timer
start_time = time.time()

# relocating the temporary directory for joblib to a larger space
# Set temporary directory at the start of your script
temp_dir = "/scratch/data/r23ab0003/temp_joblib"
os.makedirs(temp_dir, exist_ok=True)

# Set environment variables
os.environ['TMPDIR'] = temp_dir
os.environ['JOBLIB_TEMP_FOLDER'] = temp_dir
os.environ['TEMP'] = temp_dir
os.environ['TMP'] = temp_dir

# Override Python's default temp directory
tempfile.tempdir = temp_dir

print(f"Using temporary directory: {temp_dir}")

# Create custom memory object
temp_dir = "/scratch/data/r23ab0003/temp_joblib"
os.makedirs(temp_dir, exist_ok=True)
memory = Memory(temp_dir, verbose=1)

## get the paths of the files

# data directories
base_data_dir = "/scratch/data/r23ab0003/dataset/camcan/raw_data/Rest_preproc/"  # the base data directory
# getting the files
# folders = ['middle_mov_BIDS', 'young_mov_BIDS', 'old_mov_BIDS'] # not required since the data is not separated like that
# roi folder
roi_dir = "/iitjhome/r23ab0003/roi_files/"
# get the atlas file
# atlas = "/iitjhome/r23ab0003/roi_files/schaefer_2018/Schaefer2018_400Parcels_7Networks_order_FSLMNI152_2mm.nii.gz"
atlas_2 = "/iitjhome/r23ab0003/roi_files/Desikan_space-MNI152NLin6_res-2x2x2.nii.gz" # get desikan atlas
nilearn_memory = "/scratch/data/r23ab0003/dataset/camcan/raw_data/nilearn_temp"


# get all the files starting with "dswausub" (not just "dswausub-CC") for each group
file_list = []

data_dir = base_data_dir
file_pattern = os.path.join(data_dir, "group*", "sub-*", "epi_rest", "dswausub-CC*.nii.gz")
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
# masker = MultiNiftiLabelsMasker(labels_img=atlas, standardize="psc", detrend=False, memory=memory, verbose=1, n_jobs=45)
masker_2 = MultiNiftiLabelsMasker(labels_img=atlas_2, standardize="psc", detrend=False, memory=None, verbose=1, n_jobs=32)
# masker.fit(file_list[0])

# print("Masker fit done")
# print("number of files", num_files)
# masker fit and get the time series

# get the time series for all subjects
# time_series = masker.fit_transform(file_list)
time_series_all_desikan = masker_2.fit_transform(file_list)


# convert the time series to numpy array
# time_series_all = np.array(time_series)
time_series_all_desikan = np.array(time_series_all_desikan)
# save the time series to a file
# time_series_file = "/scratch/data/r23ab0003/dataset/camcan/raw_data/timesereis_files/time_series_schaefer_400.npy"
# np.save(time_series_file, time_series_all)
time_series_file_desikan = "/iitjhome/r23ab0003/event_horizon/Event_Horizon/Work/data/time_series_rest_desikan_all.npy"
np.save(time_series_file_desikan, time_series_all_desikan)

# save the subject ids to a .csv file
subject_ids_file = "/iitjhome/r23ab0003/event_horizon/Event_Horizon/Work/data/subject_ids_rest_desikan.csv"
subject_ids_df = pd.DataFrame(subject_ids, columns=["subject_id"])
subject_ids_df.to_csv(subject_ids_file, index=False)

# print("Time series saved to", time_series_file)
print("Subject ids saved to", subject_ids_file)

# print the shape of the time series
# print("Time series shape", time_series_all.shape)
print("Subject ids shape", subject_ids_df.shape)

# print the subject ids
print(subject_ids_df)

end_time = time.time()
# print the time for the script to run
print("Script run time:", end_time - start_time)