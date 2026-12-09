#!/bin/bash -i
#SBATCH --job-name=bwa
#SBATCH --cpus-per-task=4
#SBATCH --mem=80G
#SBATCH --time=15:00:00
#SBATCH --partition=amd_256M

conda activate quality

DATA=../illumina_fastp_trimmed
Lib="L1"

seqkit split2 -1 $DATA/Wheat.${Lib}.R1.trim.fq.gz -2 $DATA/Wheat.${Lib}.R2.trim.fq.gz -p 8 -O $DATA/split --threads 4
