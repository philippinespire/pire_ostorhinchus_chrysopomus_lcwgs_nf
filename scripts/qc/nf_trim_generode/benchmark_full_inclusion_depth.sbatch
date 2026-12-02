#!/bin/bash -l
#SBATCH --job-name=och_depth_full_test
#SBATCH --partition=main
#SBATCH --nodes=1
#SBATCH --ntasks=1
#SBATCH --cpus-per-task=1
#SBATCH --mem=24G
#SBATCH --time=12:00:00

set -euo pipefail

BASE=/archive/carpenterlab/pire/pire_ostorhinchus_chrysopomus_lcwgs/GenErode_Och_GCA_049176735.1
ROOT="$BASE/work/fa/c92e29655a12d1aa725179a9f1b977"
SAMTOOLS="$BASE/conda/envs/trimming-f3f05d0956aa310758906fd10e23a20e/bin/samtools"

SAMPLE=OchCCat037
BAM="$BASE/results/data/bam/${SAMPLE}.merged.L98.realn.bam"
BED="$ROOT/inclusion_sites.bed"
BASES=658880477

OUTDIR="$HOME/och_generode_recovery/qc_inclusion_full"
OUT="$OUTDIR/${SAMPLE}.inclusion_depth.tsv"

[[ -x "$SAMTOOLS" && -s "$BAM" && -s "${BAM}.bai" && -s "$BED" ]] || {
    echo "STOP: Required input unavailable"
    exit 1
}

mkdir -p "$OUTDIR"

[[ ! -e "$OUT" ]] || {
    echo "STOP: Benchmark output already exists"
    exit 1
}

TMP="${OUT}.tmp.${SLURM_JOB_ID}"
trap 'rm -f "$TMP"' EXIT

echo "=== FULL INCLUSION DEPTH BENCHMARK ==="
echo "Sample: $SAMPLE"
echo "Included reference bases: $BASES"
date

START=$SECONDS

"$SAMTOOLS" depth -Q 30 -q 25 -b "$BED" "$BAM" |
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

mv "$TMP" "$OUT"

echo
echo "=== RESULTS ==="
cat "$OUT"

echo
echo "Elapsed seconds: $((SECONDS - START))"
echo "FULL-REFERENCE BENCHMARK PASSED"
date
