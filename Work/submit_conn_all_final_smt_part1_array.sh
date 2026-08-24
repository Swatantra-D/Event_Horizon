#!/bin/bash
set -euo pipefail

DATA_FOLDER="/scratch/data/r23ab0003/dataset/camcan/raw_data/smt_preproc"
BATCH_SIZE=10

num_subjects=$(find "$DATA_FOLDER" -mindepth 1 -maxdepth 1 -type d -name 'sub-*' | wc -l)
num_batches=$(( (num_subjects + BATCH_SIZE - 1) / BATCH_SIZE ))

if [ "$num_batches" -lt 1 ]; then
  echo "No subjects found in $DATA_FOLDER" >&2
  exit 1
fi

echo "Submitting $num_batches Slurm array tasks with batch size $BATCH_SIZE"
sbatch --export=ALL,CONN_BATCH_SIZE="$BATCH_SIZE" --array=1-"$num_batches" "$(dirname "$0")/conn_all_final_smt_part1_array.sh"