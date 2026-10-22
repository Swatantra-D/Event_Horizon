#!/usr/bin/env bash
set -euo pipefail

# Set SOURCE_DIR to the directory containing sub-* subject directories.
SOURCE_DIR="/scratch/data/r23ab0003/dataset/camcan/Raw_rest"
LIST_DIR="./selected_subjects"
DEST_DIR="./selected_subjects_data"

mkdir -p "$DEST_DIR"

for group in young middle old; do
    group_dest="$DEST_DIR/$group"
    mkdir -p "$group_dest"

    while IFS= read -r subject; do
        [[ -z "$subject" ]] && continue
        mapfile -t matches < <(find "$SOURCE_DIR" -type d -name "$subject" -print)
        if (( ${#matches[@]} == 0 )); then
            printf 'Missing subject directory: %s\n' "$subject" >&2
            exit 1
        fi
        cp -a "${matches[0]}" "$group_dest/"
    done < "$LIST_DIR/${group}_subjects.txt"
done

printf 'Copied selected subjects to %s\n' "$DEST_DIR"