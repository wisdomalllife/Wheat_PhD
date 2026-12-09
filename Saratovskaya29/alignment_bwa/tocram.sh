#!/bin/bash -i
#SBATCH --job-name=cram
#SBATCH --cpus-per-task=8
#SBATCH --mem=3G
#SBATCH --time=02:00:00
#SBATCH --partition=amd_256M

conda activate quality

REF=./illumina_bwa/bwa2/GCF_018294505.1_IWGSC_CS_RefSeq_v2.1_chr.fna
OUTPUT=./illumina_bwa

samtools view -@ 8 -C -T $REF -o $OUTPUT/Wheat.L1.sorted.cram $OUTPUT/Wheat.L1.merged.sorted.bam
#samtools view -@ 8 -C -T $REF -o $OUTPUT/Wheat.L2.sorted.cram $OUTPUT/Wheat.L2.merged.sorted.bam
# 45 min; 1.90G (give 3G for ~230G data?)
