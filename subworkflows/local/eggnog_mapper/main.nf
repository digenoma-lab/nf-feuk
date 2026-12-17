include { EGGNOG_SEARCH   } from '../../../modules/local/eggnog/search'
include { EGGNOG_MERGE    } from '../../../modules/local/eggnog/merge'
include { EGGNOG_ANNOTATE } from '../../../modules/local/eggnog/annotate'

// Functional annotation with eggNOG-mapper:
// DIAMOND search per FASTA chunk, merge of the chunk outputs,
// then a single annotation job over all seed orthologs.
workflow EGGNOG_MAPPER {
    take:
    proteins  // path: protein FASTA
    db        // val: eggNOG data dir
    image     // val: Singularity image

    main:
    def prefix = proteins.name.replaceFirst(/\.gz$/, '').replaceFirst(/\.[^.]+$/, '')
    def chunks = Channel.fromPath(proteins)
        .splitFasta(by: params.chunk_size, file: "${prefix}.part")

    EGGNOG_SEARCH(chunks, db, image)
    EGGNOG_MERGE(EGGNOG_SEARCH.out.seeds.collect(), EGGNOG_SEARCH.out.hits.collect(), prefix)
    EGGNOG_ANNOTATE(EGGNOG_MERGE.out.seed_orthologs, prefix, db, image)

    emit:
    annotations    = EGGNOG_ANNOTATE.out.annotations
    seed_orthologs = EGGNOG_MERGE.out.seed_orthologs
    hits           = EGGNOG_MERGE.out.hits
    emapper_log    = EGGNOG_ANNOTATE.out.emapper_log
}
