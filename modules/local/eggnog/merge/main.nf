// Merge the per-chunk DIAMOND outputs into one seed_orthologs and one hits table.
// Comment lines ('#') are dropped; emapper skips them when reading anyway.
process EGGNOG_MERGE {
    tag "${prefix}"
    cpus   1
    memory '2 GB'

    input:
    path seeds, stageAs: 'seeds/*'
    path hits,  stageAs: 'hits/*'
    val prefix

    output:
    path "${prefix}.emapper.seed_orthologs", emit: seed_orthologs
    path "${prefix}.emapper.hits",           emit: hits

    script:
    """
    grep -hv '^#' seeds/* > '${prefix}.emapper.seed_orthologs'
    grep -hv '^#' hits/*  > '${prefix}.emapper.hits' || true
    """
    stub:
    """
    touch ${prefix}.emapper.seed_orthologs ${prefix}.emapper.hits
    """
}
