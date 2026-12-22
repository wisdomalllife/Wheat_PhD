#!/bin/bash -i
#SBATCH --job-name=bwa
#SBATCH --cpus-per-task=24
#SBATCH --mem=150G
#SBATCH --time=15:00:00
#SBATCH --partition=amd_1Tb
#SBATCH --dependency afterok:1717507

conda activate quality

REF=/scratch/wisdomalllife-workplace/better_illumina_bwa/reference/iwgsc_refseqv2.1_chrs.withMT_CP.fna
REF2=./reference/competitive_reference.fna
#bwa-mem2 index $REF2 # 400G, 4h

echo Start time is `date +%Y/%m/%d--%H:%M`
bwa-mem2 mem -t 24 $REF2 reads.L1_1.classified.gz reads.L1_2.classified.gz | samtools sort  -@ 10 -o Wheatcheck2.sorted.bam # 135G
samtools index -c -@ 4 Wheatcheck2.sorted.bam
#bwa-mem2 mem -t 20 $REF reads.L1_1.classified.gz reads.L1_2.classified.gz | samtools sort  -@ 10 -o Wheatcheck.sorted.bam # ~ 1 h for bwa2, 100G
echo Finish time is `date +%Y/%m/%d--%H:%M`

# stats
samtools stats -@ 10 Wheatcheck2.sorted.bam > samstats2.txt
bamtools stats -in Wheatcheck2.sorted.bam > bamstats2.txt
#samtools flagstat Wheatcheck.sorted.bam > flagstat.txt
#---------------------------------------------------------------
# check competitive alignment
samtools idxstats Wheatcheck2.sorted.bam > idx.txt
samtools view -b -q 5 -F 2304 Wheatcheck2.sorted.bam > filtered5.bam # filter alignment
samtools idxstats filtered5.bam > idx5.txt # number of aligned reads
awk '{if ($1 ~ /^Homo/) human+=$3; else if ($1 ~ /^Chr/) wheat+=$3} END {print "Human reads:", human, "\nWheat reads:", wheat}' idx5.txt
awk '{if ($1 != "*" && $1 ~! /^Homo/ && $1 !~ /^Chr/) all+=$3} END {print all}' idx0.txt
awk '{if ($1 != "*") all+=$3} END {print all}' idx0.txt

#---------------------------------------------------------------
seqkit fx2tab -n reads.L1_1.classified.gz > classified_L1_1.txt # take reads id
grep "kraken:taxid|9606" classified_L1_1.txt | cut -f1 -d " " | sort >  human_ids.txt # take human only
# Both reads of the pair are unmapped (f4 - unmapped, f8 - both mates, F - exclude (256) secondary alignment)
samtools view -f 12 -F 256 Wheatcheck.sorted.bam | cut -f1 | sort -u > unmapped_read_ids.txt
# (2304 - Supplementary alignment + secondary)
samtools view -f 4 -F 2304 Wheatcheck.sorted.bam | cut -f1 | sort -u > fragments_with_unmapped_mate.txt
# filter based on mapq
samtools view -F 2308 Wheatcheck.sorted.bam | awk '$5 == 0 {print $1}' | sort -u > mapq0_ids.txt
samtools view -F 2308 Wheatcheck.sorted.bam | awk '$5 >= 1 && $5 < 20 {print $1}' | sort -u > mapq1_19_ids.txt
# check ids that intersect
comm -12 human_ids.txt mapq1_19_ids.txt > human_mapq1_19_ids.txt
comm -12 human_ids.txt mapq0_ids.txt > human_mapq0_ids.txt
#---------------------------------------------------------------

seqkit fx2tab -n reads.0.5.L1_1.classified > classified.0.5_L1_1.txt # grep "@" reads
grep -c -E 'kraken:taxid\|(9606[[:space:]]|33154[[:space:]]|2759[[:space:]]|131567[[:space:]]|1[[:space:]])' classified.0.5_L2_1.txt

seqkit fx2tab -n reads.0.5.${id}.classified > classified.0.5_${id}.txt
grep -vE 'kraken:taxid\|(9606|33154|2759|131567|1)([[:space:]]|$)' classified.0.5_${id}.txt | cut -f1 -d " " > no_human_${id}.txt
seqkit grep -v -f no_human_${id}.txt Wheat.L1.R1.trim.fq.gz -o ${id}.clean.fq.gz
#bioawk -c fastx 'NR==FNR {bad[$1]; next} !($name in bad) {print "@"$name" "$comment"\n"$seq"\n+\n"$qual}' no_human_${id}.txt Wheat.L1.R1.trim.fq.gz > clean.fasta
#seqkit stats clean.fq.gz

