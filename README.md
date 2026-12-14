# eggNOG-mapper for BRAKER proteins

Run from this directory on a machine with Nextflow and the `singularity` command.
The workflow runs one eggNOG-mapper 3.0.0-beta6 task with DIAMOND. It stages
the protein FASTA in the task directory and mounts the local database read-only.

Try the smaller input first. It still searches the full DIAMOND database.

```bash
nextflow run . --input test.faa --outdir results/test
```

Run the complete BRAKER protein set with the defaults.

```bash
nextflow run .
```

The main output is `results/braker.emapper.annotations`, a tab-separated table.
The same directory contains the DIAMOND hits, seed orthologs and mapper log.
The output prefix comes from the input filename after removing `.gz` and
the FASTA extension. Use separate output directories for inputs with the same prefix.

## Options

| Parameter | Default | Purpose |
| --- | --- | --- |
| `--input` | `braker.aa.gz` | One plain or gzipped protein FASTA |
| `--outdir` | `results` | Published outputs |
| `--cpus` | `8` | CPUs requested and passed to eggNOG-mapper |
| `--memory` | `'32 GB'` | Memory requested for the task |
| `--sif` | `eggnog-mapper-3.0.0-beta6.sif` | Local Singularity image |
| `--db` | `data.cgmlab.org/eggnog-mapper/emapper-3.0/data` | Directory containing `eggnog.db`, `eggnog.taxa.db` and `eggnog_proteins.dmnd` |

The default executor is local. To submit through Slurm using the cluster's
default partition, run from a shared filesystem accessible to compute nodes.

```bash
nextflow run . -profile slurm --cpus 16 --memory '48 GB'
```

DIAMOND uses a block size of 2 and four index chunks to keep its memory
settings independent of the host's total RAM. The memory request alone
does not set a hard limit for local execution.

Add `-resume` to reuse a completed task while `work/` and `.nextflow/`
are available. Run without `-resume` after replacing the database or
image at the same path.
