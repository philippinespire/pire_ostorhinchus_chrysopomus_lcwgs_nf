# Analysis pipeline

This document describes the analysis pipeline and verified processing status as of 2026-12-02. Stage 1 (`nf-trim-generode`) completed successfully under SLURM job `8182442`, using Nextflow 23.10.1 and the pinned upstream workflow commit `7875891fc158ef55b35007fb298c2f2cd6ee600e`. The successful recovery used a separate launcher; the tracked launcher must be reconciled before reuse. Processing outputs and principal computational QC checks have been validated. Final sample inclusion decisions, comprehensive biological QC, and later analysis stages remain pending. See `../results/mapping_qc/nf_trim_generode/README.md` for verified outputs, QC methods, findings, and limitations.

## 1. Read processing and mapping

Stage 1 processed the retained sequencing inputs representing 278 biological fish (101 historical and 177 contemporary), using the *O. chrysopomus* reference assembly `GCA_049176735.1`. Its outputs include 278 realigned BAM/index pairs and 101 historical damage-rescaled BAM/index pairs. All 379 BAMs passed Samtools quickcheck and index-accessibility validation. These checks establish file integrity, not final biological suitability for downstream analyses.

## 2. BAM quality control

Corrected inclusion-region sequencing depth and coverage breadth have been calculated and validated for all 278 fish. The correction was necessary because the original pipeline BAM_QC depth calculation used the combined masked-region BED rather than the retained inclusion-region BED. AMBER reports were validated for all 278 fish, and mapDamage report sets were verified for all 101 historical fish. Exploratory depth flags identify 47 fish below 0.1x and 134 fish below 0.5x. These are not exclusion decisions. Mapping quality, contamination, damage-related effects, and suitability for particular ANGSD analyses require additional evaluation before finalizing sample inclusion criteria and BAM manifests. Detailed results are documented in `../results/mapping_qc/nf_trim_generode/README.md`.

## 3. ANGSD

ANGSD is planned because genotype likelihoods retain uncertainty in low-coverage data better than hard genotype calls. Separate configurations are planned for all retained samples and the matched temporal subset. Parameters should specify the genotype-likelihood model, base and mapping quality thresholds, BAQ settings, depth limits, missing-data requirements, minor-allele filters, and reference/ancestral-state treatment.

## 4. Downstream analysis

Planned analyses include population structure, relatedness, diversity, differentiation, and temporal selection. The matched temporal comparison is the primary dataset for testing change through time. Selection candidates should be evaluated against neutral expectations that account for drift, structure, sample size, genotype uncertainty, and linkage, and should be checked for associations with coverage, mappability, or historical-DNA damage.

## Provenance

Each stage should record the exact command, software or container version, reference assembly identifier and checksum, configuration file, input manifest, output location, date, and responsible analyst.
