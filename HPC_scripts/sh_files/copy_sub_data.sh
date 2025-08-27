#!/usr/bin/env bash
#SBATCH --job-name=copy_files
#SBATCH --output=copy.out
#SBATCH --error=copy.err
#SBATCH --time=00:15:00
#SBATCH --partition=fat
#SBATCH --ntasks=1
#SBATCH --cpus-per-task=24
#SBATCH --mem=60G 



# Copy subject folders listed in a CSV (header: subject_id)
# CSV: /iitjhome/r23ab0003/event_horizon/Event_Horizon/Work/data/subject_ids_desikan_68.csv
# SRC: /scratch/data/r23ab0003/dataset/camcan/raw_data/Raw_rest
# DST: /scratch/data/r23ab0003/dataset/camcan/raw_data/Rest_preproc

# set -euo pipefail

# CSV="/iitjhome/r23ab0003/event_horizon/Event_Horizon/Work/data/subject_ids_desikan_68.csv"
# SRC="/scratch/data/r23ab0003/dataset/camcan/raw_data/Raw_rest"
# DST="/scratch/data/r23ab0003/dataset/camcan/raw_data/Rest_preproc"

# mkdir -p "$DST"

# LOG_OK="copied_subjects.log"
# LOG_MISS="missing_subjects.log"
# : > "$LOG_OK"
# : > "$LOG_MISS"

# echo "Starting copy at: $(date)"
# echo "CSV:  $CSV"
# echo "SRC:  $SRC"
# echo "DEST: $DST"
# echo

# # tail skips header; tr removes CR if any; awk 'NF' removes blank lines; sort -u deduplicates
# tail -n +2 "$CSV" | tr -d '\r' | awk 'NF' | sort -u | while read -r ID; do
#     FOLDER_SRC="${SRC}/sub-${ID}"
#     FOLDER_DST="${DST}/sub-${ID}"
#     if [ -d "$FOLDER_SRC" ]; then
#         if [ -d "$FOLDER_DST" ]; then
#             echo "Exists, skipping sub-${ID}"
#         else
#             echo "Copying sub-${ID}"
#             rsync -a --info=NAME,PROGRESS2 "$FOLDER_SRC" "$DST"/
#             echo "sub-${ID}" >> "$LOG_OK"
#         fi
#     else
#         echo "Missing sub-${ID}" >&2
#         echo "sub-${ID}" >> "$LOG_MISS"
#     fi
# done

# echo
# echo "Finished at: $(date)"
# echo "Copied:  $(wc -l < "$LOG_OK") subjects (see $LOG_OK)"
# echo "Missing: $(wc -l < "$LOG_MISS") subjects (see $LOG_MISS)"