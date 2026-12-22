
Lib="L1"
CHR="NC_057794.1[[:space:]]"
Chr_name="1A"
PREFIX=./illumina_bwa/mosdepth/Wheat_500_${Lib}

grep $CHR ${PREFIX}.mosdepth.summary.txt | awk '{printf "chr1A mean depth: %.1fx  (min: %sx  max: %sx)", $4, $5, $6}'

#Common Reasons for Very High Coverage (single-locus pileups: rDNA/tandem-repeat clusters and organellar-DNA insertions in the reference)

#• Repetitive Regions & Copy Number Variations: Reads from transposable elements, centromeres, telomeres, or tandem repeats can stack up on a single reference locus if multi-mapping isn't strictly filtered.
#• PCR Duplicates: Over-amplification during library prep can cause identical reads to pile up at the exact same start and end coordinates.
#• Mitochondrial or Plastid DNA: Cells contain hundreds to thousands of copies of organellar DNA per nuclear genome, leading to massive coverage spikes compared to chromosomal DNA.


# % bases at each depth threshold
echo "=== Coverage Breadth ==="
zcat ${PREFIX}.quantized.bed.gz | awk '
{
    len = $3 - $2; total += len
    split($4, depth, ":")

    if (depth[1] >= 10) ge10 += len
    if (depth[1] >= 20) ge20 += len
    if (depth[1] >= 30) ge30 += len
}
END {
    printf "Bases >=10x: %.1f%%\n", ge10/total*100
    printf "Bases >=20x: %.1f%%\n", ge20/total*100
    printf "Bases >=30x: %.1f%%\n", ge30/total*100
}'

