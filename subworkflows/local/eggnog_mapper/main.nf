include { EGGNOG_SEARCH   } from '../../../modules/local/eggnog/search'
include { EGGNOG_MERGE    } from '../../../modules/local/eggnog/merge'
include { EGGNOG_ANNOTATE } from '../../../modules/local/eggnog/annotate'

// Functional annotation with eggNOG-mapper:
// DIAMOND search per FASTA chunk, merge of the chunk outputs,
// then a single annotation job over all seed orthologs.
workflow EGGNOG_MAPPER {
    take:
    proteins  // channel: protein FASTA file(s)
    db        // channel (value): eggNOG data dir

    main:
    def chunks = proteins
        .map { f -> [ f.name.replaceFirst(/\.gz$/, '').replaceFirst(/\.[^.]+$/, ''), f ] }
        .flatMap { prefix, f ->
            f.splitFasta(by: params.chunk_size, file: "${prefix}.part").collect { chunk -> [ prefix, chunk ] }
        }

    EGGNOG_SEARCH(chunks, db)
    EGGNOG_MERGE(
        EGGNOG_SEARCH.out.seeds.groupTuple()
            .join(EGGNOG_SEARCH.out.hits.groupTuple())
    )
    EGGNOG_ANNOTATE(EGGNOG_MERGE.out.seed_orthologs, db)

    emit:
    annotations    = EGGNOG_ANNOTATE.out.annotations
    seed_orthologs = EGGNOG_MERGE.out.seed_orthologs
    hits           = EGGNOG_MERGE.out.hits
    emapper_log    = EGGNOG_ANNOTATE.out.emapper_log
}
