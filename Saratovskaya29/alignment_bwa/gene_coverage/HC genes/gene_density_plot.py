import pandas as pd, matplotlib.pyplot as plt
from pathlib import Path
from datetime import datetime

def plot_gene_density(CHR, BED, output_dir):
    """
    Plot gene density along one chromosome.
    CHR       : chromosome accession
    BED       : gene density BED file
    """

    # Load gene density data
    df = pd.read_csv( BED, sep="\t", header=None, names=["chrom", "start", "end", "gene_count"])

    # Select chromosome
    df = df[df["chrom"] == CHR].copy()

    if df.empty:
        print(f"WARNING: No data found for chromosome {CHR}")
        return

    # Convert coordinates to Mb
    df["start_mb"] = df["start"] / 1e6
    df["end_mb"] = df["end"] / 1e6

    # Create plot
    fig, ax = plt.subplots(figsize=(18, 5))

    ax.bar(df["start_mb"], df["gene_count"], width=1, align="edge", color="#2E86C1", edgecolor="black", linewidth=0.4)

    ax.set_xlabel(f"Chromosome {CHR} position (Mb)")
    ax.set_ylabel("Gene density (genes per Mb)")
    ax.set_title(f"Gene density along chromosome {CHR}")
    ax.set_xlim(0, df["start_mb"].max()+1)
    ax.set_ylim(0, df["gene_count"].max() * 1.1)

    plt.tight_layout()

    # Save figure
    output_file = Path(output_dir) / (f"Wheat_{CHR}_gene-density.png")
    fig.savefig(output_file, dpi=300, bbox_inches="tight")
    plt.close(fig)

    print(f"Saved: {output_file}")

    # logarithmic Y-axis
    fig, ax = plt.subplots(figsize=(18, 5))
    ax.bar(df["start_mb"], df["gene_count"], width=1, align="edge", color="#2E86C1", edgecolor="black", linewidth=0.4)
    ax.set_xlabel(f"Chromosome {CHR} position (Mb)")
    ax.set_ylabel("Gene density (logtransformed genes per Mb)")
    ax.set_title(f"Gene density along chromosome {CHR}")
    ax.set_xlim(0, df["start_mb"].max()+1)
    ax.set_yscale("log")

    plt.tight_layout()
    # Save figure
    output_file = Path(output_dir) / (f"Wheat_{CHR}_gene-density_log.png")
    fig.savefig(output_file, dpi=300, bbox_inches="tight")
    plt.close(fig)

    print(f"Saved: {output_file}")


# --------------------------------------------------
# Main script
# --------------------------------------------------
# divide every chromosome into consecutive, non-overlapping windows.
# 1 Mb windows across the genome (chrlen = chromosome name + length): bedtools makewindows -g URGIchrlen -w 1000000 > windows_1mb.bed
# genes per window (how many genes overlap each genomic window): bedtools intersect -a windows_1mb.bed -b HC_genes.bed -c > gene_density_1mb.bed

# Input files and directories
chromosome_list = Path("./chromosomes_URGI.txt")
BED = Path("./gene_density_1mb.bed")
output_dir = Path("./gene_density_plots")

# Create output directory if necessary
output_dir.mkdir(parents=True, exist_ok=True)

print("Start time:", datetime.now().strftime("%Y/%m/%d--%H:%M"))

# Read chromosome list
chromosomes = pd.read_csv(chromosome_list, sep=r"\s+", header=None, names=["CHR"])

# Process every chromosome
for _, row in chromosomes.iterrows():

    CHR = row["CHR"]

    print("\n----------------------------------------")
    print(f"Processing chromosome: {CHR}")
    print("----------------------------------------")

    try:
        plot_gene_density(CHR=CHR, BED=BED, output_dir=output_dir)

    except Exception as e:
        print(f"ERROR: Failed for chromosome {CHR}: {e}")

print("\nFinish time:", datetime.now().strftime("%Y/%m/%d--%H:%M"))
