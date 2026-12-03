#!/bin/bash -l
#SBATCH --job-name=och_angsd_pilot
#SBATCH --partition=main
#SBATCH --nodes=1
#SBATCH --ntasks=1
#SBATCH --cpus-per-task=2
#SBATCH --mem=8G
#SBATCH --time=01:00:00
#SBATCH --chdir=/archive/carpenterlab/pire/pire_ostorhinchus_chrysopomus_lcwgs_nf
#SBATCH --output=/archive/carpenterlab/pire/pire_ostorhinchus_chrysopomus_lcwgs_nf/logs/angsd/%x-%j.out
#SBATCH --error=/archive/carpenterlab/pire/pire_ostorhinchus_chrysopomus_lcwgs_nf/logs/angsd/%x-%j.err

set -euo pipefail
umask 007

REPO=/archive/carpenterlab/pire/pire_ostorhinchus_chrysopomus_lcwgs_nf
PROD=/archive/carpenterlab/pire/pire_ostorhinchus_chrysopomus_lcwgs/GenErode_Och_GCA_049176735.1

ENV="$PROD/conda/envs/trimming-f3f05d0956aa310758906fd10e23a20e"
ANGSD="$ENV/bin/angsd"

REF="$REPO/data/reference/GCA_049176735.1/GCA_049176735.1.fasta"
SITES="$PROD/results/data/reference/GCA_049176735.1.repma.angsd.txt"

OUTDIR="$REPO/results/angsd/pilot_two_samples_${SLURM_JOB_ID:?}"
BAMLIST="$OUTDIR/pilot_bams.txt"

for file in \
    "$ANGSD" "$REF" "${REF}.fai" \
    "$SITES" "${SITES}.idx" "${SITES}.bin" \
    "$REPO/manifests/bam_list_all.txt"
do
    [[ -s "$file" ]] || {
        echo "STOP: Missing or empty input: $file" >&2
        exit 1
    }
done

mkdir -p "$OUTDIR"

python3 - "$REPO/manifests/bam_list_all.txt" "$BAMLIST" <<'PY'
from pathlib import Path
import sys

manifest = Path(sys.argv[1])
destination = Path(sys.argv[2])

wanted = {"OchACan007", "OchCCat037"}
selected = []

for line in manifest.read_text().splitlines():
    path = Path(line)
    sample = path.name.split(".")[0]

    if sample in wanted:
        if not path.is_file() or not Path(str(path) + ".bai").is_file():
            raise SystemExit(f"STOP: Missing BAM or index: {path}")
        selected.append(line)

if len(selected) != 2 or {Path(p).name.split(".")[0] for p in selected} != wanted:
    raise SystemExit("STOP: Pilot sample validation failed")

destination.write_text("\n".join(selected) + "\n")
print("Pilot BAMs:", *selected, sep="\n")
PY

echo "=== ANGSD PILOT ==="
date
echo "Job: $SLURM_JOB_ID"
echo "Host: $(hostname)"
echo "Output: $OUTDIR"

"$ANGSD" \
    -b "$BAMLIST" \
    -ref "$REF" \
    -sites "$SITES" \
    -r JBMBXP010000001.1:1-100000 \
    -minMapQ 25 \
    -minQ 30 \
    -remove_bads 1 \
    -GL 2 \
    -doMajorMinor 1 \
    -doMaf 1 \
    -doCounts 1 \
    -P 2 \
    -out "$OUTDIR/pilot"

echo
echo "=== OUTPUTS ==="
ls -lh "$OUTDIR"

echo
echo "PILOT COMMAND COMPLETED"
date
