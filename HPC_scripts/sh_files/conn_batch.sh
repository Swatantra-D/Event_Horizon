#!/bin/bash
#SBATCH --job-name=conn_prep
#SBATCH --output=%j.log
#SBATCH --error=%j.err
#SBATCH --partition=fat # Partition Name
#SBATCH --nodes=1-2
#SBATCH --cpus-per-task=128
#SBATCH --mem=500G
#SBATCH --time=20:00:00

export OMP_NUM_THREADS=100

module load matlab

# Define the path to your MATLAB script
MATLAB_SCRIPT="/iitjhome/r23ab0003/matlab_scripts/twenty_sub_connbatch.m"

# Run the MATLAB script
matlab -nodisplay -nosplash -r "run('$MATLAB_SCRIPT'); exit;"