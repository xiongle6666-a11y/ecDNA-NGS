#!/bin/bash

runfolder="/data2/xiongl2/Projects/Rawdata/TTseq/Samfiles/TTseq_Sample_A7"
mkdir $runfolder
cd $runfolder

/data2/xiongl2/Softwares/STAR-2.7.10b/bin/Linux_x86_64_static/STAR --genomeDir /data2/xiongl2/Softwares/STAR_Index --readFilesIn $(ls /data2/xiongl2/Projects/Rawdata/TTseq/Fastqfiles/TTseq_Sample_A7_*.fastq.gz) --runThreadN 20 --chimSegmentMin 12 --chimOutType WithinBAM --outSAMtype BAM SortedByCoordinate --outFilterMismatchNmax 4 --outFilterMultimapScoreRange 1 --alignIntronMax 1000000 --readFilesCommand zcat &>output-TTseq_Sample_A7-run.STAR

samtools view -b -h -q 7 -@ 20 Aligned.out.sam |samtools sort -@ 20 -o TTseq_Sample_A7.bam
samtools index TTseq_Sample_A7.bam

