// Identify loci passing minind_frac and maxdepth_mult per population/era subset
// Step 1: Calculate parameters once per pop/era
process CALC_POP_THRESHOLDS {
    tag "${pop}_${era}"

    input:
    tuple val(pop), val(era), path(bamlist)

    output:
    tuple val(pop), val(era), path(bamlist), env(min_ind), env(max_depth), emit: thresholds

    script:
    """
    # 1. Total target length from ANGSD-style BED file (1-based start and end).
    target_bp=\$(awk 'BEGIN{s=0} {s += \$3 - \$2 + 1} END{print s}' ${params.bed_file})

    total_bases=0
    while read -r bam; do
        n_reads=\$(samtools idxstats "\$bam" | awk '{s+=\$3} END{print s}')
        read_len=\$(samtools view "\$bam" | head -n 1000 | awk 'NR>0 {s+=length(\$10); c++} END{if(c>0) print int(s/c); else print 100}')
        total_bases=\$(awk -v tb="\$total_bases" -v nr="\$n_reads" -v rl="\$read_len" 'BEGIN{print tb + (nr * rl)}')
    done < ${bamlist}

    n_ind=\$(wc -l < ${bamlist})
    min_ind=\$(awk -v n="\$n_ind" -v f="${params.min_ind_frac}" 'BEGIN{print int(n * f + 0.999)}')

    mean_combined_depth=\$(awk -v tb="\$total_bases" -v tbp="\$target_bp" 'BEGIN{print tb / tbp}')
    max_depth=\$(awk -v md="\$mean_combined_depth" -v m="${params.max_depth_mult}" 'BEGIN{print int(md * m + 0.999)}')

    # Validate calculated thresholds before passing them downstream.
    if [ "\$min_ind" -lt 1 ] || [ "\$min_ind" -gt "\$n_ind" ]; then
        echo "ERROR: Invalid min_ind threshold: \$min_ind" >&2
        exit 1
    fi

    if [ "\$max_depth" -lt 1 ]; then
        echo "ERROR: Invalid max_depth threshold: \$max_depth" >&2
        exit 1
    fi

    # Required for Nextflow env(min_ind) and env(max_depth).
    export min_ind max_depth

    """
}

// Step 2: Parallel ANGSD pass per genomic batch
process QC_POP_SITES_CONTIG {
    tag "${pop}_${era}:${batch_id}"

    input:
    tuple val(pop), val(era), path(bamlist), val(min_ind), val(max_depth), val(batch_id), path(batch_regions)
    tuple path(ref), path(ref_fai)
    tuple path(sites_pos), path(sites_bin), path(sites_idx) // Accepts bundled files

    output:
    tuple val(pop), val(era), path("${pop}_${era}_${batch_id}.pos"), emit: contig_pos

    script:
    """
    angsd -bam ${bamlist} \
        -ref "$ref" \
        -rf ${batch_regions} \
        -GL 1 -doMajorMinor 4 -doMaf 1 \
        -doCounts 1 \
        -minMapQ 25 -minQ 30 \
        -minInd ${min_ind} \
        -setMaxDepth ${max_depth} \
        -sites ${sites_pos} \
        -out ${pop}_${era}_${batch_id}_qc \
        -P ${task.cpus}

    zcat ${pop}_${era}_${batch_id}_qc.mafs.gz | awk 'NR>1 {print \$1"\t"\$2}' > ${pop}_${era}_${batch_id}.pos
    """
}

// Step 3: Combine batch files into one per-population position file
process GATHER_POP_SITES {
    tag "${pop}_${era}"

    input:
    tuple val(pop), val(era), path(pos_files)

    output:
    tuple val(pop), val(era), path("${pop}_${era}.passing.pos"), emit: passing_pos

    script:
    """
    # 1. Force C locale for fast byte-level sorting (5-10x speedup)
    export LC_ALL=C

    # 2. Full numeric sort; batch output order is not assumed
    sort -k1,1 -k2,2n -u \
        -S ${task.memory ? "${task.memory.toGiga()}G" : "2G"} \
        --parallel=${task.cpus ?: 1} \
        ${pos_files} > ${pop}_${era}.passing.pos
    """
}


