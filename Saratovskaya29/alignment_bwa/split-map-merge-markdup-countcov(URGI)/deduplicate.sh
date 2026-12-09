#!/bin/bash -i
#SBATCH --job-name=markdup
#SBATCH --cpus-per-task=15
#SBATCH --mem=100G
#SBATCH --time=08:00:00
#SBATCH --partition=amd_256M
#SBATCH --dependency afterok:1655251

conda activate quality

Lib="L1"
BAM=./Wheat.${Lib}.chrs.sorted.bam
OUTPUT=.

set -euo pipefail
echo Start time is `date +%Y/%m/%d--%H:%M`
# tmps can take a lot of space
samtools collate -@ 10 -O -u ${BAM} -T coolate_tmp | samtools fixmate -@ 2 -m -u - - | samtools sort -@ 10 -m 4G -u - -T sort_tmp | \
samtools markdup -@ 8 -f stats_${Lib}.txt -s - $OUTPUT/${Lib}.markdup.bam
samtools index -c -@ 4 $OUTPUT/${Lib}.markdup.bam
echo Finish time is `date +%Y/%m/%d--%H:%M` # ~80-100G; ~ 5h; <15cpu

rm ${BAM}*
