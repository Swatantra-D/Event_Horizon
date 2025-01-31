#!/bin/bash
#SBATCH --job-name=conn_prep
#SBATCH --output=%j.log
#SBATCH --error=%j.err
#SBATCH --partition=fat # Partition Name
#SBATCH --nodes=1-2
#SBATCH --ntasks=1
#SBATCH --cpus-per-task=3
#SBATCH --mem-per-cpu=64G
#SBATCH --time=10:00:00

export OMP_NUM_THREADS=3

module load matlab

# Define the path to your MATLAB script
MATLAB_SCRIPT="/iitjhome/r23ab0003/matlab_scripts/Middle_age_preproc.m"

# Run the MATLAB script
matlab -nodisplay -nosplash -r "run('$MATLAB_SCRIPT'); exit;"