// Index population-specific callable positions.
// Preserve both region and era for keyed downstream joins.
process INDEX_POP_SITES {
    tag "${pop}_${era}"

    input:
    tuple val(pop), val(era), path(passing_pos)

    output:
    tuple val(pop), val(era),
          path("${pop}_${era}.callable.pos"),
          path("${pop}_${era}.callable.pos.bin"),
          path("${pop}_${era}.callable.pos.idx"),
          emit: indexed

    script:
    """
    set -euo pipefail

    if [ ! -s "${passing_pos}" ]; then
        echo "ERROR: Empty population site list: ${pop}_${era}" >&2
        exit 1
    fi

    cp -- "${passing_pos}" "${pop}_${era}.callable.pos"

    angsd sites index "${pop}_${era}.callable.pos"

    test -s "${pop}_${era}.callable.pos.bin"
    test -s "${pop}_${era}.callable.pos.idx"
    """
}

// Intersect passing sites across both historical and modern population/era subsets (Venn Diagram Overlap)
process INTERSECT_POP_SITES {
    tag "Loci Intersection Across Populations"
    //publishDir "${params.outdir}/sites", mode: 'copy'

    input:
    path pos_files // Collect of all passing.pos files

    output:
    path "pop_intersect.pos"    , emit: pos
    path "pop_intersect.pos.bin", emit: bin
    path "pop_intersect.pos.idx", emit: idx

    script:
    """
    num_files=\$(ls -1 ${pos_files} | wc -l)

    # Retain ONLY loci that pass QC filters in EVERY historical and modern subset
    sort -m -k1,1 -k2,2n ${pos_files} | uniq -c | awk -v n="\$num_files" '\$1 == n {print \$2"\t"\$3}' > pop_intersect.pos

    angsd sites index pop_intersect.pos
    """
}


// Shared callable positions for a matched historical-modern region.
// This does not require unrelated populations to pass at the same site.
process INTERSECT_TEMPORAL_SITES {
    tag "Temporal sites: ${region}"

    input:
    tuple val(region), path(hist_pos), path(mod_pos)

    output:
    tuple val(region),
          path("${region}.temporal_shared.pos"),
          path("${region}.temporal_shared.pos.bin"),
          path("${region}.temporal_shared.pos.idx"),
          emit: shared

    script:
    """
    set -euo pipefail
    export LC_ALL=C

    sort -k1,1 -k2,2n -u ${hist_pos} > historical.sorted.pos
    sort -k1,1 -k2,2n -u ${mod_pos} > modern.sorted.pos

    sort -m -k1,1 -k2,2n \
        historical.sorted.pos modern.sorted.pos \
        | uniq -d > ${region}.temporal_shared.pos

    if [ ! -s ${region}.temporal_shared.pos ]; then
        echo "ERROR: No shared callable sites for ${region}" >&2
        exit 1
    fi

    angsd sites index ${region}.temporal_shared.pos
    """
}

// Final Population Execution using population-specific indexed sites
// run ANGSD on each population and era combination
process ANGSD_GL_POP {
    tag { "${pop}_${era}" }
    publishDir "${params.outdir}/large_data/saf",  mode: 'copy', pattern: "*.saf*"
    publishDir "${params.outdir}/large_data/mafs", mode: 'copy', pattern: "*.mafs.gz"

    input:
    tuple val(pop), val(era), path(bamlist), path(pop_sites), path(pop_sites_bin), path(pop_sites_idx)
    tuple path(ref), path(ref_fai)

    output:
    tuple val(pop), val(era), path("${pop}_${era}.saf.gz"), path("${pop}_${era}.saf.idx"), path("${pop}_${era}.saf.pos.gz"), emit: saf_files
    path "${pop}_${era}.mafs.gz", emit: mafs

    script:
    """
    angsd -bam ${bamlist} \
        -doSaf 1 \
        -GL 1 \
        -doMajorMinor 4 \
        -doMaf 1 \
        -minMapQ 25 -minQ 30 \
        -doCounts 1 -doDepth 1 -dumpCounts 1 \
        -uniqueOnly 1 -remove_bads 1 \
        -P ${task.cpus} \
        -ref "$ref" \
        -anc "$ref" \
        -sites ${pop_sites} \
        -out ${pop}_${era} \
        -noTrans 1
    """
}
