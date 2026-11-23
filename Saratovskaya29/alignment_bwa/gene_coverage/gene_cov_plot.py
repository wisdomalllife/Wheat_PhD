import pandas as pd, numpy as np, matplotlib.pyplot as plt
import sys

Lib = sys.argv[1]
CHR = sys.argv[2]
Chr_name = sys.argv[3]
Chr_len = float(sys.argv[4]) / 1e6

# for testing
#Lib="L1"
#CHR="NC_057794.1"
#Chr_name="1A"
#Chr_len=598
# -----------

#BED=f"illumina_bwa/mosdepth/cluster_cov_{Lib}_1mb.regions.bed.gz"
#size="1Mb"
BED=f"illumina_bwa/mosdepth/cluster_cov_{Lib}.regions.bed.gz"
size="500kb"
# Load mosdepth windowed coverage
df = pd.read_csv(
    BED,
    sep="\t", header=None,
    names=["chrom", "start", "end", "depth"]
)
df = df[df["chrom"] == CHR].copy() # select chromosome

df["pos_mb"] = (df["start"] + df["end"]) / 2 / 1e6   # midpoint in Mb (1e6=1000000)


#		plot
fig, ax = plt.subplots(figsize=(14, 5))
# vertical lines to show individual clusters
ax.vlines(df["pos_mb"], ymin=0, ymax=df["depth"], color="#2E86C1", linewidth=1, alpha=1)

ax.set_xlabel(f"Chromosome {Chr_name} position (Mb)")
ax.set_ylabel("Coverage depth (×)")
ax.set_title(f"chr {Chr_name} Coverage for gene clusters {size}")
ax.set_xlim(0, Chr_len)
ax.set_ylim(0, min(df["depth"].max() * 1.1, 80))

plt.tight_layout()
plt.savefig(f"illumina_bwa/mosdepth/Wheat_{Lib}_{Chr_name}_{size}_cluster-coverage.png", dpi=300, bbox_inches="tight")
print(f"Coverage plot saved.")

fig, ax = plt.subplots(figsize=(18, 5))
# actual genomic extent of each cluster
for _, row in df.iterrows():
    ax.hlines(y=row["depth"], xmin=row["start"] / 1e6, xmax=row["end"] / 1e6, color="#2E86C1", linewidth=3)

ax.set_xlabel(f"Chromosome {Chr_name} position (Mb)")
ax.set_ylabel("Coverage depth (×)")
ax.set_title(f"chr {Chr_name} Coverage across gene clusters {size}")
ax.set_xlim(0, Chr_len)

plt.tight_layout()
plt.savefig(f"illumina_bwa/mosdepth/Wheat_{Lib}_{Chr_name}_{size}_cluster_genomic_intervals-coverage.png", dpi=300, bbox_inches="tight")
print(f"Coverage plot2 saved.")
