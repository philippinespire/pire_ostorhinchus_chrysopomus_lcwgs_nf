#!/usr/bin/env python3
"""Validate archived NF-trim-generode corrected-depth QC."""

from pathlib import Path
from collections import Counter
import csv
import math

repo = Path(__file__).resolve().parents[3]

root = repo / "results/mapping_qc/nf_trim_generode"
manifest = root / "inclusion_depth_manifest.tsv"
master = root / "nf_trim_generode_qc_master_278.tsv"
depthdir = root / "depth_inclusion"

expected_populations = {
    "ACan": 24,
    "ACat": 41,
    "ATum": 36,
    "CBur": 64,
    "CCat": 63,
    "CTum": 50,
}

bases_expected = 658880477

with manifest.open() as f:
    manifest_samples = [
        line.rstrip("\n").split("\t")[0]
        for line in f if line.strip()
    ]

with master.open(newline="") as f:
    rows = list(csv.DictReader(f, delimiter="\t"))

files = list(depthdir.glob("*.inclusion_depth.tsv"))

master_samples = [row["sample"] for row in rows]

assert len(manifest_samples) == 278
assert len(set(manifest_samples)) == 278

assert len(master_samples) == 278
assert len(set(master_samples)) == 278

assert set(master_samples) == set(manifest_samples)
assert len(files) == 278

assert {
    p.name.removesuffix(".inclusion_depth.tsv")
    for p in files
} == set(manifest_samples)

counts = Counter()
below_01 = 0
below_05 = 0

for row in rows:
    sample = row["sample"]
    pop = sample[3:7]

    assert pop in expected_populations
    assert row["population"] == pop

    report = depthdir / f"{sample}.inclusion_depth.tsv"

    with report.open(newline="") as f:
        depth_rows = list(csv.DictReader(f, delimiter="\t"))

    assert len(depth_rows) == 1

    source = depth_rows[0]

    assert source["sample"] == sample

    depth = float(source["mean_depth"])
    covered = int(source["covered_positions"])
    bases = int(source["included_bases"])

    assert bases == bases_expected
    assert 0 <= covered <= bases
    assert math.isfinite(depth) and depth >= 0

    master_depth = float(row["corrected_mean_depth"])
    breadth = float(row["coverage_breadth_pct"])

    assert math.isclose(
        depth, master_depth, rel_tol=0, abs_tol=1e-7
    )

    assert math.isclose(
        breadth,
        round(100 * covered / bases, 4),
        rel_tol=0,
        abs_tol=1e-7,
    )

    for field in ("original_masked_depth", "amber_window_depth"):
        value = float(row[field])
        assert math.isfinite(value) and value >= 0

    flag = (
        "below_0.1x" if depth < 0.1 else
        "below_0.5x" if depth < 0.5 else
        "none"
    )

    assert row["exploratory_depth_flag"] == flag

    counts[pop] += 1
    below_01 += depth < 0.1
    below_05 += depth < 0.5

assert dict(counts) == expected_populations
assert below_01 == 47
assert below_05 == 134

print("=== FINAL REPOSITORY QC VALIDATION ===")
print("Manifest samples: 278/278")
print("Master table: 278/278")
print("Depth reports: 278/278")
print("Population counts: PASS")
print("Depth/breadth consistency: PASS")
print("Low-depth flags: PASS")
print(f"Below 0.1x: {below_01}")
print(f"Below 0.5x: {below_05}")
print("FINAL REPOSITORY QC VALIDATION PASSED")
