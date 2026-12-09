import pandas as pd, numpy as np, matplotlib.pyplot as plt
import sys
from pathlib import Path

# SETTINGS

Lib = "L1"
CHROMOSOME_LIST = "../illumina_bwa/chromosomes_URGI.txt"
BED = f"Wheat_whioutMT-CP_markdup_500.{Lib}.regions.bed.gz"
LOW_COV_FILE = f"Wheat.{Lib}_coverage-2.3_intervals.tsv"
OUTPUT_DIR = Path("coverage")
DISPLAY_BIN_SIZE = 1000000  # 1 Mb
LOW_COV_THRESHOLD = 2.3

# LOAD CHROMOSOME LIST
chromosomes = pd.read_csv(CHROMOSOME_LIST, sep=r"\s+", header=None, names=["chr_name"])

# LOAD MOSDEPTH COVERAGE
df = pd.read_csv(BED,sep="\t",header=None,names=["chrom", "start", "end", "depth"])

# LOAD LOW-COVERAGE INTERVALS
low_cov = pd.read_csv(LOW_COV_FILE,sep="\t")

# Calculate midpoint of each interval in Mb
low_cov["pos_mb"] = ((low_cov["start"] + low_cov["end"]) / 2 / 1e6)

# CREATE OUTPUT DIRECTORY
OUTPUT_DIR.mkdir(parents=True, exist_ok=True)

# ============================================================
# PROCESS EACH CHROMOSOME

print(f"\nStart time: {pd.Timestamp.now()}")

for _, row in chromosomes.iterrows():

    CHR = row["chr_name"]
    if pd.isna(CHR):
        continue

    print("\n----------------------------------------")
    print(f"Processing chromosome: {CHR}")
    print("----------------------------------------")

    # SELECT CHROMOSOME
    df_chr = df[df["chrom"] == CHR].copy()

    if df_chr.empty:
        print(f"WARNING: No coverage data for {CHR}")
        continue

    # AGGREGATE 500 bp WINDOWS INTO 1 Mb DISPLAY BINS
    df_plot = (
        df_chr.assign(plot_bin=df_chr["start"] // DISPLAY_BIN_SIZE).groupby("plot_bin", as_index=False)
        .agg(start=("start", "min"), end=("end", "max"),depth=("depth", "mean")))

    df_plot["pos_mb"] = ((df_plot["start"] + df_plot["end"]) / 2 / 1e6)

    # COVERAGE STATISTICS
    mean_depth = df_chr.loc[df_chr["depth"] < 80, "depth"].mean()
    df_chr["window_length"] = df_chr["end"] - df_chr["start"]
    pct_ge20 = (df_chr.loc[df["depth"] >= 20, "window_length"].sum() / df_chr["window_length"].sum()) * 100 # Calculate percentage of genomic bases with depth ≥ 20
    pct_ge30 = (df_chr.loc[df["depth"] >= 30, "window_length"].sum() / df_chr["window_length"].sum()) * 100

    # SELECT LOW-COVERAGE INTERVALS
    low_chr = low_cov[low_cov["chr"] == CHR].copy()

    # --------------------------------------------------------
    # PLOT
    fig, ax = plt.subplots(figsize=(15, 4))

    # Coverage area
    ax.fill_between(df_plot["pos_mb"],df_plot["depth"],alpha=0.7,color="#2E86C1",label="Mean depth (1 Mb display bins)")

    # Mean coverage
    ax.axhline(mean_depth,color="#1A3C5E",ls="-",lw=1.5,label=f"Mean: {mean_depth:.1f}×")
    # Coverage thresholds
    ax.axhline(30,color="#0E7C5B",ls="--",lw=1.2,label="30×")
    ax.axhline(10,color="#D97706",ls=":",lw=1.0,label="10×")

    # ADD LOW-COVERAGE DOTS
    if not low_chr.empty:
        ax.scatter(low_chr["pos_mb"],np.zeros(len(low_chr)),color="red",s=18,marker="o",zorder=5,label=f"Low coverage (<{LOW_COV_THRESHOLD}×)",clip_on=False)

    # AXIS AND TITLE
    ax.set_xlabel(f"Chromosome {CHR} position (Mb)")
    ax.set_ylabel("Coverage depth (×)")
    ax.set_title(
        f"{CHR} Coverage — Mean: {mean_depth:.1f}×  |  "
        f"Bases ≥20×: {pct_ge20:.1f}%  |  Bases ≥30×: {pct_ge30:.1f}%")

    ax.set_xlim(0, df_plot["pos_mb"].max())
    ax.set_ylim(0, min(df_plot["depth"].max() + 20, 80))
    ax.legend(fontsize=9, loc="upper right")
    plt.tight_layout()

    # SAVE FIGURE
    output_file = (OUTPUT_DIR / f"Wheat_500_{Lib}_{CHR}_coverage.png")
    plt.savefig(output_file, dpi=150, bbox_inches="tight")
    plt.close(fig)

    print(f"Saved: {output_file}\n Mean: {mean_depth:.1f}× | ≥20×: {pct_ge20:.1f}% | ≥30×: {pct_ge30:.1f}%")

print(f"\nFinish time: {pd.Timestamp.now()}")
print("plots complete")

