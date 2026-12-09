#!/bin/bash -i
#SBATCH --job-name=bwa
#SBATCH --cpus-per-task=20
#SBATCH --mem=100G
#SBATCH --time=15:00:00
#SBATCH --partition=amd_256M
#SBATCH --array=1-8
#SBATCH --dependency afterok:1653440

conda activate quality

REF=./reference/iwgsc_refseqv2.1_chrs.withMT_CP.fna
DATA=../illumina_fastp_trimmed/split
OUTPUT=.

i=$SLURM_ARRAY_TASK_ID
Lib="L1"

# aligning
echo Start time is `date +%Y/%m/%d--%H:%M`

bwa-mem2 mem -t 20 -R "@RG\tID:Wheat_${Lib}\tSM:Wheat_${Lib}\tPL:ILLUMINA\tLB:${Lib}" $REF \
        $DATA/Wheat.${Lib}.R1.trim.part_00${i}.fq.gz \
        $DATA/Wheat.${Lib}.R2.trim.part_00${i}.fq.gz \
        | samtools sort  -@ 10 -o $OUTPUT/Wheat.${Lib}.part_00${i}.sorted.bam # ~ 9 h for bwa2
echo Finish time is `date +%Y/%m/%d--%H:%M`
