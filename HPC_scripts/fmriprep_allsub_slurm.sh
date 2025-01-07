#!/bin/bash
#SBATCH --job-name=fmriprep_rest_small # Job name
#SBATCH --partition=fat # Partition Name
#SBATCH --nodes=1 # Run all processes on a single node
#SBATCH --ntasks=5 # Run five
#SBATCH --cpus-per-task=28 # Number of CPU cores per task
#SBATCH --mem=128gb # Total memory limit
#SBATCH --time=20:00:00 # Time limit hrs:min:sec
#SBATCH --output=fmriprep_rest_small_%j.log # Standard output and error log
export OMP_NUM_THREADS=28

module load singularity

IMGNAME=fmriprep-23.2.1.simg
BASEDIR=/scratch/data/r23ab0003/dataset/camcan/raw_data/raw_rest_small
IMG=/iitjhome/r23ab0003/fmriprep/$IMGNAME
OUTDIR=$BASEDIR/derivatives
WORKDIR=$BASEDIR/work
TMPDIR=$BASEDIR/temp
DATADIR="$BASEDIR"
FS_LICENSE=/scratch/data/r23ab0003/dataset/camcan/raw_data/raw_rest_small/derivatives/license.txt

NCORES=28

# Find all participant directories (assuming they are named sub-*)
PARTICIPANTS=$(ls $DATADIR | grep -E '^sub-')

for PARTICIPANT in $PARTICIPANTS; do
    singularity run \
        -B "$BASEDIR":/data \
        -B "$WORKDIR":/work \
        -B "$DATADIR":/data:ro \
        -B "$FS_LICENSE":/fs_license.txt \
        -B "$OUTDIR":/out \
        -e \
        "$IMG" \
        /data /out participant \
        --bold2t1w-dof 6 \
        --output-spaces T1w fsaverage \
        --nthreads "$NCORES" \
        --omp-nthreads 28 \
        --fs-license-file /fs_license.txt \
        --skip_bids_validation \
        --participant-label "$PARTICIPANT" \
        -w /work
done