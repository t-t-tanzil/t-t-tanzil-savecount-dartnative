"""Median and p90 of each numeric column of a bench CSV."""
import csv, statistics, sys

def pct(xs, p):
    xs = sorted(xs)
    k = (len(xs) - 1) * p
    lo, hi = int(k), min(int(k) + 1, len(xs) - 1)
    return xs[lo] + (xs[hi] - xs[lo]) * (k - lo)

rows = list(csv.DictReader(open(sys.argv[1])))
for col in rows[0]:
    if col == "run":
        continue
    xs = [float(r[col]) for r in rows if r[col]]
    if xs:
        print(f"{col}: n={len(xs)} median={statistics.median(xs):.1f} p90={pct(xs, .9):.1f}")
