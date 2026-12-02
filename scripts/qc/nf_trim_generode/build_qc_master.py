#!/usr/bin/env python3
"""Rebuild the 278-fish NF-trim-generode QC master table."""

from pathlib import Path
import csv
import math
import re
import sys

home = Path.home() / "och_generode_recovery"
depthdir = home / "qc_inclusion_full"

base = Path(
    "/archive/carpenterlab/pire/"
    "pire_ostorhinchus_chrysopomus_lcwgs/"
    "GenErode_Och_GCA_049176735.1/results"
)

output = Path(sys.argv[1])
manifest = home / "inclusion_depth_manifest.tsv"

expected = {
    line.split("\t")[0]
    for line in manifest.read_text().splitlines()
    if line.strip()
}

files = sorted(depthdir.glob("*.inclusion_depth.tsv"))
records = []

for file in files:
    with file.open(newline="") as f:
        rows = list(csv.DictReader(f, delimiter="\t"))

    if len(rows) != 1:
        raise SystemExit(f"Invalid corrected report: {file}")

    row = rows[0]
    sample = row["sample"]
    pop = sample[3:7]

    if pop not in {"ACan", "ACat", "ATum",
                   "CBur", "CCat", "CTum"}:
        raise SystemExit(f"Unknown population: {sample}")

    matches = list(
        (base / "depth").glob(
            f"{sample}.Q25.L*.bam.dpstats.txt"
        )
    )

    if len(matches) != 1:
        raise SystemExit(f"Masked depth mismatch: {sample}")

    masked_depth = float(matches[0].read_text().strip())

    amber = base / "amber" / f"{sample}.amber_MQ25.txt"
    if not amber.is_file():
        raise SystemExit(f"Missing AMBER: {sample}")

    match = re.search(
        r"^average depth per window:\s*([0-9.eE+-]+)",
        amber.read_text(),
        re.MULTILINE
    )

    if not match:
        raise SystemExit(f"Invalid AMBER report: {sample}")

    corrected = float(row["mean_depth"])
    covered = int(row["covered_positions"])
    bases = int(row["included_bases"])

    if (
        bases != 658880477
        or not 0 <= covered <= bases
        or not math.isfinite(corrected)
        or corrected < 0
    ):
        raise SystemExit(f"Invalid depth fields: {sample}")

    records.append({
        "sample": sample,
        "population": pop,
        "corrected_mean_depth": corrected,
        "coverage_breadth_pct": round(
            100 * covered / bases, 4
        ),
        "original_masked_depth": masked_depth,
        "amber_window_depth": float(match.group(1)),
        "exploratory_depth_flag": (
            "below_0.1x" if corrected < 0.1 else
            "below_0.5x" if corrected < 0.5 else
            "none"
        )
    })

samples = [r["sample"] for r in records]

if (
    len(records) != 278
    or len(set(samples)) != 278
    or set(samples) != expected
):
    raise SystemExit("STOP: Sample inventory mismatch")

with output.open("x", newline="") as f:
    writer = csv.DictWriter(
        f,
        fieldnames=records[0].keys(),
        delimiter="\t",
        lineterminator="\n",
    )
    writer.writeheader()
    writer.writerows(records)

print(f"Rebuilt {len(records)} QC records: {output}")
