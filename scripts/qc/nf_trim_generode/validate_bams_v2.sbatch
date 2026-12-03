#!/bin/bash -l
#SBATCH --job-name=och_bam_validation
#SBATCH --partition=main
#SBATCH --nodes=1
#SBATCH --ntasks=1
#SBATCH --cpus-per-task=1
#SBATCH --mem=4G
#SBATCH --time=02:00:00

set -euo pipefail

BASE=/archive/carpenterlab/pire/pire_ostorhinchus_chrysopomus_lcwgs/GenErode_Och_GCA_049176735.1
BAMDIR="$BASE/results/data/bam"
RESCALED="$BASE/results/data/bam_rescaled"
SAMTOOLS=/archive/carpenterlab/pire/pire_ostorhinchus_chrysopomus_lcwgs/GenErode_Och_GCA_049176735.1/conda/envs/trimming-f3f05d0956aa310758906fd10e23a20e/bin/samtools

[[ -x "$SAMTOOLS" ]] || {
    echo "STOP: Expected Samtools executable not found"
    exit 1
}

[[ -d "$BAMDIR" && -d "$RESCALED" ]] || {
    echo "STOP: BAM directories missing"
    exit 1
}

echo "=== BAM INTEGRITY VALIDATION ==="
date
"$SAMTOOLS" --version | head -n 1

checked=0
failed=0

while IFS= read -r -d '' bam; do
    ((checked+=1))

    if [[ ! -s "$bam" || ! -s "${bam}.bai" ]]; then
        echo "FAIL: Missing or empty BAM/index pair: $bam"
        ((failed+=1))
    elif ! "$SAMTOOLS" quickcheck -v "$bam"; then
        echo "FAIL: BAM quickcheck: $bam"
        ((failed+=1))
    fi
done < <(
    find "$BAMDIR" "$RESCALED" -maxdepth 1 -type f \
        \( -name '*.realn.bam' -o -name '*.rescaled.bam' \) \
        -print0
)

echo
echo "=== VALIDATION SUMMARY ==="
echo "BAMs checked: $checked / 379"
echo "Failed checks: $failed"

if [[ "$checked" -ne 379 || "$failed" -ne 0 ]]; then
    echo "VALIDATION INCOMPLETE OR FAILED"
    exit 1
fi

echo "QUICKCHECK PASSED"
date
