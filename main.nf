nextflow.enable.dsl = 2

include { EGGNOG_MAPPER } from './subworkflows/local/eggnog_mapper'

workflow {
    def db    = file(params.db,  checkIfExists: true, glob: false)
    def image = file(params.sif, checkIfExists: true, glob: false)
    if (!image.isFile()) error "Expected a Singularity image at ${image}"
    ['eggnog.db', 'eggnog.taxa.db', 'eggnog_proteins.dmnd'].each { name ->
        if (!db.resolve(name).isFile()) error "Missing eggNOG database file ${db}/${name}"
    }

    def proteins = null
    def seeds    = null
    if (params.seed_orthologs) {
        // Skip DIAMOND: reuse an existing seed_orthologs table
        seeds = file(params.seed_orthologs, checkIfExists: true, glob: false)
    } else {
        proteins = file(params.input, checkIfExists: true, glob: false)
        if (!proteins.isFile() || !proteins.size()) error "Expected a non-empty protein FASTA file at ${proteins}"
        if (!(proteins.name ==~ /[A-Za-z0-9_][A-Za-z0-9_.-]*/))
            error "Use a simple FASTA filename with letters, numbers, underscores, dots or hyphens"
    }

    EGGNOG_MAPPER(proteins, seeds, db.toString(), image)
}
