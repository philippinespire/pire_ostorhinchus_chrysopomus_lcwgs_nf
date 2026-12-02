# NF-trim-generode: final mapping QC

Date: 2026-12-02
Species: Ostorhinchus chrysopomus

## Workflow provenance

- Upstream pipeline: philippinespire/nf-pipelines/nf-trim-generode
- Pinned commit: 7875891fc158ef55b35007fb298c2f2cd6ee600e
- Successful production recovery: Nextflow 23.10.1
- Final driver: SLURM job 8182442, COMPLETED (0:0)
- Reference assembly: GCA_049176735.1 (ASM4917673v1)
- Total biological individuals: 278
- Historical: 101
- Contemporary: 177

The successful recovery used a separate launcher. The tracked
launcher and recovery history must be reconciled before rerunning
the workflow. Do not assume the tracked launcher reproduces the
successful final run unchanged.

## Output validation

- Realigned BAM/index pairs: 278/278
- Historical rescaled BAM/index pairs: 101/101
- Samtools quickcheck: 379/379 BAMs passed
- BAM index accessibility: 379/379 passed
- Original pipeline depth reports: 278/278
- AMBER TXT/PDF pairs: 278/278
- Historical mapDamage report sets: 101/101
- Corrected inclusion-depth reports: 278/278
- Final depth array: SLURM 8250338, 278 tasks completed (0:0)

BAM-index timestamp warnings were observed; the maximum recorded
timestamp difference was 19 seconds. These warnings alone were
not treated as evidence of invalid indexes.

## Corrected depth methodology

The original BAM_QC command calculated depth using the pipeline's
combined masked-region BED, not the unmasked inclusion regions
intended for downstream analysis.

Original masked-region statistics are preserved and must not be
presented as inclusion-region sequencing depth.

Corrected depth was calculated separately from the realigned BAMs
using:

    samtools depth -Q 30 -q 25 -b inclusion_sites.bed SAMPLE.bam

Parameters:
- Minimum base quality: 30 (-Q)
- Minimum mapping quality: 25 (-q)
- Included reference bases: 658,880,477
- Included fraction of full reference: approximately 63.31%

Mean depth was computed as the sum of qualifying per-position
depths divided by all 658,880,477 inclusion-region bases,
including positions with zero coverage.

Coverage breadth is the fraction of those included bases with
at least one qualifying read.

Historical realigned BAMs, not the separately available
damage-rescaled BAMs, were used for this corrected calculation.

The inclusion BED and original production BAMs remain in the
external GenErode analysis directory.

## Corrected depth results

Population  N    Median depth    Median breadth
ACan        24   1.5589x         63.63%
ACat        41   0.4223x         29.67%
ATum        36   0.1075x          9.39%
CBur        64   1.7393x         68.81%
CCat        63   1.6493x         63.59%
CTum        50   0.1111x          9.89%

Across all 278 fish:
- 47 have mean depth below 0.1x.
- 134 have mean depth below 0.5x.
- Tumindao has especially low coverage in both time periods.
- No samples were excluded based on these exploratory thresholds.

These are QC descriptions, not final sample inclusion decisions.

## Historical DNA damage

mapDamage 2.2.1 reports were generated for all 101 historical fish.

Exploratory terminal-frequency summaries showed:
- 5-prime C-to-T enrichment at position 2 in all 101 fish
  relative to the mean frequency across positions 10-15.
- 3-prime G-to-A enrichment at positions 1 and 2 in all 101 fish
  relative to the same internal-position comparison.

These patterns are compatible with DNA damage but do not,
by themselves, establish sample authenticity or justify exclusion.

The complete per-sample mapDamage reports remain in the original
pipeline results directory. The exploratory aggregation command
must be captured in a tracked script before publication use.

## AMBER

All 278 expected AMBER TXT reports and PDFs were present.
All TXT reports passed sample-ID and numeric-depth validation.

AMBER average window depth and corrected inclusion-region mean
depth are different measurements and should not be substituted
for one another.

## Repository files

- nf_trim_generode_qc_master_278.tsv:
  Corrected depth, breadth, original masked-region depth,
  AMBER depth, and descriptive review flags.
- inclusion_depth_manifest.tsv:
  Ordered sample and realigned-BAM input paths.
- depth_inclusion/:
  Individual corrected depth reports for all 278 fish.

Execution scripts are in:
scripts/qc/nf_trim_generode/

The original corrected-depth outputs and scripts remain in:
~/och_generode_recovery/

The original production BAMs, AMBER reports, mapDamage reports,
reference BEDs, and Nextflow cache remain in:
 /archive/carpenterlab/pire/pire_ostorhinchus_chrysopomus_lcwgs/GenErode_Och_GCA_049176735.1/

## Interpretation and remaining decisions

Computational output completeness is verified, but biological
sample suitability is not established for every downstream test.

Before finalizing ANGSD datasets:
- Evaluate low-depth samples and coverage-related bias.
- Review contamination and other mapping-quality indicators.
- Define and document final sample inclusion criteria.
- Preserve all excluded samples in the provenance record.
- Capture the QC aggregation and validation commands as scripts.
- Reconcile launcher configuration with the successful recovery.

Do not delete or modify original production outputs or the
Nextflow work cache during repository restructuring.
