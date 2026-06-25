"""
Convert MATLAB .mat file to Python-friendly formats
Splits metadata (Subject IDs, Ages) from structural connectivity matrices
"""

import scipy.io as sio
import numpy as np
import pandas as pd
import h5py
import os

# Configuration
mat_file_path = r"C:\Users\Swata\Downloads\Normalized_SC_with_subIDs.mat"
output_dir = r"C:\Codes\Event_Horizon\Work\data_exported"

# Create output directory if it doesn't exist
os.makedirs(output_dir, exist_ok=True)

print("Loading MATLAB file...")
mat_data = sio.loadmat(mat_file_path)

# Inspect the file structure
print("\nAvailable variables in MAT file:")
for key in mat_data.keys():
    if not key.startswith('__'):
        print(f"  {key}: {type(mat_data[key])} - shape: {np.array(mat_data[key]).shape}")

# Assuming the table is stored as 'Norm_SC' or similar - adjust based on your actual variable name
# Looking for the main data table
table_var = None
for key in mat_data.keys():
    if not key.startswith('__'):
        data = mat_data[key]
        if hasattr(data, 'dtype') and data.dtype.names:  # It's a structured array
            table_var = key
            break

if table_var is None:
    print("\nWarning: Could not auto-detect table. Please specify the variable name manually.")
    print("Available non-system variables:", [k for k in mat_data.keys() if not k.startswith('__')])
else:
    print(f"\nUsing table variable: {table_var}")
    
    table = mat_data[table_var]
    
    # Extract metadata and matrices
    subject_ids = []
    subject_ids_with_age = []
    ages = []
    connectivity_matrices = []
    
    print(f"\nProcessing {len(table)} subjects...")
    
    for i, row in enumerate(table):
        if i % 100 == 0:
            print(f"  Processing row {i}/{len(table)}")
        
        # Extract metadata columns
        subject_ids.append(row[0][0] if isinstance(row[0], np.ndarray) else row[0])
        subject_ids_with_age.append(row[1][0] if isinstance(row[1], np.ndarray) else row[1])
        ages.append(row[2][0] if isinstance(row[2], np.ndarray) else row[2])
        
        # Extract connectivity matrix (usually a 68x68 double)
        conn_matrix = row[3]
        if isinstance(conn_matrix, np.ndarray):
            connectivity_matrices.append(conn_matrix)
    
    # Create DataFrame with metadata
    metadata_df = pd.DataFrame({
        'Subject_ID': subject_ids,
        'Subject_ID_with_Age': subject_ids_with_age,
        'Age': ages
    })
    
    # Stack connectivity matrices into a 3D array (N_subjects x 68 x 68)
    connectivity_array = np.array(connectivity_matrices)
    
    print(f"\nMetadata shape: {metadata_df.shape}")
    print(f"Connectivity matrices shape: {connectivity_array.shape}")
    
    # ============ EXPORT OPTION 1: HDF5 (Recommended) ============
    # HDF5 keeps everything together and is efficient for large datasets
    hdf5_path = os.path.join(output_dir, "connectivity_data.h5")
    print(f"\nExporting to HDF5: {hdf5_path}")
    
    with h5py.File(hdf5_path, 'w') as f:
        # Store metadata
        f.create_dataset('subject_ids', data=subject_ids, dtype=h5py.string_dtype())
        f.create_dataset('subject_ids_with_age', data=subject_ids_with_age, dtype=h5py.string_dtype())
        f.create_dataset('ages', data=ages)
        
        # Store connectivity matrices
        f.create_dataset('connectivity_matrices', data=connectivity_array, compression='gzip')
        
        # Store metadata about the matrices
        f.attrs['n_regions'] = connectivity_array.shape[1]
        f.attrs['n_subjects'] = connectivity_array.shape[0]
    
    print("✓ HDF5 export complete")
    
    # ============ EXPORT OPTION 2: CSV + NPZ ============
    # CSV for metadata, NPZ for matrices
    csv_path = os.path.join(output_dir, "metadata.csv")
    npz_path = os.path.join(output_dir, "connectivity_matrices.npz")
    
    print(f"\nExporting metadata to CSV: {csv_path}")
    metadata_df.to_csv(csv_path, index=False)
    print("✓ CSV export complete")
    
    print(f"Exporting matrices to NPZ: {npz_path}")
    np.savez_compressed(npz_path, matrices=connectivity_array)
    print("✓ NPZ export complete")
    
    # ============ EXPORT OPTION 3: Individual NPY files ============
    npy_dir = os.path.join(output_dir, "individual_matrices")
    os.makedirs(npy_dir, exist_ok=True)
    print(f"\nExporting individual matrices to: {npy_dir}")
    
    for i, (subj_id, matrix) in enumerate(zip(subject_ids, connectivity_matrices)):
        npy_path = os.path.join(npy_dir, f"{subj_id}_connectivity.npy")
        np.save(npy_path, matrix)
        if (i + 1) % 100 == 0:
            print(f"  Saved {i + 1}/{len(subject_ids)} matrices")
    print("✓ Individual NPY export complete")
    
    print(f"\n{'='*60}")
    print("EXPORT COMPLETE!")
    print(f"{'='*60}")
    print(f"\nOutput directory: {output_dir}")
    print("\nFiles created:")
    print("  1. connectivity_data.h5 - (RECOMMENDED) Single file with all data")
    print("  2. metadata.csv - Subject info in tabular format")
    print("  3. connectivity_matrices.npz - All matrices compressed")
    print("  4. individual_matrices/ - One NPY file per subject")
    
    print("\n" + "="*60)
    print("QUICK START - How to load in Python:")
    print("="*60)
    print("\n# Option 1: Load from HDF5 (Recommended)")
    print("import h5py")
    print("import numpy as np")
    print("\nwith h5py.File('connectivity_data.h5', 'r') as f:")
    print("    subject_ids = list(f['subject_ids'][()])")
    print("    ages = f['ages'][()]")
    print("    matrices = f['connectivity_matrices'][()]")
    print("    single_matrix = matrices[0]  # First subject")
    
    print("\n# Option 2: Load metadata and matrices separately")
    print("import pandas as pd")
    print("import numpy as np")
    print("\nmetadata = pd.read_csv('metadata.csv')")
    print("data = np.load('connectivity_matrices.npz')")
    print("matrices = data['matrices']")
    
    print("\n# Option 3: Load individual matrix")
    print("single_matrix = np.load('individual_matrices/CC110037_connectivity.npy')")

print("\n\nScript completed!")
