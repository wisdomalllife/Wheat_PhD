#!/bin/bash -i
#SBATCH --job-name=kraken2
#SBATCH --cpus-per-task=24
#SBATCH --mem=140G
#SBATCH --time=05:00:00
#SBATCH --partition=amd_1Tb

conda activate ncbi

datadir=/scratch/wisdomalllife-workplace/illumina_fastp_trimmed
Lib="L1"
READ1=$datadir/Wheat.${Lib}.R1.trim.fq.gz
READ2=$datadir/Wheat.${Lib}.R2.trim.fq.gz

# DOWNLOAD library (unmasked human!!!!!)
#cd kraken_DB
#wget https://genome-idx.s3.amazonaws.com/kraken/k2_pluspf_20260626.tar.gz
#tar -xvf k2_pluspf_20260626.tar.gz
#----------------------------------------------
# ~ 3h; 130-140G
#k2 classify --threads 24 --db ../krakendata --confidence 0.1 --unclassified-out reads.${Lib}#.unclassified \
# --classified-out reads.${Lib}#.classified --report REPORT.reads.${Lib} --output OUT.reads.${Lib} --paired $READ1 $READ2

#gzip reads.${Lib}_1.classified
#gzip reads.${Lib}_2.classified
# evaluates the whole sequence, confidence decreases with length - better check raw data with it
#----------------------------------------------

k2 classify --threads 24 --db ../krakendata --confidence 0.5 --classified-out reads.0.5.${Lib}#.classified \
 --report REPORT.0.5.reads.${Lib} --output OUT.0.5.reads.${Lib} --paired $READ1 $READ2

#awk '$3 > 1000 && $4 != "U"' REPORT.reads.L1 > report1000.txt

# bracken to get only species level
#bracken-build -d ../krakendata -t 24 -l 154 # is not needed for pre-built datasets
bracken -d ../krakendata -i REPORT.reads.L1 -o REPORT.bracken -r 150
sort  -t$'\t' -n -k6,6 REPORT.0.5.bracken > REPORT.0.5.bracken.sorted
#----------------------------------------------
# remove classified reads (except human)
for id in L1_1 L1_2 L2_1 L2_2; do
  seqkit fx2tab -n reads.0.5.${id}.classified > classified.0.5_${id}.txt # take reads id (like grep "@" reads)
  grep -vE 'kraken:taxid\|(9606|33154|2759|131567|1)([[:space:]]|$)' classified.0.5_${id}.txt | cut -f1 -d " " > no_human_${id}.txt # though for pairs it would be the same
  seqkit grep -v -f no_human_${id}.txt Wheat.L1.R1.trim.fq.gz -o ${id}.clean.fq.gz # seqkit uses weaker copression
  #bioawk -c fastx 'NR==FNR {bad[$1]; next} !($name in bad) {print "@"$name" "$comment"\n"$seq"\n+\n"$qual}' no_human_${id}.txt Wheat.L1.R1.trim.fq.gz > clean.fasta
done
#seqkit stats clean.fq.gz # check

# or use krakentools
for id in L1 L2; do
  extract_kraken_reads.py -k OUT.0.5.reads.${id} -s1 Wheat.${id}.R1.trim.fq.gz -s2 Wheat.${id}.R2.trim.fq.gz -r REPORT.0.5.reads.${id} \
    -t 2759 --exclude --include-children --include-parents --fastq-output -o clean_${id}.R1.fq -o2 clean_${id}.R2.fq
done

comm -12 classified.0.5_L1_1.txt classified.0.5_L1_2.txt | wc -l