#!/usr/bin/env bash
#SBATCH --job-name=och_angsd_r3_resume
#SBATCH --partition=main
#SBATCH --nodes=1
#SBATCH --ntasks=1
#SBATCH --cpus-per-task=2
#SBATCH --mem=16G
#SBATCH --time=3-00:00:00
#SBATCH --exclusive=user
#SBATCH --exclude=d1-w6420a-11,d6-w6420b-05
#SBATCH --chdir=/archive/carpenterlab/pire/pire_ostorhinchus_chrysopomus_lcwgs_nf
#SBATCH --output=/archive/carpenterlab/pire/pire_ostorhinchus_chrysopomus_lcwgs_nf/logs/angsd/%x-%j.out
#SBATCH --error=/archive/carpenterlab/pire/pire_ostorhinchus_chrysopomus_lcwgs_nf/logs/angsd/%x-%j.err

set -euo pipefail

REPO=/archive/carpenterlab/pire/pire_ostorhinchus_chrysopomus_lcwgs_nf
PIPE="$REPO/nf-pipelines/nf-angsd-selection"
PARAMS="$REPO/config/angsd/nf_angsd_selection_pilot_retry03.yaml"
CONFIG="$REPO/config/angsd/nf_angsd_selection_pilot_retry03.config"
WORK="$REPO/work/angsd/nf_angsd_selection_pilot/retry_03"
CONDA_CACHE="$REPO/work/angsd/nf_angsd_selection_pilot/retry_02/conda"
LOGS="$REPO/logs/angsd"
REPORTS="$REPO/reports/angsd"

EXPECTED_COMMIT=7875891fc158ef55b35007fb298c2f2cd6ee600e
SESSION=bcde3d04-bf10-4c00-9c4e-21917a10b02d

[[ -n "${SLURM_JOB_ID:-}" ]] || {
    echo "STOP: Must run inside a SLURM allocation"
    exit 1
}

[[ "$(git -C "$REPO/nf-pipelines" rev-parse HEAD)" == "$EXPECTED_COMMIT" ]] || {
    echo "STOP: Unexpected PIRE pipeline version"
    exit 1
}

for file in \
    "$PIPE/main.nf" \
    "$PIPE/nextflow.config" \
    "$PARAMS" \
    "$CONFIG"
do
    [[ -s "$file" ]] || {
        echo "STOP: Missing required file: $file"
        exit 1
    }
done

[[ -d "$WORK/.nextflow/cache/$SESSION" ]] || {
    echo "STOP: Original Retry 3 session cache missing"
    exit 1
}

mkdir -p \
    "$WORK" \
    "$LOGS" \
    "$REPORTS"

module purge
module load nextflow/23.10.1

export PATH="/home/tburris/miniconda3/bin:$PATH"
export CONDA_PKGS_DIRS="$CONDA_CACHE/pkgs"
export NXF_CONDA_CACHEDIR="$CONDA_CACHE/envs"
export NXF_OPTS="-Xms1g -Xmx12g"
export NXF_ANSI_LOG=false

echo "=== ANGSD PILOT RESUME START ==="
date
echo "SLURM job: $SLURM_JOB_ID"
echo "Driver node: $(hostname)"
echo "Pipeline commit: $EXPECTED_COMMIT"
echo "Work directory: $WORK"
echo "Resume session: $SESSION"
echo "Conda cache: $NXF_CONDA_CACHEDIR"

nextflow -version
conda --version

cd "$WORK"

nextflow \
    -log "$LOGS/nextflow-${SLURM_JOB_ID}.log" \
    -c "$CONFIG" \
    run "$PIPE/main.nf" \
    -profile testwahab \
    -params-file "$PARAMS" \
    -with-report "$REPORTS/report-${SLURM_JOB_ID}.html" \
    -with-trace "$REPORTS/trace-${SLURM_JOB_ID}.txt" \
    -with-timeline "$REPORTS/timeline-${SLURM_JOB_ID}.html" \
    -work-dir "$WORK" \
    -resume "$SESSION"

echo "=== ANGSD PILOT RESUME COMPLETED ==="
date
