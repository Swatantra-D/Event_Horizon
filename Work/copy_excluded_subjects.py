import os
import shutil
import pandas as pd
from pathlib import Path
from tqdm import tqdm

def copy_excluded_subjects(source_dir, dest_dir, excluded_list_file):
    """
    Copy all excluded subject folders from source to destination directory.
    
    Parameters:
    -----------
    source_dir : str
        Directory containing subject folders to copy from
    dest_dir : str
        Directory to copy excluded subjects to
    excluded_list_file : str
        Path to CSV/TXT file containing list of excluded subjects
    """
    
    # Verify paths
    source_dir = Path(source_dir)
    dest_dir = Path(dest_dir)
    excluded_list_file = Path(excluded_list_file)
    
    if not source_dir.exists():
        print(f"❌ Error: Source directory does not exist: {source_dir}")
        return False
    
    if not excluded_list_file.exists():
        print(f"❌ Error: Excluded list file does not exist: {excluded_list_file}")
        return False
    
    # Create destination directory if it doesn't exist
    dest_dir.mkdir(parents=True, exist_ok=True)
    print(f"✓ Destination directory ready: {dest_dir}")
    
    # Read excluded subjects
    print(f"\n📖 Reading excluded subjects from: {excluded_list_file}")
    
    # Try reading as CSV first
    try:
        if excluded_list_file.suffix.lower() == '.csv':
            df = pd.read_csv(excluded_list_file)
            excluded_subjects = df.iloc[:, 0].tolist()  # Get first column
        else:
            # Read as text file
            with open(excluded_list_file, 'r') as f:
                excluded_subjects = [line.strip() for line in f.readlines()]
    except Exception as e:
        print(f"❌ Error reading file: {e}")
        return False
    
    # Clean up: remove empty strings, headers, and quotes
    excluded_subjects = [s.strip().strip('"') for s in excluded_subjects 
                        if s.strip() and s.strip().lower() != 'excluded_subjects']
    
    print(f"📋 Found {len(excluded_subjects)} excluded subjects")
    
    # Copy subjects
    copied_count = 0
    skipped_count = 0
    error_count = 0
    
    print(f"\n🔄 Starting to copy subjects...\n")
    
    for subject in tqdm(excluded_subjects, desc="Copying subjects"):
        source_path = source_dir / subject
        dest_path = dest_dir / subject
        
        if source_path.exists():
            try:
                if dest_path.exists():
                    shutil.rmtree(dest_path)
                    print(f"⚠️  Removed existing: {subject}")
                
                shutil.copytree(source_path, dest_path)
                copied_count += 1
            except Exception as e:
                print(f"❌ Error copying {subject}: {e}")
                error_count += 1
        else:
            skipped_count += 1
    
    # Summary
    print(f"\n{'='*60}")
    print(f"📊 Summary:")
    print(f"{'='*60}")
    print(f"✓ Copied: {copied_count}")
    print(f"⊘ Skipped (not found): {skipped_count}")
    print(f"❌ Errors: {error_count}")
    print(f"{'='*60}")
    
    return error_count == 0


if __name__ == "__main__":
    # Default paths
    excluded_list = r"C:\Datasets\Main\time_series_data\excluded_subjects.csv"
    
    print("🔀 Copy Excluded Subjects Script")
    print("="*60)
    
    # Get source directory
    source = input("Enter source directory path: ").strip()
    if not source:
        source = r"C:\Datasets\Main\raw_data"
        print(f"Using default: {source}")
    
    # Get destination directory
    dest = input("Enter destination directory path: ").strip()
    if not dest:
        dest = r"C:\Datasets\Main\excluded_subjects"
        print(f"Using default: {dest}")
    
    # Get excluded list file
    exclude_file = input(f"Enter excluded list file path (default: {excluded_list}): ").strip()
    if not exclude_file:
        exclude_file = excluded_list
    
    print()
    success = copy_excluded_subjects(source, dest, exclude_file)
    
    if success:
        print("\n✅ Operation completed successfully!")
    else:
        print("\n❌ Operation completed with errors!")
