## Code for parcellation and time series extraction from all of the ROIs ###

## library imports ###############
import os
import re
import sys
import time
import glob
import nilearn
import tempfile
import pandas as pd
import numpy as np
import scipy.io as sio
# import seaborn as sns
# import matplotlib
import nilearn.connectome
# import ipywidgets as widgets
# import matplotlib.pyplot as plt
# import jupyter_rfb


# from nilearn import masking
from nilearn.maskers import *
from joblib import Memory

###################################
# # start the timer
start_time = time.time() # time starts
### data imports and file path definings ####



# relocating the temporary directory for joblib to a larger space
# Set temporary directory at the start of your script
temp_dir = "/scratch/data/p24ai0201/temp_joblib"
os.makedirs(temp_dir, exist_ok=True)

# Change tempdir
os.environ['TMPDIR'] = temp_dir
os.environ['JOBLIB_TEMP_FOLDER'] = temp_dir
os.environ['TEMP'] = temp_dir
os.environ['TMP'] = temp_dir

# Override Python's default temp directory
tempfile.tempdir = temp_dir

print(f"Using temporary directory: {temp_dir}")

# Create custom memory object
memory = Memory(temp_dir, verbose=1)
print("memory object created")
## get the paths of the files

# data directories
base_data_dir = "/scratch/data/p24ai0201/Cam_Can_resting_state"  # the base data directory
# getting the files
# folders = ['middle_mov_BIDS', 'young_mov_BIDS', 'old_mov_BIDS'] # not required since the data is not separated like that
# roi folder
roi_dir = "/iitjhome/p24ai0201/roi_files"
# get the atlas file
atlas = "/iitjhome/p24ai0201/roi_files/schaefer_2018/Schaefer2018_400Parcels_7Networks_order_FSLMNI152_2mm.nii.gz"
atlas_2 = "/iitjhome/p24ai0201/roi_files/Desikan_space-MNI152NLin6_res-2x2x2.nii.gz" # get desikan atlas
nilearn_memory = "/scratch/data/p24ai0201/nilearn_memory"


# get all the files starting with "dswausub" (not just "dswausub-CC") for each group
file_list = []
art_outlier_list = []

data_dir = base_data_dir
file_pattern = os.path.join(data_dir, "group5", "sub-*", "epi_rest", "dswausub-CC*")
file_list.extend(glob.glob(file_pattern, recursive=True))
# get the art outlier files
art_outlier_pattern = os.path.join(data_dir, "group5", "sub-*", "epi_rest", "art_regression_outliers_ausub*.mat")
art_outlier_list.extend(glob.glob(art_outlier_pattern, recursive=True))

# file_pattern = os.path.join(data_dir, "dswausub-CC*.nii")
# save the 8 chars after "dswausub-" as the subject id
subject_ids = [file.split("-")[1][:8] for file in file_list]
# file_list = glob.glob(file_pattern,recursive=True)
# sort the files
# file_list.sort()
# get the number of files
num_files = len(file_list)
print("Number of Subjects:", num_files)

## Now lets calculate the total percentage of outliers and only go forward with the ones less than 20% flagged timepoints
preproc_sub = []
discard_sub = []


# get the loop for the filtered subjects
for subject in subject_ids:

    # get the corresponding art outlier file
    art_outlier_file = [file for file in art_outlier_list if subject in file]
    # read the art outlier matlab matrix
    outlier_mat = sio.loadmat(art_outlier_file[0])['R']
    # get the number of outliers
    total_outliers = outlier_mat.sum()
    # get the total number of timepoints
    if total_outliers <= 53:
        preproc_sub.append(subject)
    else:
        discard_sub.append(subject)

refined_sub_list = subject_ids

# now discard the nii files which contain subject ids from discard_sub
filtered = [(sub, f) for sub, f in zip(refined_sub_list, file_list) if sub not in discard_sub]
refined_sub_list, file_list = zip(*filtered) if filtered else ([], [])
refined_sub_list = list(refined_sub_list)
file_list = list(file_list)



# setup nifti masker
masker = NiftiLabelsMasker(labels_img=atlas_2, standardize="psc", detrend=False, memory=memory, verbose=0)
masker2 = NiftiLabelsMasker(labels_img=atlas, standardize="psc", detrend=False, memory=memory, verbose=0)

time_series = []
final_subjects = []


for file, subj_id in zip(file_list, refined_sub_list):
        try:
            ts = masker.fit_transform(file)
            time_series.append(ts)
            final_subjects.append(subj_id)
        # clear nilearn memory after each iteration to prevent memory overload
            masker.memory.clear(warn=False)
            print(f"Processed {file} (subject {subj_id})")
        except Exception as e:
            print(f"Error processing {file} (subject {subj_id})")
            continue


# one for the other atlas

time_series2 = []
final_subjects2 = []


for file, subj_id in zip(file_list, refined_sub_list):
        try:
            ts = masker2.fit_transform(file)
            time_series2.append(ts)
            final_subjects2.append(subj_id)
        # clear nilearn memory after each iteration to prevent memory overload
            masker2.memory.clear(warn=False)
            print(f"Processed {file} (subject {subj_id})")
        except Exception as e:
            print(f"Error processing {file} (subject {subj_id})")
            continue
# masker_2 = MultiNiftiLabelsMasker(labels_img=atlas_2, standardize="psc", detrend=False, memory=None, verbose=1, n_jobs=32)
# masker.fit(file_list[0])

# print("Masker fit done")
# print("number of files", num_files)
# masker fit and get the time series

# get the time series for all subjects
# time_series = masker.fit_transform(file_list)


# convert the time series to numpy array
time_series_all = np.array(time_series2)
time_series_all_desikan = np.array(time_series)
# save the time series to a file
time_series_file = "/iitjhome/p24ai0201/time_series_data/time_series_resting_schaefer_400G5.npy"
np.save(time_series_file, time_series_all)
time_series_file_desikan = "/iitjhome/p24ai0201/time_series_data/time_series_rest_desikan_allG5.npy"
np.save(time_series_file_desikan, time_series_all_desikan)

# save the subject ids to a .csv file
subject_ids_file = "/iitjhome/p24ai0201/time_series_data/subject_ids_restingG5.csv"
subject_ids_df = pd.DataFrame(subject_ids, columns=["subject_id"])
subject_ids_df.to_csv(subject_ids_file, index=False)

# save the final_subjects to a csv file
final_subjects_file = "/iitjhome/p24ai0201/time_series_data/final_subjects_resting_schefar400G5.csv"
final_subjects_file_2 = "/iitjhome/p24ai0201/time_series_data/final_subjects_resting_desikanG5.csv"
final_subjects_df_2 = pd.DataFrame(final_subjects, columns=["subject_id"])
final_subjects_df = pd.DataFrame(final_subjects2, columns=["subject_id"])
final_subjects_df.to_csv(final_subjects_file, index=False)
final_subjects_df_2.to_csv(final_subjects_file_2, index=False)

# save the discarded subjects to a csv file
discarded_subjects_file = "/iitjhome/p24ai0201/time_series_data/discarded_subjects_resting_desikanG5.csv"
discarded_subjects_df = pd.DataFrame(discard_sub, columns=["subject_id"])
discarded_subjects_df.to_csv(discarded_subjects_file, index=False)



# print("Time series saved to", time_series_file)
print("Subject ids saved to", subject_ids_file)

# print the shape of the time series
# print("Time series shape", time_series_all.shape)
print("Subject ids shape", subject_ids_df.shape)

# print the subject ids
# print(subject_ids_df)

end_time = time.time()
# print the time for the script to run
print("Script run time:", (end_time - start_time) / 3600, "hours")