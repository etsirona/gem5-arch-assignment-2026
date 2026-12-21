# plot_step1.py - Γραφήματα Μέρους 2, ερώτημα 2 (διαβάζει το step1.csv)
import csv
import matplotlib
matplotlib.use("Agg")                      # σώζει σε αρχείο, χωρίς παράθυρο
import matplotlib.pyplot as plt

rows = list(csv.DictReader(open("step1.csv")))   # διάβασμα του CSV
names = [r["run"] for r in rows]                 # ονόματα benchmarks
col = lambda k: [float(r[k]) for r in rows]      # μία στήλη ως αριθμοί

fig, ax = plt.subplots(2, 2, figsize=(11, 8))    # 4 γραφήματα σε πλέγμα 2x2

ax[0,0].bar(names, [t*1000 for t in col("simSeconds")])
ax[0,0].set_title("Χρόνος εκτέλεσης (ms, εξομοιωμένος)")

ax[0,1].bar(names, col("cpi"))
ax[0,1].set_title("CPI")

w = 0.27                                          # πλάτος μπάρας για ομαδοποίηση
x = range(len(names))
for i, (k, lbl) in enumerate([("l1d_miss","L1D"), ("l1i_miss","L1I"), ("l2_miss","L2")]):
    ax[1,0].bar([p + (i-1)*w for p in x], [v*100 for v in col(k)], w, label=lbl)
ax[1,0].set_xticks(list(x), names)
ax[1,0].set_title("Miss rate (%)"); ax[1,0].legend()

ax[1,1].bar(names, col("l2_mpki"))
ax[1,1].set_title("L2 misses ανά 1000 εντολές (MPKI)")

for a in ax.flat: a.tick_params(axis="x", rotation=20)
fig.suptitle("Μέρος 2 - Βήμα 1: MinorCPU, 10^8 εντολές")
fig.tight_layout()
fig.savefig("step1.png", dpi=120)
print("saved step1.png")
