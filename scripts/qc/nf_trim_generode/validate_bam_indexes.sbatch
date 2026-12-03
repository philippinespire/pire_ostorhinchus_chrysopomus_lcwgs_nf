#!/bin/bash -l
#SBATCH --job-name=och_index_validation
#SBATCH --partition=main
#SBATCH --nodes=1
#SBATCH --ntasks=1
#SBATCH --cpus-per-task=1
#SBATCH --mem=4G
#SBATCH --time=02:00:00

set -euo pipefail

BASE=/archive/carpenterlab/pire/pire_ostorhinchus_chrysopomus_lcwgs/GenErode_Och_GCA_049176735.1
SAMTOOLS="$BASE/conda/envs/trimming-f3f05d0956aa310758906fd10e23a20e/bin/samtools"

checked=0
failed=0

echo "=== BAM INDEX VALIDATION ==="
date

while IFS= read -r -d '' bam; do
    ((checked+=1))

    if [[ ! -s "${bam}.bai" ]]; then
        echo "FAIL: Missing or empty index: $bam"
        ((failed+=1))
        continue
    fi

    if ! "$SAMTOOLS" idxstats "$bam" > /dev/null; then
        echo "FAIL: Index access: $bam"
        ((failed+=1))
    fi
done < <(
    find "$BASE/results/data/bam" \
         "$BASE/results/data/bam_rescaled" \
         -maxdepth 1 -type f \
         \( -name '*.realn.bam' -o -name '*.rescaled.bam' \) \
         -print0
)

echo
echo "=== INDEX VALIDATION SUMMARY ==="
echo "BAM indexes checked: $checked / 379"
echo "Failed checks: $failed"

if [[ "$checked" -ne 379 || "$failed" -ne 0 ]]; then
    echo "INDEX VALIDATION FAILED"
    exit 1
fi

echo "INDEX VALIDATION PASSED"
date
