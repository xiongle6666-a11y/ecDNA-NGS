### this code is to generate bigwig profile for TT-seq data 
### prewd ###

if (!any(ls() %in% "prewd")){prewd = file.path("/data2","xiongl2","Projects")}

### LeftRight function ###

source(file.path(prewd,"CalculationUnit","R","Functions","LeftRight.R"))

### libraries ###

library(foreach)
library(doParallel)
library(GenomicRanges)
library(GenomicAlignments)
library(rtracklayer)

### human.chrs and intron ###
load("/data2/xiongl2/Projects/ProcessedData_Human/BasicObjects/human.chrs.lengths.RData")
load("/data2/xiongl2/Projects/ProcessedData_Human/BasicObjects/human.chrs.RData")

### gather parameters ###

args = commandArgs(trailingOnly=TRUE)
sample = args[1]

### setwd ###

setwd(file.path(prewd,"ProcessedData_Human"))

### number of cores ###

mc.cores = 25 #detectCores()

## output ##
dir.create(file.path("BigWigTrack",sample))

### here is the DESeq2 sizefactors for normalization

load(file.path(prewd,"Rawdata",sample,"Bamfiles","size.factors.bam.RData"))
	
bam.files = list.files(pattern = "*.bam$",file.path(prewd,"Rawdata",sample,"Bamfiles"))
names(bam.files) = bam.files

### TT-Seq_Coverage.list ###

for (bam.file in bam.files){
    dir.create(file.path("BigWigTrack",sample,bam.file))	
	registerDoParallel(cores = mc.cores)
		build.Coverage.list = function(which.chr){
			Coverage.list.chr = list()
			param = ScanBamParam(which=GRanges(seqnames = which.chr,ranges = IRanges(0,human.chrs.lengths[which.chr])))
			bam = readGAlignmentPairs(file = file.path(prewd,"Rawdata",sample,"Bamfiles",bam.file),param = param,strandMode=2)
					
			rle.vec = Rle(0,human.chrs.lengths[which.chr])
			coverage.vec = coverage(bam[strand(bam) == "+"])[[which.chr]]
			rle.vec[1:length(coverage.vec)] = coverage.vec

			Coverage.list.chr[["+"]] = rle.vec
		
			rle.vec = Rle(0,human.chrs.lengths[which.chr])
			coverage.vec = coverage(bam[strand(bam) == "-"])[[which.chr]]
			rle.vec[1:length(coverage.vec)] = coverage.vec
			
			Coverage.list.chr[["-"]] = rle.vec
			
			save(Coverage.list.chr,file = file.path("BigWigTrack",sample,bam.file,paste0("Coverage.list.",which.chr,".RData")))
			return(Coverage.list.chr)
		}
		
		Coverage.list = foreach(n = human.chrs,.noexport = setdiff(ls(),c("human.chrs.lengths"))) %dopar% build.Coverage.list(n)
		save(Coverage.list,file = file.path("BigWigTrack",sample,bam.file,paste0("Coverage.list.",bam.file,".RData")))

        names(Coverage.list) = names(human.chrs.lengths)
        Coverage.list.plus = lapply(Coverage.list,function(x) x = x[[1]]/size.factors[bam.file])
        coverage.granges.plus = GRanges()
        for (i in human.chrs){
            Rle.vec = RleList(Coverage.list.plus[[i]])
            names(Rle.vec) = i
            coverage.granges.plus = c(coverage.granges.plus,as(Rle.vec,"GRanges"))
            }

        Coverage.list.minus = lapply(Coverage.list,function(x) x = x[[2]]*(-1)/size.factors[bam.file])
        coverage.granges.minus = GRanges()
        for (i in human.chrs){
             Rle.vec = RleList(Coverage.list.minus[[i]])
             names(Rle.vec) = i
             coverage.granges.minus = c(coverage.granges.minus,as(Rle.vec,"GRanges"))
             }
        
        Sample = strsplit(bam.file,split = "\\.")[[1]][1]
        export.bw(coverage.granges.plus,file.path("BigWigTrack",sample,bam.file,paste0(Sample,".plus.bw")))
        export.bw(coverage.granges.minus,file.path("BigWigTrack",sample,bam.file,paste0(Sample,".minus.bw")))
}