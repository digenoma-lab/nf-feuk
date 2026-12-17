nextflow.enable.dsl = 2

include { EGGNOG_MAPPER } from './subworkflows/local/eggnog_mapper'

workflow {
    def db_dir = file(params.db, checkIfExists: true, glob: false)
    ['eggnog.db', 'eggnog.taxa.db', 'eggnog_proteins.dmnd'].each { name ->
        if (!db_dir.resolve(name).isFile()) error "Missing eggNOG database file ${db_dir}/${name}"
    }

    db_ch       = Channel.value(db_dir)
    proteins_ch = Channel.fromPath(params.input, checkIfExists: true)

    EGGNOG_MAPPER(proteins_ch, db_ch)
}
