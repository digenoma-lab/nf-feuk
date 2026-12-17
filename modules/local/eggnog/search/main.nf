// DIAMOND search on one FASTA chunk (no annotation). Runs in parallel per chunk.
process EGGNOG_SEARCH {
    tag "${chunk.baseName}"
    cpus   { params.search_cpus }
    memory { params.search_memory }

    input:
    tuple val(prefix), path(chunk)
    path db

    output:
    tuple val(prefix), path("${chunk.baseName}.emapper.seed_orthologs"), emit: seeds
    tuple val(prefix), path("${chunk.baseName}.emapper.hits"),           emit: hits

    script:
    """
    set -o pipefail
    export PYTHONUNBUFFERED=1
    emapper.py -i '${chunk}' --itype proteins -m diamond --no_annot \\
        --data_dir '${db}' --cpu ${task.cpus} \\
        --dmnd_sensmode ${params.sensmode} \\
        --dmnd_block_size ${params.dmnd_block_size} --dmnd_index_chunks ${params.dmnd_index_chunks} \\
        --temp_dir . -o '${chunk.baseName}'
    """
    stub:
    """
    touch ${chunk.baseName}.emapper.seed_orthologs ${chunk.baseName}.emapper.hits
    """
}
