import pandas as pd, numpy as np, matplotlib.pyplot as plt
import sys
from pathlib import Path

#size="500kb"
size="1mb"
Low_cov_threshold = 2.3

# Input files and directories
chromosome_list = "./URGIchrlen"
BED = f"./mosdepth/HC.cluster_cov_L1_{size}.regions.bed.gz"
Low_cov_file = "Wheat.L1_coverage-2.3_intervals.tsv"
output_dir = Path("./gene_coverage_plots")

# Create output directory if necessary
output_dir.mkdir(parents=True, exist_ok=True)

chromosomes = pd.read_csv(chromosome_list, sep=r"\s+", header=None, names=["chr_name", "chr_len"])
df = pd.read_csv(BED,sep="\t",header=None,names=["chrom", "start", "end", "depth"])
low_cov = pd.read_csv(Low_cov_file,sep="\t")
low_cov["pos_mb"] = ((low_cov["start"] + low_cov["end"]) / 2 / 1e6)

print(f"\nStart time: {pd.Timestamp.now()}")

for _, row in chromosomes.iterrows():

    CHR = row["chr_name"]
    Len = row["chr_len"] / 1e6
    if pd.isna(CHR):
        continue

    print("\n----------------------------------------")
    print(f"Processing chromosome: {CHR}")
    print("----------------------------------------")

    # SELECT CHROMOSOME
    df_chr = df[df["chrom"] == CHR].copy()
    low_chr = low_cov[low_cov["chr"] == CHR].copy()

    if df_chr.empty:
        print(f"WARNING: No coverage data for {CHR}")
        continue

    #   plot (actual genomic extent of each cluster)
    fig, ax = plt.subplots(figsize=(18, 5))

    for _, row in df_chr.iterrows():
        ax.hlines(y=row["depth"], xmin=row["start"] / 1e6, xmax=row["end"] / 1e6, color="#2E86C1", linewidth=3)

    ax.set_xlabel(f"Chromosome {CHR} position (Mb)")
    ax.set_ylabel("Coverage depth (×)")
    ax.set_title(f"{CHR} Coverage across gene clusters {size}")
    ax.set_xlim(0, Len)
    ax.set_ylim(0, df_chr["depth"].max() * 1.1)

    if not low_chr.empty:
        ax.scatter(low_chr["pos_mb"],np.zeros(len(low_chr)),color="red",s=18,marker="o",zorder=5,label=f"Low coverage (<{Low_cov_threshold}×)",clip_on=False)
    #ax.scatter(low_chr["pos_mb"],np.full(len(low_chr), np.mean(plt.ylim())),color="red",s=18,marker="o",zorder=5,label=f"Low coverage (<{Low_cov_threshold}×)",clip_on=False)

    #ax.legend(fontsize=9, loc="upper right")
    plt.tight_layout()
    plt.savefig(output_dir/f"Wheat_HC_{CHR}_{size}_cluster_coverage.png", dpi=300, bbox_inches="tight")
    plt.close(fig)
    print(f"plot saved.")

print(f"\nFinish time: {pd.Timestamp.now()}")
print("plots complete")

