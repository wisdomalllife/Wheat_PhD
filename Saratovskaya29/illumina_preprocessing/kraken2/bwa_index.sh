#!/bin/bash -i
#SBATCH --job-name=indexbwa
#SBATCH --cpus-per-task=2
#SBATCH --mem=400G
#SBATCH --time=10:00:00
#SBATCH --partition=amd_1Tb

conda activate quality

REF2=./reference/competitive_reference.fna
bwa-mem2 index $REF2
