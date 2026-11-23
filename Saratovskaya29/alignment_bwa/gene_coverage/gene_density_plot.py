import pandas as pd, matplotlib.pyplot as plt
from pathlib import Path
from datetime import datetime

def plot_gene_density(CHR, Chr_name, BED, output_dir):
    """
    Plot gene density along one chromosome.

    CHR       : chromosome accession
    Chr_name  : chromosome label
    BED       : gene density BED file
    """

    # Load gene density data
    df = pd.read_csv( BED, sep="\t", header=None, names=["chrom", "start", "end", "gene_count"])

    # Select chromosome
    df = df[df["chrom"] == CHR].copy()

    if df.empty:
        print(f"WARNING: No data found for chromosome {Chr_name} ({CHR})")
        return

    # Convert coordinates to Mb
    df["start_mb"] = df["start"] / 1e6
    df["end_mb"] = df["end"] / 1e6

    # Calculate genes per Mb
    df["window_mb"] = (df["end"] - df["start"]) / 1e6
    df["genes_per_mb"] = df["gene_count"] / df["window_mb"]

    # Create plot
    fig, ax = plt.subplots(figsize=(18, 5))

    ax.bar(df["start_mb"], df["genes_per_mb"], width=df["window_mb"], align="edge", color="#2E86C1", edgecolor="black", linewidth=0.4)

    ax.set_xlabel(f"Chromosome {Chr_name} position (Mb)")
    ax.set_ylabel("Gene density (genes per Mb)")
    ax.set_title(f"Gene density along chromosome {Chr_name}")
    ax.set_xlim(0, df["end_mb"].max())
    ax.set_ylim(0, df["genes_per_mb"].max() * 1.1)

    plt.tight_layout()

    # Save figure
    output_file = Path(output_dir) / (f"Wheat_{Chr_name}_gene-density.png")
    fig.savefig(output_file, dpi=300, bbox_inches="tight")
    plt.close(fig)

    print(f"Saved: {output_file}")

    # logarithmic Y-axis
    fig, ax = plt.subplots(figsize=(18, 5))
    ax.bar(df["start_mb"], df["genes_per_mb"], width=df["window_mb"], align="edge", color="#2E86C1", edgecolor="black", linewidth=0.4)
    ax.set_xlabel(f"Chromosome {Chr_name} position (Mb)")
    ax.set_ylabel("Gene density (logtransformed genes per Mb)")
    ax.set_title(f"Gene density along chromosome {Chr_name}")
    ax.set_xlim(0, df["end_mb"].max())
    ax.set_yscale("log")

    plt.tight_layout()
    # Save figure
    output_file = Path(output_dir) / (f"Wheat_{Chr_name}_gene-density_log.png")
    fig.savefig(output_file, dpi=300, bbox_inches="tight")
    plt.close(fig)

    print(f"Saved: {output_file}")


# --------------------------------------------------
# Main script
# --------------------------------------------------
# divide every chromosome into consecutive, non-overlapping windows.
# 1 Mb windows across the genome (chrlen = chromosome name + length): bedtools makewindows -g chrlen -w 1000000 > windows_1mb.bed
# genes per window (how many genes overlap each genomic window): bedtools intersect -a windows_1mb.bed -b genes.bed -c > gene_density_1mb.bed

# Input files and directories
chromosome_list = Path("./illumina_bwa/chromosomes.txt")
BED = Path("./illumina_bwa/gene_density_1mb.bed")
output_dir = Path("./illumina_bwa/gene_density_plots")

# Create output directory if necessary
output_dir.mkdir(parents=True, exist_ok=True)

print("Start time:", datetime.now().strftime("%Y/%m/%d--%H:%M"))

# Read chromosome list
chromosomes = pd.read_csv(chromosome_list, sep=r"\s+", header=None, names=["CHR", "chromosome", "Chr_name"])

# Process every chromosome
for _, row in chromosomes.iterrows():

    CHR = row["CHR"]
    Chr_name = row["Chr_name"]

    print("\n----------------------------------------")
    print(f"Processing chromosome: {Chr_name}")
    print(f"Accession: {CHR}")
    print("----------------------------------------")

    try:
        plot_gene_density(CHR=CHR, Chr_name=Chr_name, BED=BED, output_dir=output_dir)

    except Exception as e:
        print(f"ERROR: Failed for chromosome {Chr_name}: {e}")

print("\nFinish time:", datetime.now().strftime("%Y/%m/%d--%H:%M"))

