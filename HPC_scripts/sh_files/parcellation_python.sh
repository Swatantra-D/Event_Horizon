#!/bin/bash
#SBATCH --job-name=parcellation
#SBATCH --output=%j.out
#SBATCH --error=%j.err
#SBATCH --time=00:03:00
#SBATCH --partition=medium
#SBATCH --ntasks=1
#SBATCH --cpus-per-task=12
#SBATCH --mem=25G


module load python/3.11
source /iitjhome/r23ab0003/nat311/bin/activate
pip install git+https://github.com/cosanlab/nltools
python /iitjhome/r23ab0003/python_scripts/parcellation_PMN.py