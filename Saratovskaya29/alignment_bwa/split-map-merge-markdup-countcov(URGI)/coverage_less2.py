import pandas as pd, numpy as np, matplotlib.pyplot as plt

Lib="L1"
BED=f"Wheat_whioutMT-CP_markdup_1000000.{Lib}.regions.bed.gz"

# Load mosdepth windowed coverage
df_1mb = pd.read_csv(BED, sep="\t", header=None, names=["chr", "start", "end", "depth"])

# Identify bins with mean coverage below 2.3x
low_cov = df_1mb[df_1mb["depth"] < 2.3].copy()

# Sort by genomic position
low_cov = low_cov.sort_values(["chr", "start"])

# Identify where a new interval should begin (boolean values)
# (check if chromosome changed and the current window start exactly where the previous window ends)
# (shift() lets compare each row with the previous row: shift() moves the values in a column down by one row)
low_cov["new_interval"] = (
    (low_cov["chr"] != low_cov["chr"].shift()) |
    (low_cov["start"] != low_cov["end"].shift())
)

# Assign an interval ID (cumsum() adds 1 every time it encounters a new interval)
low_cov["interval_id"] = low_cov["new_interval"].cumsum()

# Merge adjacent low-coverage bins
low_cov_intervals = (low_cov.groupby(["chr", "interval_id"], as_index=False)
    .agg(start=("start", "min"),end=("end", "max"),min_depth=("depth", "min"),mean_depth=("depth", "mean")))

# Calculate interval length
low_cov_intervals["length"] = (low_cov_intervals["end"] - low_cov_intervals["start"])

# limit the number of decimal places
low_cov_intervals[["mean_depth", "min_depth"]] = (low_cov_intervals[["mean_depth", "min_depth"]].round(2))

# Arrange the columns
low_cov_intervals = low_cov_intervals[["chr", "start", "end", "length","mean_depth", "min_depth"]]

# Save results
low_cov_intervals.to_csv( f"Wheat.{Lib}_coverage-2.3_intervals.tsv", sep="\t", index=False)
