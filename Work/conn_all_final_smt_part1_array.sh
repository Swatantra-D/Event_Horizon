#!/bin/bash
#SBATCH --job-name=smt_prec
#SBATCH --output=smt_%A_%a.log
#SBATCH --error=smt_%A_%a.err
#SBATCH --partition=fat
#SBATCH --nodes=1
#SBATCH --cpus-per-task=16
#SBATCH --ntasks=1
#SBATCH --mem=350G
#SBATCH --time=01-10:00:00

module load matlab
export OMP_NUM_THREADS="${SLURM_CPUS_PER_TASK:-16}"
export MKL_NUM_THREADS="$OMP_NUM_THREADS"
export OPENBLAS_NUM_THREADS="$OMP_NUM_THREADS"

MATLAB_SCRIPT="/iitjhome/r23ab0003/event_horizon/Event_Horizon/Work/conn_all_final_smt_part1_batch.m"

matlab -nodisplay -nosplash -noFigureWindows -r "run('$MATLAB_SCRIPT'); exit;"