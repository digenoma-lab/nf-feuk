// Single annotation over all seed orthologs, from eggnog.db.
process EGGNOG_ANNOTATE {
    tag "${prefix}"
    container "${image}"
    cpus   { params.annot_cpus }
    memory { params.annot_memory }

    input:
    path seeds, stageAs: 'input.seed_orthologs'
    val prefix
    val db
    val image

    output:
    path "${prefix}.emapper.annotations", emit: annotations
    path "${prefix}.emapper.log",         emit: emapper_log

    script:
    """
    set -o pipefail
    export PYTHONUNBUFFERED=1
    emapper.py -m no_search --annotate_hits_table input.seed_orthologs \\
        --data_dir '${db}' --cpu ${task.cpus} \\
        --temp_dir . -o '${prefix}' 2>&1 | tee '${prefix}.emapper.log'
    """
    stub:
    """
    touch ${prefix}.emapper.annotations ${prefix}.emapper.log
    """
}
