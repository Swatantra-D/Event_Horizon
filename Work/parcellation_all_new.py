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
# from nilearn import memory
from nilearn.maskers import NiftiLabelsMasker

# start the timer
start_time = time.time()

# get the paths of the files

# data directories
base_data_dir = "/scratch/data/r23ab0003/dataset/camcan/raw_data/"  # the base data directory
# getting the files
folders = ['middle_mov_BIDS', 'young_mov_BIDS', 'old_mov_BIDS']
# roi file
roi = "/iitjhome/r23ab0003/roi_files/combined_mask.nii.gz"
desican_all = "/iitjhome/r23ab0003/roi_files/combined_desikan_mask.nii.gz"
pmn = "/iitjhome/r23ab0003/roi_files/PM_voxel_clusters.nii"
aPHC = "/iitjhome/r23ab0003/roi_files/aPHC_left_mask.nii.gz"
amy = "/iitjhome/r23ab0003/roi_files/amygdala_mni.nii.gz"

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

# setup nifti maskers


# Set the cache directory to your desired path
# mem = memory.Memory(location='/your/custom/cache_folder')
# Create maskers for all ROI masks
maskers = {
    "pmn": NiftiLabelsMasker(labels_img=pmn, standardize="psc", detrend=True, memory=None, verbose=3),
    "aPHC": NiftiLabelsMasker(labels_img=aPHC, standardize="psc", detrend=True, memory=None, verbose=3),
    "amy": NiftiLabelsMasker(labels_img=amy, standardize="psc", detrend=True, memory=None, verbose=3),
    "desican_all": NiftiLabelsMasker(labels_img=desican_all, standardize="psc", detrend=True, memory=None, verbose=3),
}

# Extract time series for all subjects for each ROI, handling errors
results = {}
valid_subject_ids = {}

for roi_name, masker in maskers.items():
    roi_time_series = []
    roi_valid_subject_ids = []
    for file, subj_id in zip(file_list, subject_ids):
        try:
            ts = masker.fit_transform(file)
            roi_time_series.append(ts)
            roi_valid_subject_ids.append(subj_id)
        except Exception as e:
            print(f"Error processing {file} (subject {subj_id}) for {roi_name}: {e}")
    results[roi_name] = np.array(roi_time_series)
    valid_subject_ids[roi_name] = roi_valid_subject_ids

# Assign results to separate variables for clarity
time_series_pmn = results["pmn"]
time_series_aPHC = results["aPHC"]
time_series_amy = results["amy"]
time_series_desican_all = results["desican_all"]

subject_ids_pmn = valid_subject_ids["pmn"]
subject_ids_aPHC = valid_subject_ids["aPHC"]
subject_ids_amy = valid_subject_ids["amy"]
subject_ids_desican_all = valid_subject_ids["desican_all"]


# Save the time series and subject IDs for each ROI separately

output_dir = "/iitjhome/r23ab0003/event_horizon/Event_Horizon/Work/data/"
os.makedirs(output_dir, exist_ok=True)

for roi_name, ts in results.items():
    # Save time series
    ts_file = os.path.join(output_dir, f"time_series_{roi_name}.npy")
    np.save(ts_file, ts)
    print(f"Time series for {roi_name} saved to {ts_file}")

    # Save subject IDs
    subj_ids = valid_subject_ids[roi_name]
    subj_file = os.path.join(output_dir, f"subject_ids_{roi_name}.csv")
    pd.DataFrame(subj_ids, columns=["subject_id"]).to_csv(subj_file, index=False)
    print(f"Subject IDs for {roi_name} saved to {subj_file}")

    # Print shapes
    print(f"{roi_name} time series shape: {ts.shape}")
    print(f"{roi_name} subject IDs count: {len(subj_ids)}")

end_time = time.time()
print("Script run time:", end_time - start_time)
