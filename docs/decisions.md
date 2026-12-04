# Analysis decision log

Use this file to record decisions that affect reproducibility or biological interpretation. Add entries chronologically and do not silently rewrite earlier decisions.

## Entry template

### YYYY-MM-DD — Short decision title

- **Decision:** What was selected, changed, or excluded.
- **Rationale:** Scientific or technical justification.
- **Evidence:** Relevant QC report, exploratory result, or reference.
- **Affected files:** Configurations, manifests, scripts, or results that changed.
- **Analyst:** Name or initials.

### 2026-12-02 — Prepare initial ANGSD pilot

- **Decision:** Prepare a two-individual ANGSD technical pilot
  using OchACan007 and OchCCat037 over the first 100,000 bases
  of reference contig JBMBXP010000001.1.
- **Purpose:** Validate BAM reading, reference compatibility,
  indexed inclusion-sites filtering, and ANGSD execution.
- **Software:** ANGSD 0.940-dirty (HTSlib 1.21), using the
  existing production Conda environment.
- **Parameters:** `-GL 2`, `-minMapQ 25`, `-minQ 30`,
  `-remove_bads 1`, `-doMajorMinor 1`, `-doMaf 1`,
  `-doCounts 1`, and two threads.
- **Inputs:** Two final realigned BAMs, the reference FASTA,
  and the indexed GenErode inclusion-sites file.
- **Outputs:** New repository under
  `results/angsd/pilot_two_samples_<SLURM_JOB_ID>/`.
- **Interpretation:** Technical validation only. These samples
  are not a matched temporal comparison. No biological inclusion
  criteria or final ANGSD methods have been approved.
- **Status:** Script prepared and syntax-checked; not submitted.
- **Affected files:**
  `workflows/03_angsd/all_samples/run_pilot_two_samples.sbatch`,
  `.gitignore`, and `docs/decisions.md`.
- **Analyst:** `tburris`

### 2026-12-02 — Create validated 278-sample ANGSD BAM manifest

- **Decision:** Populate `manifests/bam_list_all.txt` with the
  278 final realigned BAM paths from the validated inclusion-depth
  manifest, preserving sample order.
- **Rationale:** Establish a reproducible BAM input list for downstream
  ANGSD analyses while retaining production files in their original
  locations.
- **Evidence:** Verified 278 unique samples, 278 nonempty BAM files,
  278 nonempty BAM indexes, no malformed records, and complete agreement
  between the QC manifest and production BAM directory.
- **Affected files:** `manifests/bam_list_all.txt`.
- **Dependency:** BAM paths currently reference the original GenErode
  production directory. The manifest must be updated and revalidated
  if production data are relocated.
- **Interpretation:** This confirms input-file availability, not
  biological sample suitability. No samples were excluded.
- **Analyst:** `tburris`

### 2026-12-02 — Preserve final GenErode QC validation artifacts

- **Decision:** Preserve the historical trim-length record (98 bp)
  and final BAM validation scripts in the new species repository.
  Retain production BAMs, reference files, and Nextflow caches
  in their original locations.
- **Rationale:** Consolidate reproducibility materials without
  disrupting existing production paths or restructuring the repository.
- **Evidence:** Verified historical trim-length file; identical
  recovery launchers; identical QC master data for all 278
  individuals after whitespace normalization; final QC report.
- **Affected files:**
  - `results/mapping_qc/nf_trim_generode/historical_trimlength.txt`
  - `scripts/qc/nf_trim_generode/validate_bams_v2.sbatch`
  - `scripts/qc/nf_trim_generode/validate_bam_indexes.sbatch`
- **Limitation:** The original exploratory mapDamage aggregation
  script was not located in the directories or saved Bash history
  searched. The underlying per-sample reports remain available.
- **Analyst:** `tburris`

### 2026-11-10 — OchACan008 LH00328 historical PASS1 mapping resources increased

