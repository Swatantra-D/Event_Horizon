#!/bin/bash

# Script to copy and move excluded subjects from one folder to another
# Usage: ./move_excluded_subjects.sh <source_dir> <dest_dir> <excluded_list_file>

# Configuration - update these paths
SOURCE_DIR="${1:-.}"  # Source directory containing subject folders
DEST_DIR="${2:-.}"    # Destination directory where subjects will be moved
EXCLUDED_LIST="${3:-C:/Datasets/Main/time_series_data/excluded_subjects.csv}"  # Path to excluded subjects list

# Color output for better readability
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Check if source directory exists
if [ ! -d "$SOURCE_DIR" ]; then
    echo -e "${RED}Error: Source directory does not exist: $SOURCE_DIR${NC}"
    exit 1
fi

# Check if destination directory exists, create if not
if [ ! -d "$DEST_DIR" ]; then
    echo -e "${YELLOW}Creating destination directory: $DEST_DIR${NC}"
    mkdir -p "$DEST_DIR"
fi

# Check if excluded list file exists
if [ ! -f "$EXCLUDED_LIST" ]; then
    echo -e "${RED}Error: Excluded list file does not exist: $EXCLUDED_LIST${NC}"
    exit 1
fi

echo -e "${GREEN}Starting to move excluded subjects...${NC}"
echo "Source: $SOURCE_DIR"
echo "Destination: $DEST_DIR"
echo "Excluded list: $EXCLUDED_LIST"
echo ""

# Read excluded subjects from file and process
# Skip the header if it's a CSV file
moved_count=0
skipped_count=0
error_count=0

while IFS= read -r line; do
    # Skip header row and empty lines
    if [[ "$line" == "excluded_subjects" ]] || [[ -z "$line" ]]; then
        continue
    fi
    
    # Clean up the line (remove quotes, whitespace, etc.)
    subject=$(echo "$line" | sed 's/"//g' | xargs)
    
    # Build source and destination paths
    source_path="$SOURCE_DIR/$subject"
    dest_path="$DEST_DIR/$subject"
    
    # Check if source exists
    if [ -e "$source_path" ]; then
        # Copy first, then move (which removes from source)
        if cp -r "$source_path" "$dest_path" 2>/dev/null; then
            if rm -rf "$source_path" 2>/dev/null; then
                echo -e "${GREEN}✓ Moved: $subject${NC}"
                ((moved_count++))
            else
                echo -e "${RED}✗ Error removing source after copy: $subject${NC}"
                ((error_count++))
            fi
        else
            echo -e "${RED}✗ Error copying: $subject${NC}"
            ((error_count++))
        fi
    else
        echo -e "${YELLOW}⊘ Skipped (not found): $subject${NC}"
        ((skipped_count++))
    fi
done < "$EXCLUDED_LIST"

echo ""
echo -e "${GREEN}Summary:${NC}"
echo "Moved: $moved_count"
echo "Skipped: $skipped_count"
echo "Errors: $error_count"

if [ $error_count -eq 0 ]; then
    echo -e "${GREEN}Operation completed successfully!${NC}"
    exit 0
else
    echo -e "${RED}Operation completed with errors!${NC}"
    exit 1
fi
