// Single annotation over all seed orthologs, from eggnog.db.
process EGGNOG_ANNOTATE {
    tag "${prefix}"
    container "${image}"
    cpus   { params.annot_cpus }
    memory { params.annot_memory }

    input:
    path seeds, stageAs: 'seeds/*'
    path hits,  stageAs: 'hits/*'
    val prefix
    val db
    val image

    output:
    path "${prefix}.emapper.annotations",    emit: annotations
    path "${prefix}.emapper.seed_orthologs", emit: seed_orthologs
    path "${prefix}.emapper.hits",           emit: hits
    path "${prefix}.emapper.log",            emit: emapper_log

    script:
    """
    set -o pipefail
    export PYTHONUNBUFFERED=1
    # Merge chunk outputs (emapper skips '#' comment lines when reading)
    grep -hv '^#' seeds/* > all.seed_orthologs
    grep -hv '^#' hits/* > '${prefix}.emapper.hits' || true

    emapper.py -m no_search --annotate_hits_table all.seed_orthologs \\
        --data_dir '${db}' --cpu ${task.cpus} \\
        --temp_dir . -o '${prefix}' 2>&1 | tee '${prefix}.emapper.log'
    mv all.seed_orthologs '${prefix}.emapper.seed_orthologs'
    """
    stub:
    """
    touch ${prefix}.emapper.annotations ${prefix}.emapper.seed_orthologs ${prefix}.emapper.hits ${prefix}.emapper.log
    """
}
