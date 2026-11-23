#!/bin/bash -i
#SBATCH --job-name=depth
#SBATCH --cpus-per-task=8
#SBATCH --mem=40G
#SBATCH --time=04:00:00
#SBATCH --partition=amd_256M

conda activate quality

Lib="L1"
dir=./illumina_bwa/
BAM=${dir}/Wheat.${Lib}.merged.sorted.bam
PREFIX=${dir}/mosdepth/cluster_cov_${Lib}
PREFIX2=${dir}/mosdepth/cluster_cov_${Lib}_1mb
PREFIX3=${dir}/mosdepth/genes_cov_L1-L2

echo Start time is `date +%Y/%m/%d--%H:%M`
# Coverage of gene clusters
mosdepth --threads 8 --by <(cut -f1-3 "${dir}/gene_clusters_500000.bed") --mapq 20 \
  ${PREFIX} ${BAM} # ~ 30 min

mosdepth --threads 8 --by <(cut -f1-3 "${dir}/gene_clusters_1000000.bed") --mapq 20 --no-per-base \
  ${PREFIX2} ${BAM}

# Coverage of individual genes (try both Libs)
samtools merge -@ 8 -o $dir/Wheat.L1-L2.merged.sorted.bam  $dir/Wheat.L[1-2].merged.sorted.bam
samtools index -c -@ 8 $dir/Wheat.L1-L2.merged.sorted.bam
mosdepth --threads 8 --by $dir/genes.bed --mapq 20 --no-per-base \
  ${PREFIX3} $dir/Wheat.L1-L2.merged.sorted.bam

echo Finish time is `date +%Y/%m/%d--%H:%M`

