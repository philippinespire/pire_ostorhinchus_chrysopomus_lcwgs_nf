#!/bin/bash -l
#SBATCH --job-name=och_278_maf_gw
#SBATCH --partition=main
#SBATCH --nodes=1
#SBATCH --ntasks=1
#SBATCH --cpus-per-task=4
#SBATCH --mem=48G
#SBATCH --time=12:00:00
#SBATCH --exclude=d1-w6420a-11,d6-w6420b-05

set -euo pipefail

REPO=/archive/carpenterlab/pire/pire_ostorhinchus_chrysopomus_lcwgs_nf
ROOT="$REPO/work/angsd/nf_angsd_selection_pilot/r_plotting_setup"

BATCHDIR="$ROOT/full_278_region_batches_v1"
ARRAYROOT="$ROOT/full278_genomewide_array01"

MASK=/archive/carpenterlab/pire/pire_ostorhinchus_chrysopomus_lcwgs/GenErode_Och_GCA_049176735.1/results/data/reference/GCA_049176735.1.repma.angsd.txt

REF="$REPO/data/reference/GCA_049176735.1/GCA_049176735.1.fasta"

ANGSD="$REPO/work/angsd/nf_angsd_selection_pilot/retry_02/conda/envs/nf-angsd-selection-0b4aa2a323b3c7f34b3e60fbad0ba718/bin/angsd"

ID="${SLURM_ARRAY_TASK_ID:?Missing SLURM array task ID}"

if ! [[ "$ID" =~ ^[0-9]+$ ]]; then
    echo "STOP: Invalid array task ID"
    exit 1
fi

if ! { (( ID >= 2 && ID <= 207 )) || (( ID == 209 )); }; then
    echo "STOP: Task ID outside approved batch range"
    exit 1
fi

printf -v NUMBER '%06d' "$ID"

BATCH="$BATCHDIR/batch_${NUMBER}.regions"
OUT="$ARRAYROOT/batch_${NUMBER}"
PREFIX="$OUT/och_full278_batch${NUMBER}"

[[ -s "$BATCH" ]] || exit 1
[[ -x "$ANGSD" ]] || exit 1
[[ "$(wc -l < "$ARRAYROOT/bamlist_278.txt")" -eq 278 ]] || exit 1

# Never silently overwrite a previous task's output.
mkdir "$OUT"

echo "=== GENOME-WIDE ANGSD TECHNICAL ANALYSIS ==="
date
echo "SLURM job: $SLURM_JOB_ID"
echo "Array task: $ID"
echo "Node: $(hostname)"
echo "Individuals: 278"
echo "Batch: $NUMBER"
echo "Regions: $(wc -l < "$BATCH")"
echo "Filter: -minInd 1 (technical analysis only)"

"$ANGSD" \
    -bam "$ARRAYROOT/bamlist_278.txt" \
    -ref "$REF" \
    -rf "$BATCH" \
    -sites "$MASK" \
    -GL 1 \
    -doMajorMinor 4 \
    -doMaf 1 \
    -doCounts 1 \
    -minMapQ 25 \
    -minQ 30 \
    -minInd 1 \
    -P 4 \
    -out "$PREFIX"

echo
echo "=== VERIFY OUTPUT ==="

test -s "${PREFIX}.mafs.gz"
gzip -t "${PREFIX}.mafs.gz"

gzip -cd "${PREFIX}.mafs.gz" |
    awk 'END {printf "MAF data records: %d\n", NR-1}'

echo "PASS: Batch ${NUMBER} completed"
date
