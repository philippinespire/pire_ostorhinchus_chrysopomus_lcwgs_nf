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

## Reference-region batching

The species-specific script `scripts/build_region_batches.py`
partitions the full reference into nonoverlapping ANGSD `-rf`
region files.

Initial target: 5,000,000 reference bases per batch.

The validated GCA_049176735.1 reference produces 209 batches.
All 235,263 sequences and all 1,040,770,694 reference bases
are represented exactly once.

Large reference sequences may be divided across batches.
Smaller sequences are grouped without dropping any sequence.

The batch generator uses reference length, not inferred
coverage or eligible-site density.

This batching implementation has not yet been integrated
into the Nextflow processes. The files are development
inputs only until ANGSD `-rf` execution is validated.

## Genome-wide technical MAF array

`run_full278_maf_array.sbatch` runs ANGSD with the complete
278-individual BAM list and the indexed repeat-masked site file.

The initial complete-reference technical analysis uses 209
nonoverlapping 5-Mb-or-smaller genomic batches. Batches 1
and 208 were completed successfully before array submission.

The remaining 207 tasks use SLURM array indices 2-207,209,
throttled to a maximum of three simultaneous tasks.

Parameters match the successful initial runs, including
`-GL 1`, `-doMajorMinor 4`, `-doMaf 1`, and `-minInd 1`.

This produces pooled MAF technical outputs, not finalized
population-specific diversity, FST, structure, or selection
results. Site-mask filtering still applies.

## Nextflow genomic-batch integration

The species-specific Nextflow workflow now uses the
209 validated genomic batch-region files.

Population QC uses ANGSD `-rf`, with one task per
population/era and genomic batch (6 x 209 = 1,254 tasks).

The genome-wide genotype-likelihood process also uses
ANGSD `-rf`, with 209 expected tasks.

All 278 individuals and all 235,263 reference sequences
remain included.

Development only: the six-population site intersection,
threshold propagation, output merging, and downstream
Nextflow channel compatibility require validation before
full biological execution.

## Nextflow population input handling

The original samplesheet retains natural geographic names.
Within the workflow, spaces in region identifiers are
replaced with underscores for safe filenames.

Historical and modern records from the same region retain
the same internal key for temporal joins.

Both BAM-list collection processes preserve their final
newline so all BAM paths can be read by shell loops.

The Nextflow configuration selectors now reference the
actual `QC_POP_SITES_CONTIG` process name.

These corrections require runtime validation. The
six-population site intersection and population-specific
filtering strategy remain unresolved.

## Population QC site provenance

`GATHER_POP_SITES` now emits the region identifier,
sampling era, and corresponding passing-site file together.

This preserves the metadata needed to construct independent
population site sets and matched temporal comparisons.

`CALC_POP_THRESHOLDS` explicitly exports the calculated
minimum-individual and maximum-depth thresholds.

The current six-population site intersection is temporarily
preserved for workflow compatibility. It is not approved
for the final biological analyses.

The existing 70% minimum-individual threshold remains
unchanged and requires scientific review before production.

## Matched temporal callable sites

`INTERSECT_TEMPORAL_SITES` generates separate indexed
historical-modern shared-site sets for regions with
samples from both periods.

The site lists are explicitly sorted and deduplicated.
This avoids assuming that genomic batch output is already
in the ordering required by `sort -m`.

With the current samplesheet, temporal pairs are expected
only for Catbalogan and Tumindao. Canmahala Bay and
Port Busin are retained in population-level analyses
but are not direct within-region temporal pairs.

The existing six-population intersection remains connected
to the legacy downstream consumers. Those connections
still require revision before production analysis.

No biological filtering thresholds were changed.

## Population-specific SAF and MAF inputs

Each of the six region-era groups now has an independently
indexed population passing-site list.

`INDEX_POP_SITES` preserves region and era identifiers.

`ANGSD_GL_POP` receives a BAM list and the corresponding
site index through a two-key Nextflow join on region and era.

The original six-population intersection remains connected
to the genome-wide SNP discovery branch, and existing
downstream diversity and FST site handling still requires
revision. This is not a completed biological validation.

No filtering thresholds were changed.

## Region-specific temporal FST inputs

The FST process now receives each historical-modern SAF
pair and its corresponding indexed temporal shared-site
set through a join on geographic region.

With the current samplesheet, matched comparisons are
Catbalogan (ACat/CCat) and Tumindao (ATum/CTum).

Canmahala Bay and Port Busin have no matching temporal
sample and are not assigned artificial temporal pairs.

The current FST sites are callable in both periods,
but have not yet undergone final neutrality and LD
filtering. Biological interpretation requires further
filter validation.

The existing six-population intersection remains in
the genome-wide SNP discovery branch. Diversity and
PCAngsd filtering still need review.

No ANGSD analyses were executed by this development change.

## Population-specific diversity and SFS

`ANGSD_DIVERSITY` now receives each population's SAF files
and corresponding independently indexed callable sites.

The join uses region and sampling era as matching keys,
with unmatched population inputs treated as errors.

All six population-era groups remain included.

The existing folded-SFS, saf2theta, and thetaStat commands
are preserved. Their runtime behavior still requires
validation on a controlled subset.

These callable sites have not yet received final
neutrality filtering.

Independent population site sets are useful for
population-level summaries but can introduce unequal
callability into temporal comparisons. Direct comparisons
of historical and contemporary diversity therefore
require additional site harmonization and assessment.

The current diversity plotting process remains connected
for workflow compatibility; its outputs are provisional
until a defensible temporal comparison design is validated.

No biological thresholds have been changed.

## Genome-wide SNP discovery site source

`ANGSD_GL_ALL` now receives the validated indexed
reference-mask site bundle, rather than the intersection
of callable sites across all six populations.

Its existing ANGSD quality filters, SNP significance
threshold, and minimum-individual setting remain unchanged.

The current minimum-individual setting of 70% is a
development default, not an approved final threshold.

`PREPARE_SITE_SETS` still uses the legacy six-population
intersection. Therefore the downstream PCAngsd site library
has not yet been decoupled from that intersection.

Genome-wide genotype-likelihood execution, LD pruning,
site extraction, and PCAngsd still require runtime and
scientific validation.

This change does not reuse or rerun the previously
completed 209 pooled technical MAF batches.

## Genome-wide SNP site library without universal intersection

`PREPARE_SITE_SETS` now receives genome-wide SNP positions
from `ANGSD_EXTRACT_SITES`, without requiring sites to pass
independently across all six populations.

The site library converts ANGSD-discovered SNP records into
sorted, unique chromosome-position pairs, retains LD-pruned
SNPs when pruning is enabled, and provisionally excludes
positions identified by the existing ACER FDR rule.

The obsolete `all_callable` and `callable_neutral` outputs
were removed from this SNP-only process. Diversity remains
connected to its separate population-specific callable sites.

The old `INTERSECT_POP_SITES` module remains available in
the species fork for reference but is no longer invoked.

Pooled minInd, ACER result parsing, LD pruning across genomic
batches, and PCAngsd execution still need validation.

The 70% minimum-individual threshold remains unchanged,
unapproved, and potentially excessively restrictive.

No genome-wide ANGSD, population analysis, or other
biological analysis was executed by this development change.
