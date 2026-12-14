nextflow.enable.dsl = 2

process EGGNOG_MAPPER {
    tag "${prefix}"
    container "${image}"
    //containerOptions "--bind '${db}:${db}:ro'"
    // The BRAKER input can be a symlink outside the mounted project.
    stageInMode 'copy'
    publishDir params.outdir, mode: 'copy'

    input:
    path proteins
    val prefix
    val db
    val image

    output:
    path "${prefix}.emapper.annotations"
    path "${prefix}.emapper.seed_orthologs"
    path "${prefix}.emapper.hits"
    path "${prefix}.emapper.no_annotations.fasta", optional: true
    path "${prefix}.emapper.log"

    script:
    """
    set -o pipefail
    export PYTHONUNBUFFERED=1
    emapper.py -i '${proteins}' --itype proteins -m diamond \\
        --data_dir '${db}' --cpu ${task.cpus} \\
        --dmnd_block_size 2 --dmnd_index_chunks 4 \\
        --temp_dir . -o '${prefix}' 2>&1 | tee '${prefix}.emapper.log'
    """
}

workflow {
    def proteins = file(params.input, checkIfExists: true, glob: false)
    def db = file(params.db, checkIfExists: true, glob: false)
    def image = file(params.sif, checkIfExists: true, glob: false)
    //def image = params.sif
    if (!proteins.isFile() || !proteins.size()) {
        error "Expected a non-empty protein FASTA file at ${proteins}"
    }
    
    if (!image.isFile()) {
        error "Expected a Singularity image at ${image}"
    }

    ['eggnog.db', 'eggnog.taxa.db', 'eggnog_proteins.dmnd'].each { name ->
        if (!db.resolve(name).isFile()) {
            error "Missing eggNOG database file ${db}/${name}"
        }
    }

    if (!(proteins.name ==~ /[A-Za-z0-9_][A-Za-z0-9_.-]*/)) {
        error "Use a simple FASTA filename with letters, numbers, underscores, dots or hyphens"
    }
    def prefix = proteins.name.replaceFirst(/\.gz$/, '').replaceFirst(/\.[^.]+$/, '')
    EGGNOG_MAPPER(proteins, prefix, db.toString(), image)
}
