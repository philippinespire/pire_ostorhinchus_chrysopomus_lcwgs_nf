# Full 278-individual ANGSD workflow

## Status

DEVELOPMENT ONLY — DO NOT EXECUTE.

This directory contains a species-specific copy of the pinned
nf-angsd-selection pipeline.

Source revision:
7875891fc158ef55b35007fb298c2f2cd6ee600e

The official upstream checkout and successful Retry 3 pilot must
remain unchanged.

## Intended input scope

- 278 individuals across six populations
- 101 historical and 177 contemporary individuals
- All 235,263 reference sequences
- Reference assembly GCA_049176735.1
- Existing validated genome-wide repeat-masked site file

## Required changes before execution

1. Replace individual-contig task scheduling with scalable
   region batching while retaining the full reference scope.
2. Evaluate direct reuse of the indexed three-column ANGSD
   interval mask instead of expanding all eligible positions.
3. Define defensible site and depth filters for populations
   with substantially different sequencing coverage.
4. Preserve all populations for appropriate genome-wide analyses.
5. Restrict direct historical-versus-contemporary locality
   comparisons to biologically matched sampling regions.
6. Finalize resources and production Nextflow parameters.

No production launcher is provided at this stage.

Do not submit this workflow until the modifications have been
implemented and technically validated.

## Site indexing implementation

The species-specific INDEX_BED_SITES process now accepts the
existing three-column ANGSD interval file and its `.bin` and
`.idx` files as a single input tuple.

The indexed interval files are copied to the process's
expected output names. This avoids expanding approximately
658.9 million eligible bases into individual-position records.

The file named `all_sites.pos` now contains three-column
intervals, not a two-column list of individual positions.

**Validation status:** Implementation complete; technical
equivalence and compatibility with downstream modules have
not yet been established. Do not submit production runs.
