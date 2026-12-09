dir=iwgsc_refseqv2.1_gene_annotation_200916

awk 'BEGIN {FS=OFS="\t"} $3=="gene" && $1!="ChrUnknown" {
    if (match($9, /Name=[^;]+/))
       print $1, $4-1, $5, substr($9, RSTART+5, RLENGTH-5)
}' ${dir}/iwgsc_refseqv2.1_annotation_200916_HC.gff3 | sort -k1,1 -k2,2n > HC_genes.bed