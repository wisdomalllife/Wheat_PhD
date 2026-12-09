#!/bin/bash -i
#SBATCH --job-name=depth
#SBATCH --cpus-per-task=8
#SBATCH --mem=10G
#SBATCH --time=04:00:00
#SBATCH --partition=amd_256M
#SBATCH --dependency afterok:1655254

conda activate quality

Lib="L1"
BAM=./${Lib}.markdup.bam
PREFIX=./Wheat_whioutMT-CP_markdup_500.${Lib}
PREFIX2=./Wheat_whioutMT-CP_markdup_1000000.${Lib}

# Create temporary directory
#TMPDIR=$(mktemp -d)
#trap 'rm -rf "$TMPDIR"' EXIT
#TMP_BAM="$TMPDIR/${Lib}.noMTCP.bam"

# better to change the header or it will count excluded stuff
#samtools view -H L1.markdup.bam | grep -vE 'SN:MH051715.1|SN:NC_036024.1' > header.txt
#samtools reheader -c 'grep -vE "SN:MH051715.1|SN:NC_036024.1"' L1.markdup.bam > test.bam
#(cat header.txt && samtools view input.bam) | samtools view -b > newfile.bam

echo Start time is `date +%Y/%m/%d--%H:%M`
mosdepth --threads 8 --by 500 --mapq 20 --no-per-base \
  --thresholds 2,5,10,20,30 ${PREFIX} ${BAM} # ~ 30 min

mosdepth --threads 8 --by 1000000 --mapq 20 --no-per-base \
  --thresholds 2,5,10,20,30 ${PREFIX2} ${BAM}

echo Finish time is `date +%Y/%m/%d--%H:%M`

