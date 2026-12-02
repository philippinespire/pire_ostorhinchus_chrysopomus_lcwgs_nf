#!/bin/bash -l
#SBATCH --job-name=och_inclusion_depth
#SBATCH --partition=main
#SBATCH --nodes=1
#SBATCH --ntasks=1
#SBATCH --cpus-per-task=1
#SBATCH --mem=24G
#SBATCH --time=02:00:00
#SBATCH --array=1-278%4

set -euo pipefail

BASE=/archive/carpenterlab/pire/pire_ostorhinchus_chrysopomus_lcwgs/GenErode_Och_GCA_049176735.1
RECOVERY="$HOME/och_generode_recovery"

MANIFEST="$RECOVERY/inclusion_depth_manifest.tsv"
BED="$BASE/work/fa/c92e29655a12d1aa725179a9f1b977/inclusion_sites.bed"
SAMTOOLS="$BASE/conda/envs/trimming-f3f05d0956aa310758906fd10e23a20e/bin/samtools"

OUTDIR="$RECOVERY/qc_inclusion_full"
BASES=658880477

[[ -s "$MANIFEST" && -s "$BED" && -x "$SAMTOOLS" ]] || {
    echo "STOP: Required inputs missing"
    exit 1
}

LINE=$(sed -n "${SLURM_ARRAY_TASK_ID}p" "$MANIFEST")
IFS=$'\t' read -r SAMPLE BAM <<< "$LINE"

[[ -n "$SAMPLE" && -s "$BAM" && -s "${BAM}.bai" ]] || {
    echo "STOP: Invalid sample/BAM/index"
    exit 1
}

mkdir -p "$OUTDIR"
OUT="$OUTDIR/${SAMPLE}.inclusion_depth.tsv"

# Reuse the previously successful benchmark output only.
if [[ -e "$OUT" ]]; then
    if [[ "$SAMPLE" == "OchCCat037" ]] &&
       awk -F '\t' '
       NR == 2 &&
       $1 == "OchCCat037" &&
       $2 == "12.013836" &&
       $3 == "533626056" &&
       $4 == "658880477" {found=1}
       END {exit !found}
       ' "$OUT"; then
        echo "REUSED VERIFIED BENCHMARK: $SAMPLE"
        exit 0
    fi

    echo "STOP: Existing output requires review: $OUT"
    exit 1
fi

TMP="${OUT}.tmp.${SLURM_JOB_ID}_${SLURM_ARRAY_TASK_ID}"
trap 'rm -f "$TMP"' EXIT

echo "=== CORRECTED INCLUSION DEPTH ==="
echo "Sample: $SAMPLE"
date

"$SAMTOOLS" depth \
    -Q 30 \
    -q 25 \
    -b "$BED" \
    "$BAM" |
awk -v sample="$SAMPLE" -v bases="$BASES" '
BEGIN {
    OFS="\t"
    print "sample", "mean_depth", "covered_positions", "included_bases"
}
{
    sum += $3
    if ($3 > 0) covered++
}
END {
    printf "%s\t%.6f\t%d\t%d\n",
        sample, sum/bases, covered+0, bases
}' > "$TMP"

[[ $(wc -l < "$TMP") -eq 2 ]] || {
    echo "STOP: Unexpected summary format"
    exit 1
}

mv "$TMP" "$OUT"

echo "=== RESULT ==="
cat "$OUT"
echo "SAMPLE DEPTH COMPLETE"
date
