#!/bin/bash
#SBATCH --job-name=conn_preprocess_one_sub
#SBATCH --output=conn_preprocess_one_sub_%j.log
#SBATCH --error=conn_preprocess_one_sub_%j.err
#SBATCH --partition=fat # Partition Name
#SBATCH --nodes=1
#SBATCH --cpus-per-task=100
#SBATCH --mem=200G
#SBATCH --time=10:00:00

export OMP_NUM_THREADS=100

module load matlab

# Define the path to your MATLAB script
MATLAB_SCRIPT="/iitjhome/r23ab0003/matlab_scripts/one_sub_connbatch.m"

# Run the MATLAB script
matlab -nodisplay -nosplash -r "run('$MATLAB_SCRIPT'); exit;"
