#!/bin/bash
#SBATCH --job-name=copy_move_middleage
#SBATCH --output=copy_move_middleage.out
#SBATCH --error=copy_move_middleage.err
#SBATCH --time=01:00:00
#SBATCH --partition=fat
#SBATCH --ntasks=1
#SBATCH --cpus-per-task=96
#SBATCH --mem=400G

# Install csvkit via pip
module load python

# Define paths
csv_file="/iitjhome/r23ab0003/slurm_commands/camCAN_data.csv"
path1="/scratch/data/r23ab0003/dataset/camcan/raw_data/Raw_movie_BIDS"
path2="/scratch/data/r23ab0003/dataset/camcan/raw_data/middle_age_mov_BIDS"

# Extract SubIDs where Group is "Middle" using Python
sub_ids=$(python -c "
import csv, sys
with open('$csv_file', 'r') as f:
    reader = csv.DictReader(f)
    for row in reader:
        if row['Group'] == 'Middle':
            print(row['SubID'])
")

# Copy folders recursively
for sub_id in $sub_ids; do
    src_folder="$path1/$sub_id"
    dest_folder="$path2/$sub_id"
    if [ -d "$src_folder" ]; then
        cp -r "$src_folder" "$dest_folder"
    else
        echo "Source folder $src_folder does not exist."
    fi
done