#!/bin/bash -i
#SBATCH --job-name=depth
#SBATCH --cpus-per-task=8
#SBATCH --mem=40G
#SBATCH --time=08:00:00
#SBATCH --partition=amd_256M
#SBATCH --array=1-2

conda activate quality

i=$SLURM_ARRAY_TASK_ID
list=(L1 L2)
Lib="${list[$i-1]}"

#Lib="L1"
BAM=/scratch/wisdomalllife-workplace/illumina_bwa/Wheat.${Lib}.merged.sorted.bam
OUTPUT=/scratch/wisdomalllife-workplace/illumina_bwa
PREFIX=./illumina_bwa/mosdepth/Wheat_500_marked.${Lib}
MarkedBAM=./illumina_bwa/${Lib}.markdup.bam

echo Start time is `date +%Y/%m/%d--%H:%M`
set -euxo pipefail # errors will cause the script to immediately fail, explicitly and loudly
# tmps can take a lot of space
samtools addreplacerg -@ 2 -r "@RG\tID:Wheat_${Lib}\tSM:Wheat_${Lib}\tPL:ILLUMINA\tLB:${Lib}" -o - ${BAM} | \
samtools collate -@ 10 -O -u - -T coolate_tmp | samtools fixmate -@ 2 -m -u - - | samtools sort -@ 10 -m 4G -u - -T sort_tmp | \
samtools markdup -@ 8 -s - $OUTPUT/${Lib}.markdup.bam
# -f stats_file.txt
samtools index -c -@ 4 $OUTPUT/${Lib}.markdup.bam
echo Finish time is `date +%Y/%m/%d--%H:%M` # ~80-100G; ~ 4h; <30cpu (15?cpu)

echo Start time is `date +%Y/%m/%d--%H:%M`
mosdepth --threads 8 --by 500 --mapq 20 --no-per-base \
  --thresholds 1,5,10,20,30 ${PREFIX} ${MarkedBAM} # ~ 20 min; 6-7G
echo Finish time is `date +%Y/%m/%d--%H:%M`

# addreplacerg + collate - ~ 2 h; 36G RAM
#samtools addreplacerg -@ 2 -r '@RG\tID:Wheat_L2\tSM:Wheat_L2\tPL:ILLUMINA\tLB:L2' -o - ${BAM} | samtools collate -@ 10 -u - -T coolate_tmp -o namecollate.bam
# fixmate + sort - ~ 1.5 h; 44G RAM
#samtools fixmate -@ 2 -m -u namecollate.bam - | samtools sort -@ 10 -m 4G -u -T sort_tmp -o sort.bam
# ~ 1h; 0.31G
#samtools markdup -@ 8 -s sort.bam ${Lib}.markdup.bam
#samtools index -c -@ 4 ${Lib}.markdup.bam
