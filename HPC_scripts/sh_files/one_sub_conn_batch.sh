#!/bin/bash
#SBATCH --job-name=conn_preprocess_one_sub
#SBATCH --output=conn_preprocess_one_sub_%j.log
#SBATCH --error=conn_preprocess_one_sub_%j.err
#SBATCH --partition=fat # Partition Name
#SBATCH --nodes=1
#SBATCH --cpus-per-task=128
#SBATCH --mem=300G
#SBATCH --time=12:00:00
#SBATCH --mail-type=END,FAIL
#SBATCH --mail-user=r23ab0003@iitj.ac.in

export OMP_NUM_THREADS=128

module load matlab

# Define the path to your MATLAB script
MATLAB_SCRIPT="/iitjhome/r23ab0003/slurm_commands/one_sub_connbatch.m"

# Run the MATLAB script
matlab -nodisplay -nosplash -r "run('$MATLAB_SCRIPT'); exit;"
