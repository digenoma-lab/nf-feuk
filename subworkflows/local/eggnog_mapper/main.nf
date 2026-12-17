include { EGGNOG_SEARCH   } from '../../../modules/local/eggnog/search'
include { EGGNOG_ANNOTATE } from '../../../modules/local/eggnog/annotate'

// Functional annotation with eggNOG-mapper:
// DIAMOND search per FASTA chunk (skipped when a seed_orthologs table is given),
// then a single annotation job over all seed orthologs.
workflow EGGNOG_MAPPER {
    take:
    proteins        // path: protein FASTA (ignored when seed_orthologs is set)
    seed_orthologs  // path or null: existing *.emapper.seed_orthologs
    db              // val: eggNOG data dir
    image           // val: Singularity image

    main:
    def seeds_ch
    def hits_ch
    def prefix

    if (seed_orthologs) {
        prefix   = seed_orthologs.name.replaceFirst(/\.emapper\.seed_orthologs$/, '')
        seeds_ch = Channel.value([seed_orthologs])
        def h    = file(seed_orthologs.toString().replaceFirst(/seed_orthologs$/, 'hits'))
        hits_ch  = Channel.value(h.exists() ? [h] : [])
    } else {
        prefix = proteins.name.replaceFirst(/\.gz$/, '').replaceFirst(/\.[^.]+$/, '')
        def chunks = Channel.fromPath(proteins)
            .splitFasta(by: params.chunk_size, file: "${prefix}.part")
        EGGNOG_SEARCH(chunks, db, image)
        seeds_ch = EGGNOG_SEARCH.out.seeds.collect()
        hits_ch  = EGGNOG_SEARCH.out.hits.collect()
    }

    EGGNOG_ANNOTATE(seeds_ch, hits_ch, prefix, db, image)

    emit:
    annotations    = EGGNOG_ANNOTATE.out.annotations
    seed_orthologs = EGGNOG_ANNOTATE.out.seed_orthologs
    hits           = EGGNOG_ANNOTATE.out.hits
    emapper_log    = EGGNOG_ANNOTATE.out.emapper_log
}
