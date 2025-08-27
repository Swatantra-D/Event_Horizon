#!/bin/bash
#SBATCH --job-name=conn_prep
#SBATCH --output=%j.log
#SBATCH --error=%j.err
#SBATCH --partition=fat
#SBATCH --nodes=1
#SBATCH --cpus-per-task=24
#SBATCH --ntasks=1
#SBATCH --mem-per-cpu=14G
#SBATCH --time=08:00:00

export OMP_NUM_THREADS=22

module load matlab

# Define the path to your MATLAB script
MATLAB_SCRIPT="/iitjhome/r23ab0003/event_horizon/Event_Horizon/HPC_scripts/mat_files/conn_all_final_resting.m"

# Run the MATLAB script
matlab -nodisplay -nosplash -r "run('$MATLAB_SCRIPT'); exit;"