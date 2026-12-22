# plot_speed.py - Μέρος 3.2: ρυθμός εξομοίωσης (εντολές/s), λογαριθμικός άξονας
import csv, matplotlib
matplotlib.use("Agg"); import matplotlib.pyplot as plt
INSTS = 168677872            # πλήθος εντολών του sum(1000*N) από το libinsn
rows = [r for r in csv.DictReader(open("speed.csv")) if "jacobi" not in r["tool"]]
names = [r["tool"].replace("gem5_", "gem5 ").replace("qemu_", "QEMU ") for r in rows]
rate = [INSTS / float(r["seconds"]) for r in rows]
plt.figure(figsize=(9, 5)); plt.bar(names, rate, color=["tab:green"]*3 + ["tab:blue"]*4)
plt.yscale("log"); plt.ylabel("Εντολές / δευτερόλεπτο (host)")
for i, v in enumerate(rate): plt.text(i, v*1.15, f"{v:.1e}", ha="center", fontsize=8)
plt.xticks(rotation=25); plt.title("Ταχύτητα εξομοίωσης: QEMU έναντι gem5")
plt.tight_layout(); plt.savefig("speed.png", dpi=120); print("saved speed.png")
