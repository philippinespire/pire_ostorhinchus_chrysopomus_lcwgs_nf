// Genome-wide SNP site sets for PCAngsd/admixture.
// These are SNPs, not all callable genomic positions.
process PREPARE_SITE_SETS {
    tag "Genome-wide SNP Site Library"

    publishDir "${params.outdir}/sites",
        mode: 'copy', pattern: "site_counts.tsv"

    publishDir "${params.outdir}/large_data/sites",
        mode: 'copy', pattern: "*.pos*"

    input:
    path poly_snps
    path pruned_pos
    path chisq_results

    output:
    path "all_snps.pos", emit: all_snps
    path "selected_loci.pos", emit: selected
    path "snps_pruned.pos", emit: snps_pruned
    path "snps_pruned_neutral.pos", emit: snps_pruned_neutral_pos
    path "snps_pruned_neutral.pos.bin", emit: snps_pruned_neutral_bin
    path "snps_pruned_neutral.pos.idx", emit: snps_pruned_neutral_idx
    path "site_counts.tsv", emit: summary

    script:
    """
    set -euo pipefail
    export LC_ALL=C

    # SNP discovery produces chromosome, position and allele columns.
    # Retain only chromosome/position, sorted and unique.
    awk 'NF >= 2 && \$2 ~ /^[0-9]+\$/ && \$2 + 0 > 0 {
        print \$1 "\\t" \$2
    }' ${poly_snps} |
        sort -k1,1 -k2,2n -u > all_snps.pos

    test -s all_snps.pos

    # Restrict LD-pruned SNPs to the discovered SNP set.
    if [ "${params.ld_prune}" = "true" ]; then
        if [ ! -s "${pruned_pos}" ]; then
            echo "ERROR: LD pruning enabled but no sites returned" >&2
            exit 1
        fi

        awk 'NR == FNR {
            snp[\$1 FS \$2] = 1
            next
        }
        ((\$1 FS \$2) in snp) {
            print \$1 "\\t" \$2
        }' all_snps.pos ${pruned_pos} |
            sort -k1,1 -k2,2n -u > snps_pruned.pos
    else
        cp all_snps.pos snps_pruned.pos
    fi

    test -s snps_pruned.pos

    # Preserve the existing provisional ACER FDR selection rule.
    # Its output schema still requires runtime validation.
    if [ -f "${chisq_results}" ] && [ -s "${chisq_results}" ]; then
        awk -v fdr="${params.fdr_cutoff}" '
            NR > 1 &&
            \$NF ~ /^[0-9]+([.][0-9]+)?([eE][-+]?[0-9]+)?\$/ &&
            \$NF + 0 <= fdr {
                print \$1 "\\t" \$2
            }
        ' ${chisq_results} |
            sort -k1,1 -k2,2n -u > selected_loci.pos
    else
        touch selected_loci.pos
    fi

    # Remove provisionally identified selected positions.
    if [ -s selected_loci.pos ]; then
        awk 'NR == FNR {
            selected[\$1 FS \$2] = 1
            next
        }
        !( (\$1 FS \$2) in selected ) {
            print \$1 "\\t" \$2
        }' selected_loci.pos snps_pruned.pos \
            > snps_pruned_neutral.pos
    else
        cp snps_pruned.pos snps_pruned_neutral.pos
    fi

    test -s snps_pruned_neutral.pos

    angsd sites index snps_pruned_neutral.pos

    test -s snps_pruned_neutral.pos.bin
    test -s snps_pruned_neutral.pos.idx

    printf "site_set\\tcount\\n" > site_counts.tsv

    for name in all_snps selected_loci snps_pruned \
                snps_pruned_neutral; do
        printf "%s\\t%s\\n" "\$name" \
            "\$(wc -l < "\${name}.pos")" >> site_counts.tsv
    done
    """
}
