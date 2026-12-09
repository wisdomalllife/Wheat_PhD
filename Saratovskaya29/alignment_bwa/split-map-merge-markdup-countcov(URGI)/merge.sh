#!/bin/bash -i
#SBATCH --job-name=bwa
#SBATCH --cpus-per-task=10
#SBATCH --mem=12G
#SBATCH --time=08:00:00
#SBATCH --partition=amd_256M
#SBATCH --dependency afterok:1653441_[1-8]

conda activate quality

REF=./reference/iwgsc_refseqv2.1_chrs.withMT_CP.fna
OUTPUT=.
Lib="L1"
chr=$(cat ../illumina_bwa/chromosomes_URGI.txt) #$(cut -f1 -d' ' ../illumina_bwa/chromosomes.txt)

set -euo pipefail

echo Start time is `date +%Y/%m/%d--%H:%M`
samtools merge -@ 10 -o $OUTPUT/Wheat.${Lib}.merged.sorted.bam $OUTPUT/Wheat.${Lib}.part_*.sorted.bam # ~ 1 h; ~9G
samtools index -c -@ 4 $OUTPUT/Wheat.${Lib}.merged.sorted.bam
# to get chromosomes
samtools view -@ 10 -b $OUTPUT/Wheat.${Lib}.merged.sorted.bam $chr -o $OUTPUT/Wheat.${Lib}.chrs.sorted.bam # ~ 1 h; 10cpu; <1G
samtools index -c -@ 4 $OUTPUT/Wheat.${Lib}.chrs.sorted.bam # ~ 7 min
# count of the alignments to verify that the a region is removed
#samtools view -c Wheat.${Lib}.chrs.sorted.bam MH051715.1
#samtools idxstats Wheat.${Lib}.chrs.sorted.bam # counts to all chromosomes

rm $OUTPUT/Wheat.${Lib}.part_*.sorted.bam
samtools view -@ 8 -C -T $REF -o $OUTPUT/Wheat.${Lib}.withMT-CP.cram $OUTPUT/Wheat.${Lib}.merged.sorted.bam # 45 min; 1.90G
# rm Wheat.${Lib}.merged.sorted.bam
echo Finish time is `date +%Y/%m/%d--%H:%M`
