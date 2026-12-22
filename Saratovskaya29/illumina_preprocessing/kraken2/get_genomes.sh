#!/bin/bash -i
#SBATCH --job-name=bwa
#SBATCH --cpus-per-task=10
#SBATCH --mem=50G
#SBATCH --time=15:00:00
#SBATCH --partition=amd_1Tb

conda activate quality

REF=/scratch/wisdomalllife-workplace/better_illumina_bwa/reference/iwgsc_refseqv2.1_chrs.withMT_CP.fna

datasets download genome accession GCF_000001405.40 --include genome --filename human_GRCh38.zip
# Bacteria
datasets download genome accession GCF_002214325.1 --include genome --filename Exiguobacterium_N4-1P.zip
datasets download genome accession GCF_009913655.1 --include genome --filename Lactiplantibacillus_plantarum.zip
datasets download genome accession GCF_057801335.1 --include genome --filename Massilia_BAP21.zip
datasets download genome accession GCF_900105555.1 --include genome --filename Pseudomonas_coleopterorum.zip
datasets download genome accession GCF_000240185.1 --include genome --filename Klebsiella_pneumoniae.zip
datasets download genome accession GCF_009035845.1 --include genome --filename Acinetobacter_baumannii.zip
datasets download genome accession GCF_054515435.1 --include genome --filename Paenibacillus_chondroitinus.zip
datasets download genome accession GCF_029541605.1 --include genome --filename Vibrio_coralliilyticus.zip
# Fungi
datasets download genome accession GCF_021901695.1 --include genome --filename Puccinia_striiformis.zip
datasets download genome accession GCF_026914185.1 --include genome --filename Puccinia_triticina.zip

# prepare
unzip -j # without directory recursion
bioawk -c fastx '{if ($name ~ /NC_0000/) print ">"$name" "$comment"\n"$seq}' GCF_000001405.40_GRCh38.p14_genomic.fna > human_chr.fna
bioawk -c fastx '{if ($comment !~ /Unknown/) print ">"$name" "$comment"\n"$seq}' GCF_021901695.1_Pst134E36_v1_pri_genomic.fna > Puccinia_striiformis.fna
bioawk -c fastx '{print ">"$name" "$comment"\n"$seq}' *.fna > all.fna
# change names
sed -i 's/Homo sapiens chromosome /HomoS_chr_/' competitive_reference.fna
sed -i 's/ Puccinia striiformis/_Puccinia_striiformis/' competitive_reference.fna
sed -i 's/ Pseudomonas coleopterorum/_Pseudomonas_coleopterorum/' competitive_reference.fna
sed -i 's/ Massilia sp. BAP21/_Massilia_BAP21/' competitive_reference.fna
sed -i 's/ Puccinia triticina/_Puccinia_triticina/' competitive_reference.fna
sed -i 's/ Exiguobacterium sp. N4-1P /_Exiguobacterium_N4-1P_/' competitive_reference.fna
sed -i 's/ Klebsiella/_Klebsiella/' competitive_reference.fna
sed -i 's/ Vibrio/_Vibrio/' competitive_reference.fna
sed -i 's/ Paenibacillus chondroitinus/_Paenibacillus_chondroitinus/' competitive_reference.fna
sed -i 's/ Acinetobacter baumannii/_Acinetobacter_baumannii/' competitive_reference.fna
sed -i 's/ Lactiplantibacillus/_Lactiplantibacillus/' competitive_reference.fna

cat iwgsc_refseqv2.1_chrs.withMT_CP.fna all.fna > competitive_reference.fna # merge with wheat
