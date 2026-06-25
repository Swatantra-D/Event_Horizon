import shutil
from pathlib import Path
import pandas as pd

# Set paths
source_dir = Path(r"C:\Datasets\Main\raw_data")
dest_dir = Path(r"C:\Datasets\Main\excluded_subjects")
excluded_file = Path(r"C:\Datasets\Main\time_series_data\excluded_subjects.csv")

# Create destination
dest_dir.mkdir(parents=True, exist_ok=True)

# Read excluded subjects
df = pd.read_csv(excluded_file)
excluded_subjects = df.iloc[:, 0].tolist()

# Copy each subject
for subject in excluded_subjects:
    subject = str(subject).strip().strip('"')
    if subject and subject.lower() != 'excluded_subjects':
        src = source_dir / subject
        dst = dest_dir / subject
        if src.exists():
            shutil.copytree(src, dst, dirs_exist_ok=True)
            print(f"✓ Copied: {subject}")
        else:
            print(f"✗ Not found: {subject}")

print("Done!")
