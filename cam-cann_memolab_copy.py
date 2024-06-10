# # The memolab code consesion

# # import some libraries
# import numpy as np
# import pandas as pd
# import os
# import matplotlib.pyplot as plt
# import seaborn as sns
# import scipy

# ## Define some functions

# def se(data): # standard error
#     return np.sqrt(np.var(data)/len(data))

# def ci(data): # confidence interval
#     return se(data) * 1.96

# ## Create event boundary windows
# my_TR = 2.47
# nTime = 193
# # boundaries = pd.read_csv(r"/home/cdbrkr/data/Cam_CANN_preprocessed_Movie_watching_fMRI/EventsBYD.csv")
# boundaries = pd.read_csv(r"/home/cdbrkr/data/Cam_CANN_preprocessed_Movie_watching_fMRI/EventsBYD.csv")

# boundaries['TR'] = boundaries['Events']/my_TR
# # window size
# window_TR = 2

# boundary_windows = np.array((0,nTime))


##### Tired of self | gpt conversion version #####
# define sample to analyze (discovery or replication)
# Libraries:
import os
import numpy as np
import pandas as pd
import seaborn as sns 
import matplotlib.pyplot as plt

from scipy import loadmat


this_group = "Replication"
print(this_group, 'sample')


# define functions
def se(x):
    return np.sqrt(np.var(x) / len(x))  # function to calculate SE

def ci(x):
    return np.sqrt(np.var(x) / len(x)) * 1.96  # function to calculate 95% CI

# color palettes
mycolors = ['#f2a68c','#929292','#e6664d','#8ce9f7','#3c7ff5','#934be0','#fcd841','#95df3a']
module_colors = ["#fcd841","#3c7ff5","#8ce9f7"]  # for "Dorsal PM", "Ventral PM", "Ventral PM-to-Dorsal PM"

import matplotlib.colors as mcolors

# color scales
gray_colors = mcolors.LinearSegmentedColormap.from_list("gray_scale", ["gray90", "gray10"])
heat_colors = mcolors.LinearSegmentedColormap.from_list("heat_scale", ["#009FFF", "white", "#ff5858"])
blue_colors = mcolors.LinearSegmentedColormap.from_list("blue_scale", ["gray70", "gray90", "#56CCF2", "#2F80ED", "#0575E6"])

# create event boundary windows
my_TR = 2.47
nTime = 193  # total number of movie TRs
boundaries = pd.read_csv(r'/home/cdbrkr/data/Cam_CANN_preprocessed_Movie_watching_fMRI/EventsBYD.csv')  # from Ben-Yakov & Henson (2018) - updated Nov 2020
boundaries['TR'] = boundaries['Boundary'] / my_TR

# I am now classifying time points as in (1) or outside (0) of an event transition window,
# with a window centered on each boundary
# test the effect of window size
window_TR = 2

boundary_windows = np.zeros(nTime)
boundaries['adjustedTR'] = round(boundaries['TR'] + 2)  # accounting for HRF lag (~5s) before rounding to nearest TR
for b in range(len(boundaries)):
    min_point = int(boundaries['adjustedTR'].iloc[b] - window_TR)
    max_point = int(boundaries['adjustedTR'].iloc[b] + window_TR)
    boundary_windows[min_point:max_point] = 1


# option to re-define nTime if we only want to analyze up to a certain point.
# added to check the influence of the "gun shot" event toward the end of the movie (no change to results)
# nTime = 162
boundary_windows = boundary_windows[:nTime]

# print('Analyzing PMN connectivity over', nTime, 'TRs (', round(nTime * my_TR, 2), 'seconds ) of movie watching')

# timeseries_file = '../submission-orig/{}/PM_node_timeseries_{}.csv'.format(this_group, this_group)
# print('Loading PMN time series from:', timeseries_file)
timeseries_file = "/home/cdbrkr/data/fMRI/Movie_watching/movie-20240529T082525Z-001/movie/movie_old.mat"

all_data = loadmat(timeseries_file)
# for testing -- analyze subset of time points
all_data = all_data[all_data['Time'] <= nTime]

all_data['Subject'] = all_data['Subject'].astype('category')
all_data['Node'] = all_data['Node'].astype('category')

subjects = all_data['Subject'].cat.categories
n_subs = len(subjects)
print('Total Number of Subjects =', n_subs)

rois = all_data['Node'].cat.categories
print('ROIs =', rois)

import numpy as np
import plotly.express as px
import plotly.graph_objects as go
import matplotlib.pyplot as plt
import seaborn as sns
from scipy import stats

# number of unique connections for 8x8 rois
nConnections = ((len(rois)*len(rois)) - len(rois))/2

# scale the data
scaled_data = all_data.copy()
scaled_data['Z'] = scaled_data.groupby(['Subject', 'Node'])['Value'].transform(lambda x: stats.zscore(x))

lim = np.ceil(max(abs(scaled_data['Z'])))

# plotly interactive plot
fig = px.line(scaled_data, x='Time', y='Z', color='Node', animation_frame='Subject', 
              color_discrete_sequence=mycolors, line_group='Node', hover_name='Node')
fig.update_layout(title='Z scored PM time series', xaxis_title='TR', yaxis_range=[-lim,lim])
fig.show()

# summarise timeseries
summary_timeseries = scaled_data.groupby(['Time', 'Node']).agg(MeanZ=('Z', 'mean'), SEZ=('Z', 'sem')).reset_index()

# seaborn plot
plt.figure(figsize=(12, 6))
sns.lineplot(data=summary_timeseries, x='Time', y='MeanZ', hue='Node', palette=mycolors, linewidth=2.5)
plt.fill_between(summary_timeseries['Time'], summary_timeseries['MeanZ'] - summary_timeseries['SEZ'], 
                 summary_timeseries['MeanZ'] + summary_timeseries['SEZ'], color='grey', alpha=0.2)
plt.title('Group-averaged ROI time-series')
plt.xlabel('Time (seconds)')
plt.ylabel('Mean Z')
plt.grid(True)
plt.show()


#### gettign the timeseries datasets ####
# Exploring the dataset
import pandas as pd
import numpy as np

from scipy.io import loadmat


filepath = r"/home/cdbrkr/data/fMRI/Movie_watching/movie-20240529T082525Z-001/movie/movie_old.mat"

# import the mat file
data = loadmat(filepath)

# explore the mat file
for key in data.keys():
    print(key)

# explore movie old
movie_old = data['movie_old'] ## (instances,timeseries,voxels)
print(movie_old.shape) # check shape
movie_old = pd.DataFrame(movie_old) # convert to pandas dataframe
movie_old.head() # check the first few rows

print(movie_old[1][0]) # check the first element
movie_old[1][0].shape # check the shape of the first element
