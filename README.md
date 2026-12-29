# TT-seq and RCMC analysis commands

This repository shares selected commands and analysis settings for transient transcriptome sequencing (TT-seq) and region capture Micro-C (RCMC) in an ecDNA study. The files retain the original sample names, paths and parameters. Use individual command blocks as examples and adapt paths to your computing environment.

## TT-seq

| File | Purpose |
| --- | --- |
| [Human alignment](TT-seq/run.star.bamfiles.unproper.TTseq.sh) | Align paired reads with STAR, retain chimeric alignments in the BAM and filter with SAMtools at MAPQ ≥ 7. |
| [Spike-in alignment](TT-seq/run.star.bamfiles.spikein.TTseq.sh) | Align reads separately to the spike-in reference and retain properly paired alignments at MAPQ ≥ 7. |
| [Strand-specific coverage](TT-seq/TTseq.rle.lists.human.R) | Read paired alignments with strandMode = 2, divide coverage by the sample size factor and export positive and negative strand BigWig tracks. Minus-strand values are plotted below zero. |

[Spike-in sequences and annotations](TT-seq/TTseq_spikeins/) and [human chromosome names and lengths](TT-seq/TTseq_human.chrs_data/) are included. The R script references a local helper file (LeftRight.R) and precomputed normalization factors (size.factors.bam.RData). These files, raw reads and alignment indices are external inputs.

**Alignment note.** The human STAR example requests a coordinate-sorted BAM, while the following SAMtools command refers to Aligned.out.sam. Check the actual STAR output filename before using that command.

## RCMC

1. [HiC-Pro command](HiC-PRO/HICPRO_cmd.txt) and [configuration](HiC-PRO/config-hicpro.txt) show how the paired-end data were processed. The [chromosome sizes](HiC-PRO/chrom_hg38.sizes) correspond to hg38.
2. [Processing valid pairs](HiC-PRO/allValidPairs_processing) shows how to convert HiC-Pro allValidPairs to seven-column pairs, sort with pairtools and select contacts in the COLO320DM target regions.
3. The final Cooler commands create a 100-bp contact matrix and generate a balanced multiresolution file.

The selection requires both ends to fall within the union of chr8:126,425,000–127,997,000 and chr13:27,810,000–27,980,000 (inclusive). This retains contacts within either interval and between the two intervals.

**Execution note.** Commands ending in `&` run in the background. Wait for sorting to finish before selection and for matrix loading to finish before zooming. Some pairtools versions expect an additional pair_type field when sorting the seven-column example.
