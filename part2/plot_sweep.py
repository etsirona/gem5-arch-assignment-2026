# plot_sweep.py - Μέρος 2, Βήμα 2, ερώτημα 2: επίδραση κάθε παραμέτρου στο CPI
# Διαβάζει το sweep.csv (γραμμές <benchmark>_<ρύθμιση>, μαζί με <benchmark>_BASE)
import csv
import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt

cpi = {r["run"]: float(r["cpi"]) for r in csv.DictReader(open("sweep.csv"))}

# Για κάθε παράμετρο: (τίτλος, [(ετικέτα τιμής, όνομα ρύθμισης)]) - BASE = προεπιλογή
params = [
    ("Μέγεθος γραμμής (B)", [("32", "line32"), ("64", "BASE"), ("128", "line128"), ("256", "line256")]),
    ("L1D μέγεθος", [("32K", "l1d32k"), ("64K", "BASE"), ("128K", "l1d128k")]),
    ("L1D associativity", [("1", "l1da1"), ("2", "BASE"), ("4", "l1da4"), ("8", "l1da8")]),
    ("L2 μέγεθος", [("512K", "l2_512k"), ("1M", "l2_1M"), ("2M", "BASE"), ("4M", "l2_4M")]),
    ("L2 associativity", [("2", "l2a2"), ("4", "l2a4"), ("8", "BASE"), ("16", "l2a16")]),
    ("L1I μέγεθος", [("16K", "l1i16k"), ("32K", "BASE"), ("64K", "l1i64k")]),
]

fig, axes = plt.subplots(2, 3, figsize=(14, 8), sharey=True)
for ax, (title, vals) in zip(axes.flat, params):
    x = [v[0] for v in vals]
    for bench, marker in [("jacobi2d", "o-"), ("gapbs_pr", "s-")]:
        y = [cpi.get(f"{bench}_{v[1]}") for v in vals]
        ax.plot(x, y, marker, label=bench)
    ax.set_title(title); ax.set_ylabel("CPI"); ax.grid(alpha=0.3)
axes.flat[0].legend()
fig.suptitle("Μέρος 2 - Βήμα 2: επίδραση κάθε παραμέτρου (οι υπόλοιπες στη βάση)")
fig.tight_layout()
fig.savefig("sweep.png", dpi=120)
print("saved sweep.png")