- **Decision:** Request 16 CPUs and 96 GB for `BWA_MERGED_PASS1` on `OchACan008_Ex1-8A-lcwgs-1_RG-OchACan008-LH00328-276-22KKJLLT3-L2-8A-B1`. Other merged PASS1 mappings retain four CPUs and 32 GB on the first attempt, with 64 GB on retry.
- **Rationale:** The historical LH00328 library was unusually slow with `bwa aln`. Limiting the override to its exact ID preserves the resource settings used by other mappings.
- **Evidence:** Commit [`d5aff28`](https://github.com/philippinespire/pire_ostorhinchus_chrysopomus_lcwgs_nf/commit/d5aff2868a3ac492b6cd6e2bd1f65da030519131) adds the exact `sample_id` selector to the Stage 1 configuration.
- **Affected files:** `config/nf-trim-generode/nextflow.config`.
- **Analyst:** `tburris`

### 2026-10-01 — Species identity investigation documented without assigning species

- **Decision:** Document `ATum005`, `ATum016`, `ATum017`, and `ATum031` as samples for species-identity follow-up. Do not identify them as *O. sealei* from ancestry clusters or treat the K=3 pattern as a verified third biological group.
- **Rationale:** Museum adult/juvenile labels cannot yet be linked to individual ATum IDs. The preliminary COI/16S comparison has not established a diagnostic marker, and the ancestry and mitochondrial figures are not independently reproducible from inputs and scripts in this repository.
- **Evidence:** `results/species_identity/README.md` and its two supplied figures record the observations, missing provenance, and interpretation limits. Commit `626fe22` added those three files; it did not run a new analysis.
- **Affected files:** `results/species_identity/README.md`, `results/species_identity/figures/atum_ancestry_k2_k3.png`, `results/species_identity/figures/coi_cross_label_413bp.png`, and `docs/decisions.md`.
- **Analyst:** `tburris`

### 2026-09-30 — Current workflow status and working rules documented

- **Decision:** Replace outdated placeholder descriptions with the tracked Stage 1 configuration and sample counts. Describe Stage 1 as configured and submitted, without claiming that the full workflow completed. Add repository instructions for traceable analysis, output verification, and cautious biological interpretation.
- **Rationale:** A submitted Nextflow run and successful child tasks do not establish an analysis-ready data set. The documentation must distinguish configured inputs, tracked decisions, and verified final outputs.
- **Evidence:** Commits `6cec804` and `0b905b2` added `AGENTS.md` and revised the repository, configuration, metadata, manifest, workflow, log, report, and result READMEs. The tracked sample sheet and manifest contain 529 sequencing occurrences representing 278 fish; the post-QC BAM lists and ANGSD configurations remain placeholders.
- **Affected files:** `AGENTS.md`, `README.md`, `docs/pipeline.md`, the updated directory READMEs, `config/nf-trim-generode/README.md`, and `docs/decisions.md`.
- **Analyst:** `tburris`

### 2026-09-29 — Cache-compatible paths retained after repository move

- **Decision:** Keep the physical repository under `/archive/carpenterlab/pire/pire_ostorhinchus_chrysopomus_lcwgs_nf` while using the `/home/tburris/pire_ostorhinchus_chrysopomus_lcwgs_nf` compatibility alias for the launcher's project and cache-sensitive input paths. Check that the alias resolves to the physical repository before running Nextflow.
- **Rationale:** Changing the path strings used by the production session could prevent completed tasks from being reused on resume. The alias preserves those strings after the repository move.
- **Evidence:** Commit `2de7e72` changed repository paths to `/archive`; commit `66bb412` restored the alias in `config/nf-trim-generode/params.yaml` and added a `readlink -f` check in the launcher. `config/paths.yaml` names the physical path and is not read directly by the launcher. These commits establish configuration intent; they do not by themselves verify cache reuse in a later run.
- **Affected files:** `config/paths.yaml`, `config/nf-trim-generode/params.yaml`, `workflows/01_nf_trim_generode/run_nf_trim_generode.sbatch`, and `docs/decisions.md`.
- **Analyst:** `tburris`

### 2026-09-29 — BAM_QC assigned the pipeline Conda environment

- **Decision:** Override `BAM_QC` to disable its upstream container and use `${projectDir}/environment.yml`, with two CPUs and 8 GB of memory.
- **Rationale:** The upstream Samtools container lacks `ps`, which Nextflow's task wrapper requires before the BAM_QC command starts. The pipeline Conda environment provides Samtools without that container launch.
- **Evidence:** Commit `2de7e72` adds the `BAM_QC` override and records the container-wrapper failure in `config/nf-trim-generode/nextflow.config`. An earlier trace (`reports/nf_trim_generode/trace-6792076.txt` on Wahab) recorded one historical `BAM_QC` failure with exit code 1. The commit does not establish that BAM_QC later completed; check a subsequent task exit code, log, and QC output before reporting success.
- **Affected files:** `config/nf-trim-generode/nextflow.config` and `docs/decisions.md`.
- **Analyst:** `tburris`

### 2026-09-08 — Nextflow driver isolated from memory-starved nodes

- **Decision:** Exclude nodes `d1-w6420a-11` and `d6-w6420b-05` from the Nextflow driver allocation and request `--exclusive=user` for the driver.
- **Rationale:** Process-level `clusterOptions` protect child tasks but do not affect the outer SLURM job running Nextflow. Protecting the driver is necessary because it maintains workflow state, polls SLURM, and records completed tasks in the cache.
- **Evidence:** Driver job `6778032` was assigned to `d6-w6420b-05` and failed after `09:02:55`. The Java runtime could not allocate 16 KiB of native memory and could not start `squeue`, both reporting `errno=12` (`Cannot allocate memory`). The driver used approximately 1.6 GB RSS, indicating node-wide memory exhaustion rather than excessive driver usage. `PREP_REFERENCE_REPEAT` job `6778033` completed successfully before the driver failed. Thirty-six BWA jobs remained active without a driver and were no longer active before recovery.
- **Recovery:** Preserve the existing Nextflow work directory and cache, then resume production session `7e4b1069-96a8-4680-8bc9-3bab72e898c1`. Completed tasks, including `PREP_REFERENCE_REPEAT`, remain eligible for cache reuse; interrupted BWA tasks will restart.
- **Affected files:** `workflows/01_nf_trim_generode/run_nf_trim_generode.sbatch` and `docs/decisions.md`.
- **Analyst:** `tburris`

### 2026-09-08 — Reference preparation switched from module ANGSD to Conda ANGSD

- **Decision:** Override `PREP_REFERENCE_REPEAT` to disable its upstream `angsd/0.940` module directive and use the pipeline's existing Conda environment. Retain one CPU, increase the recorded memory request from 4 GB to 32 GB, and use user-level node isolation.
- **Rationale:** Wahab's `angsd/0.940` module requires `container_env/0.1` and exposes ANGSD through `crun angsd`, while the upstream process directly executes `angsd`. The pipeline Conda environment already provides a directly executable ANGSD 0.940 and therefore requires no process-script modification.
- **Evidence:** Child job `6777776`, `PREP_REFERENCE_REPEAT`, failed after three seconds with exit code `1` before its command executed because Lmod could not load `angsd/0.940`. The cached pipeline environment contains a functional ANGSD `0.940-dirty` executable. The Wahab module loads only after `container_env/0.1`, provides `crun angsd` version 0.941, and does not place a direct `angsd` command on `PATH`.
- **Recovery:** Resume production session `7e4b1069-96a8-4680-8bc9-3bab72e898c1`. RepeatModeler, RepeatMasker, and all other successful tasks should be reused from cache. `PREP_REFERENCE_REPEAT` and the canceled BWA tasks will rerun.
- **Affected files:** `config/nf-trim-generode/nextflow.config` and `docs/decisions.md`.
- **Analyst:** `tburris`

### 2026-09-06 — RepeatMasker isolated after TRF memory failure

- **Decision:** Exclude nodes `d1-w6420a-11` and `d6-w6420b-05` from every workflow process. Override `REPEAT_MASKER` to retain four CPUs, request 32 GB initially, use `--exclusive=user`, and retry once with 64 GB for memory-related exit codes.
- **Rationale:** Wahab schedules the main partition by CPU cores rather than memory. RepeatMasker therefore received an 8 GB request without a corresponding physical-memory reservation and was placed on a severely memory-pressured node.
- **Evidence:** Child job `6776793` ran `REPEAT_MASKER` on `d6-w6420b-05` and failed after 54 minutes with exit code `12`. Its TRF subprocess reported `Cannot allocate memory`. The job reached approximately batch 1,349 of 17,414, recorded 7,412,876 KB maximum RSS, and the node subsequently reported only 5,783 MB free with `AllocMem=0`. Nextflow canceled 36 other tasks. RepeatModeler job `6771488` completed successfully after 44:22:15 and remains cacheable.
- **Recovery:** Resume production session `7e4b1069-96a8-4680-8bc9-3bab72e898c1`. RepeatModeler and the 44 successfully completed child jobs should be reused from cache. RepeatMasker will restart on a user-isolated node.
- **Affected files:** `config/nf-trim-generode/nextflow.config` and `docs/decisions.md`.
- **Analyst:** `tburris`

### 2026-09-04 — BWA tasks isolated from shared-node memory pressure

- **Decision:** Run all `BWA.*` processes with SLURM option `--exclusive=user` and exclude nodes `d1-w6420a-11` and `d6-w6420b-05`. Retain four CPUs, the 32/64 GB memory-scaled requests, and one automatic retry.
- **Rationale:** Wahab's main partition schedules resources by CPU cores rather than memory. User-level node isolation allows this workflow's BWA jobs to share nodes with one another while preventing unrelated users' jobs from consuming untracked memory on those nodes.
- **Evidence:** SLURM reports `SelectTypeParameters=CR_CORE`, unlimited per-node memory defaults, and `AllocMem=0` even on occupied nodes. Node `d6-w6420b-05` had only 8,490 MB free while 21 cores were allocated and hosted both earlier long-running BWA allocation failures. Node `d1-w6420a-11` produced repeated one-second signal-53 failures without creating process logs. SLURM 25.11.7 accepted a test-only `--exclusive=user` request with both nodes excluded.
- **Recovery:** Resume the established production Nextflow session so successful tasks remain cached. Remaining BWA tasks will use user-isolated nodes and avoid the two suspect nodes.
- **Affected files:** `config/nf-trim-generode/nextflow.config` and `docs/decisions.md`.
- **Analyst:** `tburris`

### 2026-09-04 — Production Nextflow resume session made explicit

- **Decision:** Allow the launcher to accept an explicit Nextflow resume target through `OCH_RESUME_TARGET`. Resume the current production analysis from session `7e4b1069-96a8-4680-8bc9-3bab72e898c1`.
- **Rationale:** A bare `-resume` selects the latest Nextflow session. The configuration preview created a newer session, causing the subsequent launcher to resume the preview rather than the production workflow.
- **Evidence:** Jobs `6744733` and `6748756` share production session `7e4b1069-96a8-4680-8bc9-3bab72e898c1`, which contains 1,247 reusable tasks. Preview run `prickly_mccarthy` created session `6517bcbb-75b6-472a-932c-0d4a83ef4a5b`. Job `6765768` resumed that preview session, reported zero cached tasks, and unnecessarily reran FASTP before child job `6765796` encountered node-memory allocation errors.
- **Recovery:** Submit the launcher with `OCH_RESUME_TARGET=7e4b1069-96a8-4680-8bc9-3bab72e898c1`. This explicitly selects the production cache regardless of later previews.
- **Affected files:** `workflows/01_nf_trim_generode/run_nf_trim_generode.sbatch` and `docs/decisions.md`.
- **Analyst:** `tburris`

### 2026-09-04 — BWA tasks configured for one memory-scaled retry

- **Decision:** Retain four BWA threads and configure each `BWA.*` task for one automatic retry. The first attempt requests 32 GB and the retry requests 64 GB.
- **Rationale:** The resumed workflow failed in `bwa aln` while expanding its alignment-search stack. A retry with additional reserved node memory protects the workflow from a transient or short-lived allocation failure without changing alignment parameters.
- **Evidence:** Driver job `6748756` failed because child job `6748759`, `BWA_MERGED_PASS1` for `OchACat012`, could not allocate 64 MiB in `gap_push`. Diagnostic jobs `6765716` and `6765759` found unlimited process limits, a 64-bit BWA 0.7.17 executable, no visible finite cgroup memory limit, and successful allocation and use of 5 GiB. The short allocation peak was not captured by `sacct`, demonstrating that its sampled `MaxRSS` value cannot exclude transient peaks.
- **Recovery:** Resume from the existing Nextflow work directory. Cached tasks will be reused. A failed BWA task will restart once with 64 GB before Nextflow terminates the workflow.
- **Affected files:** `config/nf-trim-generode/nextflow.config`, `docs/decisions.md`, and `workflows/01_nf_trim_generode/audit_bwa_memory_limits.sbatch`.
- **Analyst:** `tburris`

### 2026-09-03 — BWA task memory increased after initial workflow failure

- **Decision:** Override the upstream memory request for all `BWA.*` processes from 16 GB to 32 GB while retaining four CPUs.
- **Rationale:** The upstream BWA commands pipe output through `samtools sort -m 4G -@ 4`. Because the sort memory limit is per thread and BWA and Samtools require additional memory, the original 16 GB process request was insufficient.
- **Evidence:** Initial Nextflow driver job `6744733` failed after 18:06:23 when child job `6745565`, `BWA_MERGED_PASS1` for `OchACat040`, exited `1`. Its error was `samtools sort: couldn't allocate memory for bam_mem`. Nextflow consequently canceled 100 active tasks, including RepeatModeler job `6744735`. Before termination, 1,247 tasks completed successfully and remain eligible for Nextflow cache reuse.
- **Recovery:** Resume the workflow using the existing work directory and `-resume`. Successfully completed tasks will be reused, while failed or canceled tasks will run again with the corrected BWA memory request.
- **Affected files:** `config/nf-trim-generode/nextflow.config` and `docs/decisions.md`.
- **Analyst:** `tburris`

### 2026-09-03 — Independent FASTQ inputs selected

- **Decision:** Exclude `1st_sequencing_run/fq_raw` and use paired FASTQs from the second, third, and fourth sequencing runs. Exclude the `Undetermined` pairs from runs 2 and 4.
- **Rationale:** Run 1 is an archival duplicate of data also present in run 2, not an independent sequencing run. Retaining it would double-count reads.
- **Evidence:** SLURM audit job `6744487` compared all 184 run-1 R1/R2 pairs byte-for-byte with their matched run-2 pairs: 184 were identical, with 0 different pairs, unmatched pairs, multiple matches, missing mates, or comparison errors.
- **Retained inputs:** 529 paired FASTQ occurrences: run 2 has 196, run 3 has 88, and run 4 has 245. These represent 278 biological fish: 101 historical (`ACan`, `ACat`, and `ATum`) and 177 modern (`CBur`, `CCat`, and `CTum`).
- **Population totals:** `ACan` 24, `ACat` 41, `ATum` 36, `CBur` 64, `CCat` 63, and `CTum` 50.
- **Repeated observations:** Thirty-three fish occur in one independent sequencing run and 245 occur in two. Six fish have an additional independently barcoded run-2 library and therefore have three retained occurrences: `Och-ACat_007`, `Och-ACat_009`, `Och-ACat_015`, `Och-ACat_032`, `Och-ACat_039`, and `Och-ATum_033`.
- **Identity handling:** Pipeline sample IDs contain exactly three underscore-delimited fields. The first field is the biological fish ID, allowing independently mapped library/run occurrences to be merged by biological fish.
- **Affected files:** `manifests/fastq_manifest.tsv`, `metadata/samples_master.csv`, `config/nf-trim-generode/samplesheet.csv`, `data/symlinks/`, and the FASTQ manifest/audit scripts.
- **Analyst:** `tburris`

### 2026-09-03 — nf-trim-generode execution configuration pinned

- **Decision:** Run `nf-trim-generode` from commit `7875891fc158ef55b35007fb298c2f2cd6ee600e` using its `standard` SLURM profile and Nextflow `23.10.1`.
- **Parameters:** Use `bwa aln` for initial historical mapping, mapping-quality threshold `25`, four BWA threads, and fallback trim length `85`. Enable RepeatModeler/RepeatMasker, historical FastQC, historical mapDamage, and historical and modern AMBER.
- **Execution environment:** Use the personal Miniconda installation at `/home/tburris/miniconda3`, a shared Conda environment cache under the versioned analysis directory, and the pipeline’s configured Singularity containers.
- **Storage:** Write Nextflow work files and published results beneath `/archive/carpenterlab/pire/pire_ostorhinchus_chrysopomus_lcwgs/GenErode_Och_GCA_049176735.1/`.
- **Validation:** The exact pipeline Conda environment dry run succeeded. Nextflow configuration resolution and workflow preview both completed with exit status `0`.
- **Affected files:** `config/paths.yaml`, `config/nf-trim-generode/params.yaml`, `config/nf-trim-generode/nextflow.config`, and `workflows/01_nf_trim_generode/run_nf_trim_generode.sbatch`.
- **Analyst:** `tburris`

### 2026-09-02 — Iridian GenBank assembly selected as mapping reference

- **Decision:** Use the complete, unfiltered Iridian GenBank assembly `GCA_049176735.1` (`ASM4917673v1`) as the mapping reference for `nf-trim-generode`. The assembly isolate is `Och-CTum_014`.
- **Rationale:** This versioned assembly was selected by the PI for the current analysis and supersedes the previously used >=20-kb-filtered de novo assembly.
- **Evidence:** The downloaded NCBI package passed its supplied MD5 checks. The genomic FASTA MD5 is `98ffe3d49eeca6d6fe832916fc32c87d`. Direct FASTA validation found 235,263 sequences spanning 1,040,770,694 bp, with lengths from 200 to 90,505,346 bp. The FASTA index and sequence dictionary contain matching sequence names, lengths, and order.
- **Indexing:** Generated with Samtools 1.19.2 and BWA 0.7.17 in SLURM job `6742754`, which completed successfully with exit code `0:0`.
- **Affected files:** `data/reference/GCA_049176735.1/`, `.gitignore`, and `workflows/01_nf_trim_generode/index_reference_GCA_049176735.1.sbatch`.
- **Analyst:** `tburris`

## Decisions still required

- Rules for constructing the matched temporal sample set.
- BAM QC and sample-exclusion thresholds.
- ANGSD filtering and likelihood parameters.
- Population group definitions.
- Temporal-selection method and neutral null model.
- Window size, step size, scaffold eligibility, and multiple-testing procedure.

## 2026-11-28 — Nextflow recovery upgrade

- **Decision:** Upgrade the GenErode production launcher to Nextflow 26.10.0 with the legacy parser (`NXF_SYNTAX_PARSER=v1`).
- **Reason:** Nextflow 23.10.1 prematurely recognized existing task exit-status files during recovery.
- **Recovery:** Driver 8161899 was retired after all 111 active processing jobs finished successfully.
- **Audit:** All 85 premature-completion candidates and 100 additional realignment jobs passed initial completion and output-presence checks. Full output integrity remains under review.
- **Validation:** Nextflow 26.10.0 successfully initialized the pinned workflow in an isolated preview. Production execution and cache reuse remain unverified.
- **Preservation:** Retain the original session UUID, work directory, reference, parameters, samplesheet, and pinned pipeline code.
- **Affected file:** `workflows/01_nf_trim_generode/run_nf_trim_generode.sbatch`

### 2026-12-02 — Final NF-trim-generode recovery and corrected depth QC

- **Decision:** Record the successful completion of the pinned NF-trim-generode production workflow using Nextflow 23.10.1, followed by independent corrected inclusion-region depth QC for all 278 biological fish.
- **Rationale:** The November 28 recovery entry documented an attempted Nextflow 26.10.0 upgrade, not the final successful execution. The final production recovery used a separate Nextflow 23.10.1 launcher. In addition, the original pipeline BAM_QC depth calculation used the combined masked-region BED rather than the unmasked inclusion-region BED intended for downstream genomic analysis.
- **Production evidence:** SLURM driver `8182442` completed with exit code `0:0`. The workflow used upstream commit `7875891fc158ef55b35007fb298c2f2cd6ee600e`, reference `GCA_049176735.1`, and the established production Nextflow session.
- **BAM validation:** All 278 realigned BAM/index pairs and 101 historical rescaled BAM/index pairs were present. All 379 BAMs passed Samtools quickcheck and index-accessibility validation.
- **Reference accounting:** The reference contains 1,040,770,694 bases, comprising 381,890,217 masked bases and 658,880,477 retained inclusion bases. BED partition and sorting validations passed.
- **Corrected depth method:** Use `samtools depth -Q 30 -q 25 -b inclusion_sites.bed` on each realigned BAM. Divide the total qualifying depth by all 658,880,477 included bases, including positions with zero qualifying coverage. Coverage breadth is the proportion of included bases with at least one qualifying read.
- **Corrected depth evidence:** Benchmark job `8250230` passed. Array job `8250338` completed all 278 tasks with exit code `0:0`. All 278 corrected depth reports passed inventory and numeric validation.
- **Coverage findings:** Forty-seven fish have corrected mean depth below 0.1x, and 134 have depth below 0.5x. Both historical and contemporary Tumindao populations show particularly low depth and breadth.
- **Additional QC:** All 278 AMBER text reports and PDFs were present; text reports passed validation. All 101 historical fish had complete sets of 11 mapDamage outputs. Exploratory terminal substitution profiles showed position-2 enrichment of 5-prime C-to-T and positions 1–2 enrichment of 3-prime G-to-A across historical samples.
- **Sample retention:** Retain all 278 fish in the documented dataset pending final sample-level QC and ANGSD inclusion decisions. Low-depth flags are descriptive and are not exclusions.
- **Preservation:** Retain original BAMs, reference files, pipeline outputs, masked-region depth statistics, and Nextflow cache. Do not modify or remove these during documentation or repository restructuring.
- **Reproducibility:** Preserve the successful recovery launcher, depth-calculation scripts, sample manifest, corrected depth reports, and master QC table. The tracked launcher requires reconciliation before another production run.
- **Evidence location:** `results/mapping_qc/nf_trim_generode/README.md`, `results/mapping_qc/nf_trim_generode/nf_trim_generode_qc_master_278.tsv`, and `scripts/qc/nf_trim_generode/`.
- **Affected files:** `docs/pipeline.md`, `docs/decisions.md`, `results/mapping_qc/nf_trim_generode/`, and `scripts/qc/nf_trim_generode/`.
- **Analyst:** `tburris`


### 2026-12-02 — Official PIRE ANGSD technical pilot configuration

- **Decision:** Prepare a technical pilot using the official PIRE `nf-angsd-selection` Nextflow workflow, pinned to commit `7875891fc158ef55b35007fb298c2f2cd6ee600e`.
- **Rationale:** Validate workflow execution and software compatibility on Wahab before attempting broader genomic analyses.
- **Pilot samples:** Eight Catbalogan individuals, comprising four historical and four contemporary samples selected for this technical test.
- **Genomic scope:** One reference contig, with the inclusion-site mask restricted to the first 100 kb. The mask contains 66,347 permitted positions.
- **Inputs:** Existing BAMs and reference files remain at their established locations. No raw data or production outputs are moved or altered.
- **Parameters:** `min_ind_frac=0.70`, `max_depth_mult=10`, `ld_prune=false`, and `run_selection=false`.
- **Execution:** SLURM `main` partition, `testwahab` profile, default 4 CPUs and 16 GB RAM per process. The Conda recipe uses an absolute path.
- **Isolation:** Pilot Nextflow work and result directories are located under the species repository and excluded from Git.
- **Upstream workflow:** No modifications to the pinned PIRE pipeline. The previously prepared standalone ANGSD pilot script is retained but superseded for this test.
- **Important limitation:** The upstream depth-threshold calculation uses genome-wide mapped-read estimates divided by the supplied BED target length. Restricting the BED to a small pilot region can inflate the calculated maximum-depth threshold. Consequently, pilot depth-filter results are not suitable for biological inference.
- **Additional review:** Historical BAM rescaling choices must be reviewed before the full analysis. No permanent sample exclusions or biological filtering decisions are approved by this pilot.
- **Status:** Configuration validated; pilot not yet submitted.
- **Affected files:** `.gitignore`, `config/angsd/nf_angsd_selection_pilot.yaml`, `config/angsd/nf_angsd_selection_pilot.config`, and ANGSD pilot manifests.


### 2026-12-02 — Dedicated ANGSD pilot SLURM launcher

- **Decision:** Create a separate SLURM launcher for the official PIRE `nf-angsd-selection` technical pilot.
- **Pipeline:** Pinned upstream commit `7875891fc158ef55b35007fb298c2f2cd6ee600e`; upstream source unchanged.
- **Driver resources:** SLURM `main` partition, 2 CPUs, 16 GB RAM, exclusive node allocation, and the two previously excluded nodes.
- **Analysis resources:** The species-specific `testwahab` override specifies 4 CPUs and 16 GB RAM by default; process-specific exceptions may apply.
- **Software:** Nextflow 23.10.1 and the user's existing Miniconda installation.
- **Isolation:** Use dedicated ANGSD work, Conda cache, logs, reports, and results paths. Do not reuse the GenErode recovery session or production work cache.
- **Scientific limitation:** The restricted 100 kb pilot is for technical validation only. Its depth-threshold calculation is not representative of the full analysis.
- **Outstanding validation:** Confirm task-level software and module compatibility, including upstream process selectors, before submission.
- **Status:** Launcher created and shell syntax validated; no jobs submitted.
- **Affected files:** `workflows/03_angsd/matched_temporal/run_nf_angsd_selection_pilot.sbatch`, `.gitignore`, and `docs/decisions.md`.


### 2026-12-03 — PIRE ANGSD pilot BAM-list newline correction

- **Issue:** The pinned upstream `COLLECT_BAM_ALL` and `COLLECT_BAM_POP` processes remove the final newline from generated BAM lists using `head -c -1`.
- **Consequence:** Downstream `wc -l` and `while read` commands can undercount individuals or omit the final BAM from depth-threshold calculations.
- **Decision:** Apply a species-specific Nextflow `afterScript` override to restore a missing final newline in generated BAM lists.
- **Upstream preservation:** Keep the official PIRE `nf-angsd-selection` source at commit `7875891fc158ef55b35007fb298c2f2cd6ee600e` unchanged.
- **Validation:** Nextflow 23.10.1 resolves the override. Temporary-file tests passed for lists containing 8, 4, and 4 records. Repeated execution did not duplicate newlines.
- **Remaining validation:** Confirm the correction executes successfully within actual Nextflow tasks. The pilot has not yet been submitted.
- **Scientific limitation:** The restricted pilot's maximum-depth calculation remains unsuitable for biological inference.
- **Affected files:** `config/angsd/nf_angsd_selection_pilot.config` and `docs/decisions.md`.


### 2026-12-03 — ANGSD pilot depth-threshold scaling

- **Issue:** The restricted pilot includes 66,347 permitted bases, whereas the validated full inclusion mask includes 658,880,477 bases.
- **Decision:** Temporarily scale `max_depth_mult` from 10 to 0.001006966 for this technical pilot.
- **Rationale:** The pinned upstream workflow estimates genome-wide mapped bases but divides by the BED target length. Scaling by the target-length ratio approximately preserves the full-mask threshold calculation.
- **Scope:** Technical pilot only. This adjustment must not be carried into full-genome analysis without review.
- **Limitations:** The approximation does not establish biologically valid depth filtering. No scientific inference is approved from pilot results.
- **Upstream preservation:** Official PIRE commit `7875891fc158ef55b35007fb298c2f2cd6ee600e` remains unchanged.
- **Status:** Pilot parameter adjusted; not yet submitted.
- **Affected files:** `config/angsd/nf_angsd_selection_pilot.yaml` and `docs/decisions.md`.


### 2026-12-03 — ANGSD BAM-list correction execution validation

- **Issue:** The original `printf` afterScript introduced a whitespace-only final line because of Groovy newline interpretation.
- **Correction:** Replace the newline append command with `echo >> "$bamlist"` in the species-specific Nextflow configuration.
- **Validation:** Actual Nextflow smoke-test outputs contain 8 total, 4 historical, and 4 modern BAM records. All files end with a newline and contain no blank or whitespace-only records.
- **Test-harness issue:** SLURM job `8266070` exited 1 because its Python assertion checked for a literal backslash-n rather than a newline. Independent validation of all three generated files passed.
- **Upstream preservation:** Official PIRE pipeline commit `7875891fc158ef55b35007fb298c2f2cd6ee600e` remains unchanged.
- **Status:** BAM-list correction validated during actual execution. Original pilot canceled; restart not yet submitted.
- **Affected files:** `config/angsd/nf_angsd_selection_pilot.config` and `docs/decisions.md`.


### 2026-12-03 — Isolated ANGSD technical pilot Retry 2

- **Decision:** Prepare a second eight-sample Catbalogan technical pilot using the official PIRE `nf-angsd-selection` workflow, pinned to `7875891fc158ef55b35007fb298c2f2cd6ee600e`.
- **Reason:** The first pilot, driver job `8265751`, was canceled after the original BAM-list `afterScript` introduced whitespace-only final lines.
- **Correction:** The species-specific configuration now uses `echo >> "$bamlist"`. Actual Nextflow smoke-test outputs contained 8, 4, and 4 valid BAM records with correct final newlines.
- **Smoke-test qualification:** Job `8266070` failed because of an incorrect Python assertion in the test harness; independent checks of all three generated BAM lists passed.
- **Isolation:** Retry 2 uses `work/angsd/nf_angsd_selection_pilot/retry_02` and `results/angsd/nf_angsd_selection_pilot/retry_02`. The launcher explicitly sets `-work-dir` to the retry directory.
- **Preservation:** Retain first-attempt work files, logs, published outputs, and original BAM/reference data. No previous-task resume is requested.
- **Parameters:** Keep the documented technical-pilot settings, including the restricted-region depth multiplier `0.001006966`, with selection and LD pruning disabled.
- **Scientific limitation:** These pilot results are for workflow validation, not biological inference.
- **Status:** Retry 2 configuration and Nextflow preview validated; no retry job submitted yet.
- **Affected files:** `config/angsd/nf_angsd_selection_pilot_retry02.yaml`, `workflows/03_angsd/matched_temporal/run_nf_angsd_selection_pilot_retry02.sbatch`, and `docs/decisions.md`.

## 2026-12-03 — Isolate region-restricted ANGSD technical pilot Retry 3

- **Decision:** Prepare a third isolated technical pilot of the pinned Philippines PIRE `nf-angsd-selection` workflow, retaining its upstream source unchanged at commit `7875891fc158ef55b35007fb298c2f2cd6ee600e`.
- **Reason:** Retry 2 successfully completed BAM collection, population QC, shared-site construction, combined genotype-likelihood analysis, PCAngsd, and plotting. However, the population-specific `ANGSD_GL_POP` SAF tasks scanned thousands of irrelevant reference contigs because the upstream process uses `-sites` without a corresponding `-r` restriction. Retry 2 and its outstanding SAF tasks were intentionally canceled; the termination exit codes do not represent a spontaneous ANGSD failure.
- **Evidence:** The Retry 2 shared callable-site intersection contained 27,615 positions. An isolated smoke test using the official `ANGSD_GL_POP` module and four contemporary Catbalogan individuals completed successfully as SLURM job `8267152` (exit 0). Its recorded ANGSD command included `-r JBMBXP010000001.1:1-100000`. ANGSD analyzed 68,317 sites and retained 27,615 after filtering, completing its calculation in approximately 3 seconds. The `.saf.gz`, `.saf.idx`, `.saf.pos.gz`, and `.mafs.gz` outputs were nonempty; compressed outputs passed gzip integrity checks.
- **Implementation:** Add an exported Bash `angsd` wrapper solely through the species-specific `ANGSD_GL_POP` `beforeScript` configuration. It forwards the original ANGSD options and appends `-r JBMBXP010000001.1:1-100000`. Preserve the previously validated `COLLECT_BAM_ALL|COLLECT_BAM_POP` final-newline correction. Do not modify the official PIRE module.
- **Retry isolation:** Use `retry_03` for the new Nextflow work directory and published results. Retain the original eight-sample Catbalogan manifest, reference, site mask, and Retry 2 analysis parameters. Reuse the existing Retry 2 Conda cache without modifying its environment. Run without `-resume` so Retry 3 creates a fresh execution history.
- **Limitations:** This is a technical pipeline-validation run, not an approved biological analysis. The restricted 100-kb region, eight-individual sample subset, and pilot-specific `max_depth_mult: 0.001006966` are not transferable to the full dataset without separate methodological review. The successful smoke test validates one population SAF task; completion of the full Retry 3 diversity and FST workflow remains unverified.
- **Affected files:** `config/angsd/nf_angsd_selection_pilot_retry03.config`; `config/angsd/nf_angsd_selection_pilot_retry03.yaml`; `workflows/03_angsd/matched_temporal/run_nf_angsd_selection_pilot_retry03.sbatch`; `docs/decisions.md`.
- **Analyst:** TB.

### 2026-12-03 — Retry 3 isolated R plotting dependencies

- **Decision:** Use a species-specific `beforeScript` override of the `Rscript` command for `ANGSD_FST` and `PLOT_PI_DIVERSITY` in the Retry 3 technical pilot. Do not change the Conda environment used by ANGSD or `realSFS`.
- **Rationale:** The original nf-angsd-selection Conda environment provides the required genomics executables but lacks `ggplot2`, `dplyr`, and `boot`. The initial Retry 3 run failed during FST plotting after successfully calculating FST statistics.
- **Environment:** An isolated R 4.5.2 environment was created at `work/angsd/nf_angsd_selection_pilot/r_plotting_env` using `conda create --prefix <environment-path> --override-channels --channel conda-forge r-base=4.5.2 r-tidyverse r-boot`.
- **Validation:** SLURM installation job 8267589 completed successfully. All required R packages loaded. FST plotting smoke-test job 8267956 completed successfully using the official PIRE plotting script and actual Retry 3 FST windows. It generated a valid 3600 × 1500 PNG. Warnings about packages built under R 4.5.3 were nonfatal in this test.
- **Scope:** The override applies only to the Retry 3 technical pilot. It does not modify the official PIRE pipeline, original ANGSD environment, or existing genomic outputs. This pilot is not intended for biological inference.
- **Affected files:** `config/angsd/nf_angsd_selection_pilot_retry03.config`; `docs/decisions.md`.
- **Analyst:** TB.

### 2026-12-03 — Retry 3 controlled Nextflow recovery

- **Decision:** Create a separate Retry 3 SLURM resume launcher that explicitly resumes Nextflow session `bcde3d04-bf10-4c00-9c4e-21917a10b02d` using the original launch/work directory, pilot configuration, parameters, and pinned upstream PIRE revision.
- **Rationale:** Initial Retry 3 SLURM job 8267323 ended after 20 completed, one failed, and two aborted Nextflow tasks. The FST task failed when its R plotting dependencies were missing. The isolated plotting environment and species-specific override were subsequently validated and committed as `609699f`.
- **Recovery safeguard:** Require the original session cache to exist before launching. Keep the original Retry 3 launcher unchanged. Use a distinct SLURM job name and job-specific reports, traces, and logs.
- **Validation required:** Confirm the affected plotting tasks execute successfully, that the intended isolated R executable is invoked, and which previously completed tasks Nextflow reports as `CACHED`. Cache reuse is not guaranteed simply because the session directory exists.
- **Scope:** Eight-individual, 100-kb technical pilot only. No biological conclusions are authorized from this recovery run.
- **Affected files:** `workflows/03_angsd/matched_temporal/run_nf_angsd_selection_pilot_retry03_resume.sbatch`; `docs/decisions.md`.
- **Analyst:** TB.

### 2026-12-03 — Retry 3 technical pilot completed and validated

- **Status:** Complete — technical pipeline execution and published-output integrity verified.
- **Execution:** Controlled Retry 3 Nextflow recovery completed on 2026-12-03. SLURM driver 8268030 exited successfully (0:0). Nextflow 23.10.1 reported 25 successful tasks: 20 CACHED and five newly COMPLETED, with no failed or aborted tasks in the recovery trace.
- **Recovery:** Reused original Nextflow session `bcde3d04-bf10-4c00-9c4e-21917a10b02d`. The isolated R plotting override resolved the previous ANGSD_FST failure without changing the pinned upstream PIRE pipeline or original ANGSD Conda environment.
- **FST validation:** Published global FST statistics, Manhattan PNG, and nonempty FST data/index files. The compressed FST data passed `gzip -t`.
- **Diversity validation:** Published historic and modern SFS and diversity estimates, a pi summary TSV, and the historic-versus-modern diversity PNG. Plotting exited successfully; minor zero-length-arrow warnings were observed.
- **PCAngsd validation:** Published covariance and admixture data, plus PCA and admixture PDF plots. PCAngsd and both downstream plotting processes completed successfully.
- **Output audit:** Required FST, diversity, and PCAngsd outputs verified present and nonempty. Both PNGs passed image-header checks in the preceding audit. The selection-disabled pilot produced an empty `selected_loci.pos`; this does not represent a selection result.
- **Scope and limitations:** Restricted 100-kb region on contig `JBMBXP010000001.1`, with eight Catbalogan individuals (four historical and four contemporary). Pilot-specific depth parameters and the restricted sample/region are not approved for full-dataset inference. Successful technical execution does not establish biologically meaningful estimates for the thesis.
- **Evidence:** `reports/angsd/trace-8268030.txt`, `logs/angsd/och_angsd_r3_resume-8268030.out`, and `results/angsd/nf_angsd_selection_pilot/retry_03/`.
- **Affected files:** `docs/decisions.md`.
- **Analyst:** TB.

### 2026-12-03 — Full-reference ANGSD analysis scope

- **Decision:** Prepare the full ANGSD analysis using all 278 planned individuals (101 historical and 177 contemporary) and all 235,263 sequences in reference assembly GCA_049176735.1. Final sample inclusion remains subject to BAM availability and quality control.
- **Reference scope:** Preserve every reference sequence in the full-analysis contig manifest, without a minimum-length cutoff.
- **Site eligibility:** Use the validated existing repeat-masked site file as the candidate eligibility mask. It contains 658,880,477 eligible bases across 226,536 reference sequences. The remaining 8,727 reference sequences have no eligible intervals in that file; their treatment must be explicit in the downstream analysis.
- **Execution requirement:** Review and address upstream per-contig scheduling and expanded-site indexing before submitting a full-reference run. Including all sequences in the manifest does not establish that the current workflow can process them efficiently.
- **Pilot preservation:** Keep the successful eight-individual, 100-kb Retry 3 configuration and results unchanged.
- **Affected files:** `manifests/angsd_selection_all_reference_contigs.txt`; `docs/decisions.md`.
- **Analyst:** TB.

### 2026-12-03 — Complete six-population ANGSD sample manifest

- **Decision:** Use `manifests/angsd_selection_all_samples.csv` as the complete six-population input inventory for the planned full ANGSD analysis.
- **Sample scope:** 278 unique individuals: 101 historical (ACan=24, ACat=41, ATum=36) and 177 contemporary (CBur=64, CCat=63, CTum=50).
- **Validation:** Every recorded BAM and index was found during manifest construction. All 190 existing matched-site sample records agree with the complete manifest. This step did not repeat BAM-integrity testing.
- **Matched-site preservation:** Retain `manifests/angsd_selection_matched_temporal.csv` as the separate 190-individual Catbalogan/Tumindao dataset. Canmahala Bay and Port Busin are distinct sampling sites and must not be treated as a directly matched temporal locality.
- **Reference scope:** Retain the previously documented full-reference manifest containing all 235,263 sequences from GCA_049176735.1. Final filtering and execution configuration remain separate decisions.
- **Affected files:** `manifests/angsd_selection_all_samples.csv`; `docs/decisions.md`.
- **Analyst:** TB.

### 2026-12-03 — Isolate full ANGSD workflow changes

- **Decision:** Create a species-specific copy of the pinned `nf-angsd-selection` implementation under `workflows/03_angsd/full_278/nf_angsd_selection_species/` for production development.
- **Source revision:** `7875891fc158ef55b35007fb298c2f2cd6ee600e`.
- **Reason:** Full-reference execution requires scalable contig scheduling, site-index handling, and scientifically appropriate population comparisons that cannot be addressed solely with the existing pilot configuration.
- **Current status:** Development scaffold only; not approved for execution. No production filtering thresholds or resources have been finalized.
- **Preservation:** Keep the official upstream checkout, successful Retry 3 workflow, and all previous outputs unchanged.
- **Affected files:** `workflows/03_angsd/full_278/`; `docs/decisions.md`.
- **Analyst:** TB.

### 2026-12-03 — Reuse indexed ANGSD intervals in species workflow

- **Decision:** Modify the isolated species-specific `INDEX_BED_SITES` process to accept an existing three-column ANGSD interval file and its matching `.bin` and `.idx` files.
- **Reason:** Avoid expanding 658,880,477 eligible genomic positions into individual-position text records.
- **Implementation:** The full-analysis workflow stages the interval file and indexes together, preserving the existing output channel names.
- **Validation required:** Test the renamed index files against the original indexed interval file and verify downstream compatibility before production execution.
- **Status:** Development only; not approved for production.
- **Affected files:** `workflows/03_angsd/full_278/nf_angsd_selection_species/main.nf`; `workflows/03_angsd/full_278/nf_angsd_selection_species/modules/angsd_gl.nf`; `workflows/03_angsd/full_278/README.md`; `docs/decisions.md`.
- **Analyst:** TB.

### 2026-12-03 — Validate ANGSD site-index alias

- **Test:** SLURM job `8272184`; ANGSD 0.940-dirty; two contemporary Catbalogan BAMs; reference region `JBMBXP010000001.1:1-100000`.
- **Result:** Original and renamed indexed interval files produced identical decompressed MAF output: 67,436 sites analyzed and 34,150 retained.
- **Conclusion:** Index copying and renaming passed this bounded ANGSD compatibility test.
- **Limitations:** Downstream workflow compatibility, genome-wide behavior, and index freshness remain unverified. ANGSD reported newer timestamps for the original mask and selected BAMs relative to their indexes.
- **Next development:** Implement scalable region batching while preserving all 278 individuals and 235,263 reference sequences.
- **Status:** Species-specific workflow remains development-only; no production execution approved.
- **Affected files:** `docs/decisions.md`.
- **Analyst:** TB.

### 2026-12-03 — Generate full-reference ANGSD region batches

- **Decision:** Implement deterministic genomic-region batching in the isolated species workflow, initially targeting 5,000,000 reference bases per batch.
- **Reference scope:** Preserve all 235,263 sequences and all 1,040,770,694 bases from GCA_049176735.1 without gaps or overlapping regions.
- **Result:** 209 nonoverlapping batches generated and checked against the FASTA index and complete reference manifest.
- **Purpose:** Replace impractical per-contig task scheduling with bounded ANGSD `-rf` region groups.
- **Limitations:** Batch manifests are prepared but Nextflow integration, indexed-region execution, site filtering, and downstream merging remain to be validated.
- **Preservation:** Pinned upstream and successful Retry 3 pilot remain unchanged.
- **Affected files:** `workflows/03_angsd/full_278/nf_angsd_selection_species/scripts/build_region_batches.py`; `workflows/03_angsd/full_278/README.md`; `docs/decisions.md`.
- **Analyst:** TB.

### 2026-12-03 — Prepare genome-wide ANGSD MAF array

- **Completed tests:** Jobs 8272231 and 8273176 both completed with exit code 0 and valid MAF outputs.
- **Decision:** Prepare the other 207 genomic batches as a throttled SLURM array (`2-207,209%3`).
- **Resources:** Four CPUs, 48 GB memory, and 12-hour limit per task.
- **Inputs:** All 278 BAMs, full-reference region partition, reference FASTA, and existing indexed repeat mask.
- **Analysis scope:** Preliminary pooled MAF calculation using `-minInd 1`; not final biological filtering or downstream population-genomic inference.
- **Preservation:** Do not rerun completed batches 1 and 208; preserve the pinned PIRE workflow and Retry 3.
- **Status:** Submission prepared; individual task outcomes require monitoring.
- **Affected files:** `workflows/03_angsd/full_278/run_full278_maf_array.sbatch`, `workflows/03_angsd/full_278/README.md`, and `docs/decisions.md`.
- **Analyst:** TB.

### 2026-12-04 — Integrate genomic batches into Nextflow

- **Output metadata correction:** Updated both `ANGSD_GL_ALL` outputs to emit `batch_id` rather than the obsolete `contigs` identifier. Runtime validation remains pending.

- **Decision:** Adapt the isolated nf-angsd-selection workflow to use 209 validated genomic batches through ANGSD `-rf`.
- **Implementation:** Replace per-contig inputs with batch ID and region-file inputs for population QC and genome-wide genotype likelihoods.
- **Scope:** Retain all 278 individuals, all 235,263 reference sequences, and the full-reference batching manifest.
- **Expected scheduling:** 1,254 population-QC tasks and 209 genome-wide genotype-likelihood tasks.
- **Outstanding:** Validate Nextflow channel interfaces, population threshold propagation, batch output merging, and site-filtering/intersection strategy.
- **Status:** Development only; not approved for full Nextflow execution.
- **Preservation:** Pinned upstream, successful Retry 3 pilot, and validated pooled MAF results remain unchanged.
- **Affected files:** Species-specific main.nf, modules/angsd_gl_pop.nf, modules/angsd_gl.nf, full-analysis draft YAML, README, and docs/decisions.md.
- **Analyst:** TB.

### 2026-12-04 — Correct population input handling

- **Decision:** Use whitespace-free internal region keys while preserving original geographic names in the samplesheet.
- **BAM lists:** Remove newline truncation from both collection processes so the threshold calculation can read every BAM entry.
- **Configuration:** Correct both process selectors to reference `QC_POP_SITES_CONTIG`.
- **Temporal design:** Preserve region-based historical and modern matching; Canmahala Bay and Port Busin remain unmatched across periods.
- **Outstanding:** Validate process execution and establish appropriate population-specific and comparison-specific site filtering.
- **Preservation:** Pinned upstream, successful Retry 3, and all completed genome-wide ANGSD outputs remain unchanged.
- **Status:** Development only.
- **Affected files:** Species-specific main.nf, modules/collect_bam.nf, nextflow.config, workflow README, and docs/decisions.md.
- **Analyst:** TB.

### 2026-12-04 — Preserve population site provenance and threshold exports

- **Decision:** Preserve region and era metadata in the output of `GATHER_POP_SITES`.
- **Threshold handling:** Explicitly export `min_ind` and `max_depth` from `CALC_POP_THRESHOLDS`, with basic range validation.
- **Compatibility:** Adapt the existing site-intersection consumer to receive the keyed site channel without changing its temporary six-way behavior.
- **Scientific limitation:** The six-population intersection and default `min_ind_frac=0.70` remain development settings, not approved final filters.
- **Next development:** Implement independently callable population sites and matched temporal-pair site sets, then validate execution.
- **Status:** Development only; no ANGSD processes executed.
- **Preservation:** Original upstream, Retry 3, and all 209 completed genome-wide technical ANGSD outputs remain unchanged.
- **Affected files:** Species-specific `main.nf`, `modules/angsd_gl_pop.nf`, workflow README, and `docs/decisions.md`.
- **Analyst:** TB.

### 2026-12-04 — Add matched temporal site intersections

- **Decision:** Add a separate Nextflow process to identify sites passing QC in both eras within the same geographic region.
- **Pairing:** Match historical and contemporary sites by region; do not create temporal pairs for locations represented in only one era.
- **Sorting:** Replace merge-only sorting of per-batch population positions with full numeric sorting and deduplication.
- **Validation:** Require nonempty shared temporal site sets and create ANGSD site indexes.
- **Limitation:** Existing downstream consumers still use the legacy six-population intersection; that behavior remains inappropriate for final analyses and must be revised.
- **Thresholds:** Existing development thresholds are unchanged and not biologically approved.
- **Affected files:** Species-specific `main.nf`, `modules/angsd_gl_pop.nf`, workflow README, and `docs/decisions.md`.
- **Preservation:** Pinned upstream, Retry 3, and the 209 completed technical ANGSD batches are unchanged.
- **Analyst:** TB.

### 2026-12-04 — Route population-specific sites to ANGSD GL analyses

- **Decision:** Generate indexed callable-site files independently for each region-era population.
- **Input pairing:** Join population BAM lists and site indexes using both region and era, with unmatched keys treated as errors.
- **Execution:** Route `ANGSD_GL_POP` to its own population-specific callable sites rather than the six-way intersection.
- **Preservation:** Keep all six populations, including unmatched Canmahala Bay and Port Busin.
- **Scientific limitations:** Genome-wide SNP discovery, diversity, and FST downstream filtering remain to be revised. Existing minimum-individual and depth thresholds remain unapproved development settings.
- **Status:** Nextflow development and preview only; no biological analysis executed.
- **Affected files:** Species-specific `main.nf`, `modules/angsd_gl_pop.nf`, workflow README, and `docs/decisions.md`.
- **Preservation:** Pinned upstream, Retry 3, and all 209 completed technical ANGSD batches remain unchanged.
- **Analyst:** TB.

### 2026-12-04 — Route temporal FST through matched sites

- **Decision:** Join historical-modern SAF pairs to their matching region-specific indexed callable-site intersections.
- **Temporal comparisons:** Catbalogan (ACat/CCat) and Tumindao (ATum/CTum).
- **Unmatched populations:** Canmahala Bay and Port Busin remain available for population analyses but are not treated as temporal pairs.
- **Scientific limitation:** The FST site sets are shared callable positions, not yet finalized neutral or LD-filtered loci.
- **Outstanding:** Review neutrality filtering, diversity site sets, genome-wide SNP filtering, and execution behavior.
- **Thresholds:** Existing development thresholds remain unchanged and are not approved for final inference.
- **Affected files:** Species-specific `main.nf`, `modules/angsd_fst.nf`, workflow README, and `docs/decisions.md`.
- **Preservation:** Original pinned upstream, Retry 3, and the 209 completed ANGSD technical batches remain unchanged.
- **Analyst:** TB.

### 2026-12-04 — Route diversity through population-specific callable sites

- **Decision:** Join each population's SAF outputs to its own indexed callable-site set for SFS and diversity calculations.
- **Matching:** Use region and era keys with strict mismatch detection.
- **Scope:** Include all six population-era groups; preserve the existing realSFS, saf2theta, and thetaStat methods.
- **Scientific limitation:** Population callable sites are not yet finalized neutral sites, and differences in callability can bias direct temporal diversity comparisons.
- **Plotting:** Existing historical-modern diversity plots remain provisional until matched-site and comparability checks are completed.
- **Thresholds:** Current development filtering settings remain unchanged and are not approved for final inference.
- **Status:** Development and Nextflow preview only; no population analyses executed.
- **Affected files:** Species-specific `main.nf`, `modules/angsd_diversity.nf`, workflow README, and `docs/decisions.md`.
- **Preservation:** Pinned upstream, Retry 3, and all 209 completed technical ANGSD batches remain unchanged.
- **Analyst:** TB.

### 2026-12-04 — Decouple genome-wide SNP discovery from six-population intersection

- **Decision:** Supply `ANGSD_GL_ALL` with the validated indexed reference-mask site bundle rather than the universal six-population passing-site intersection.
- **Rationale:** SNP discovery across the full sample set should not depend on every population independently passing site QC.
- **Unchanged filters:** Retain existing mapping/base quality, SNP significance, maximum depth, and minimum-individual settings during this structural change.
- **Scientific limitation:** The 70% minimum-individual threshold is not approved for final biological analyses and could be excessively restrictive with low-coverage samples.
- **Outstanding:** The legacy intersection remains in `PREPARE_SITE_SETS`; revise genome-wide SNP/PCAngsd site selection and validate runtime behavior.
- **Affected files:** Species-specific `main.nf`, workflow README, and `docs/decisions.md`.
- **Status:** Development only; no ANGSD execution.
- **Preservation:** Pinned upstream, successful Retry 3, and 209 completed pooled technical ANGSD batches remain unchanged.
- **Analyst:** TB.

### 2026-12-04 — Remove universal intersection from genome-wide SNP site library

- **Decision:** Source genome-wide PCAngsd candidate SNP positions directly from ANGSD SNP discovery, not the six-population intersection.
- **Site representation:** Convert discovered SNP records to sorted, unique two-column chromosome-position lists.
- **Retained behavior:** Preserve optional LD pruning and provisional ACER-based selected-site exclusion.
- **Separation:** Keep population diversity and temporal FST callable-site inputs independent of the genome-wide SNP library.
- **Scientific limitations:** The pooled 70% minInd threshold, LD-pruning implementation, selection-output interpretation, and runtime behavior remain under review.
- **Status:** Development only; no biological analysis executed.
- **Affected files:** Species-specific `main.nf`, `modules/filter_sites.nf`, workflow README, and `docs/decisions.md`.
- **Preservation:** Pinned upstream, Retry 3, and the 209 completed technical ANGSD batches remain unchanged.
- **Analyst:** TB.
