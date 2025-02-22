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
import matplotlib.pyplot as plt



# data imports
roi_file = "/iitjhome/r23ab0003/roi_files/PM_voxel_clusters.nii"
base_data_dir = "/scratch/data/r23ab0003/dataset/camcan/raw_data/"
files = ['middle_mov_BIDS', 'young_mov_BIDS', 'old_mov_BIDS']

# get the paths of the files