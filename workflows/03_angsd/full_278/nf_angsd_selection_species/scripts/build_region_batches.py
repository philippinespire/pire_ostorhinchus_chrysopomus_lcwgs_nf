#!/usr/bin/env python3
"""Partition an entire FASTA reference into contiguous ANGSD -rf batches."""

import argparse
import csv
import shutil
import tempfile
from itertools import zip_longest
from pathlib import Path


def load_reference(fai_path, contigs_path):
    records = []
    total_bases = 0

    with fai_path.open() as fai, contigs_path.open() as contigs:
        for number, pair in enumerate(
            zip_longest(fai, contigs), 1
        ):
            fai_line, contig_line = pair

            if fai_line is None or contig_line is None:
                raise ValueError(
                    "Reference index and contig manifest differ in length"
                )

            fields = fai_line.rstrip("\n").split("\t")

            if len(fields) < 2:
                raise ValueError(f"Malformed FASTA index line {number}")

            name = fields[0]
            length = int(fields[1])

            if name != contig_line.strip():
                raise ValueError(
                    f"Contig mismatch at line {number}: {name}"
                )

            if length <= 0:
                raise ValueError(f"Invalid contig length: {name}")

            records.append((name, length))
            total_bases += length

    if len(records) != 235263:
        raise ValueError(
            f"Expected 235263 contigs, found {len(records)}"
        )

    if total_bases != 1040770694:
        raise ValueError(
            f"Unexpected reference length: {total_bases}"
        )

    return records, total_bases


def generate(records, target_bp, output_dir):
    output_dir.parent.mkdir(parents=True, exist_ok=True)

    if output_dir.exists():
        raise ValueError("Output directory already exists")

    temporary = Path(
        tempfile.mkdtemp(
            prefix=".region_batches_tmp_",
            dir=output_dir.parent
        )
    )

    manifest = []
    current_regions = []
    current_bases = 0

    def flush():
        nonlocal current_regions, current_bases

        if not current_regions:
            return

        batch_id = f"batch_{len(manifest) + 1:06d}"
        filename = f"{batch_id}.regions"

        (temporary / filename).write_text(
            "".join(current_regions)
        )

        manifest.append({
            "batch_id": batch_id,
            "region_file": filename,
            "reference_bp": current_bases,
            "region_count": len(current_regions),
        })

        current_regions = []
        current_bases = 0

    try:
        for chrom, length in records:
            start = 1

            while start <= length:
                available = target_bp - current_bases
                remaining = length - start + 1
                take = min(available, remaining)

                end = start + take - 1

                current_regions.append(
                    f"{chrom}:{start}-{end}\n"
                )

                current_bases += take
                start = end + 1

                if current_bases == target_bp:
                    flush()

        flush()

        manifest_path = temporary / "batch_manifest.tsv"

        with manifest_path.open("w", newline="") as handle:
            writer = csv.DictWriter(
                handle,
                fieldnames=[
                    "batch_id",
                    "region_file",
                    "reference_bp",
                    "region_count",
                ],
                delimiter="\t",
                lineterminator="\n",
            )

            writer.writeheader()
            writer.writerows(manifest)

        # Independently verify exact reference coverage.
        reference_index = 0
        expected_start = 1
        checked_bases = 0
        checked_regions = 0

        for batch in manifest:
            path = temporary / batch["region_file"]
            batch_bases = 0
            batch_regions = 0

            with path.open() as handle:
                for line in handle:
                    chrom, positions = line.strip().split(":", 1)
                    start_text, end_text = positions.split("-")

                    start = int(start_text)
                    end = int(end_text)

                    if reference_index >= len(records):
                        raise ValueError("Unexpected extra genomic region")

                    expected_chrom, expected_length = records[
                        reference_index
                    ]

                    if chrom != expected_chrom:
                        raise ValueError(
                            "Contig order or coverage mismatch"
                        )

                    if start != expected_start:
                        raise ValueError(
                            f"Gap or overlap in {chrom}: "
                            f"expected {expected_start}, got {start}"
                        )

                    if end < start or end > expected_length:
                        raise ValueError(
                            f"Invalid region: {line.strip()}"
                        )

                    size = end - start + 1

                    batch_bases += size
                    batch_regions += 1
                    checked_bases += size
                    checked_regions += 1

                    expected_start = end + 1

                    if end == expected_length:
                        reference_index += 1
                        expected_start = 1

            if batch_bases != batch["reference_bp"]:
                raise ValueError("Batch base count mismatch")

            if batch_regions != batch["region_count"]:
                raise ValueError("Batch region count mismatch")

            if batch_bases > target_bp:
                raise ValueError("Batch exceeds target size")

        if reference_index != len(records):
            raise ValueError("Not all reference sequences represented")

        if expected_start != 1:
            raise ValueError("Final reference sequence incomplete")

        expected_total = sum(length for _, length in records)

        if checked_bases != expected_total:
            raise ValueError("Reference base count mismatch")

        temporary.rename(output_dir)

        print("PASS: Every reference sequence represented")
        print("PASS: Every reference base represented once")
        print("PASS: No gaps or overlapping batch regions")
        print("Reference sequences:", f"{len(records):,}")
        print("Reference bases:", f"{checked_bases:,}")
        print("Genomic batches:", f"{len(manifest):,}")
        print("Total region records:", f"{checked_regions:,}")
        print("Target bases per batch:", f"{target_bp:,}")
        print("First batch bases:", f"{manifest[0]['reference_bp']:,}")
        print("Last batch bases:", f"{manifest[-1]['reference_bp']:,}")
        print("Batch manifest:", output_dir / "batch_manifest.tsv")

    except Exception:
        shutil.rmtree(temporary, ignore_errors=True)
        raise


def main():
    parser = argparse.ArgumentParser()

    parser.add_argument("--fai", required=True, type=Path)
    parser.add_argument("--contigs", required=True, type=Path)
    parser.add_argument("--output-dir", required=True, type=Path)
    parser.add_argument("--target-bp", type=int, default=5000000)

    args = parser.parse_args()

    if args.target_bp < 1:
        parser.error("--target-bp must be positive")

    records, total = load_reference(args.fai, args.contigs)

    print("=== REFERENCE BATCH GENERATION ===")
    print("Validated reference bases:", f"{total:,}")

    generate(records, args.target_bp, args.output_dir)


if __name__ == "__main__":
    main()
