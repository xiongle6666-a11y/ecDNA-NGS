#!/bin/bash

runfolder="/data2/xiongl2/Projects/Rawdata/TTseq/Samfiles_spikein/TTseq_Sample_A7"
mkdir $runfolder
cd $runfolder

/data2/xiongl2/Softwares/STAR-2.7.10b/bin/Linux_x86_64_static/STAR --genomeDir /data2/xiongl2/Projects/annotation/spikein --readFilesIn $(ls /data2/xiongl2/Projects/Rawdata/TTseq_LRATD2/Fastqfiles/TTseq_Sample_A7_*.fastq.gz) --runThreadN 20 --outFilterMismatchNmax 2 --outFilterMultimapScoreRange 0 --alignIntronMax 500000 --readFilesCommand zcat &>output-TTseq_Sample_A7-run.STAR

samtools view -b -h -q 7 -f 2 -@ 20 Aligned.out.sam |samtools sort -@ 20 -o TTseq_Sample_A7.bam
samtools index TTseq_Sample_A7.bam

rm -f Aligned.out.sam

