# plot_mystery.py - Μέρος 4.1: γραφήματα από τα sweeps (W, s, k)
import csv, matplotlib
matplotlib.use("Agg"); import matplotlib.pyplot as plt
rd = lambda f: [{k: int(v) for k, v in r.items()} for r in csv.DictReader(open(f))]
fig, ax = plt.subplots(1, 3, figsize=(16, 4.8))
W = rd("sweep_W.csv")
ax[0].plot([r["size"] // 1024 for r in W], [max(r["p1_misses"], 1) for r in W], "o-", ms=3)
ax[0].set_xlabel("Μέγεθος L1D (KiB) - 16 sets, γραμμή 64 B"); ax[0].set_ylabel("Misses φάσης 1")
ax[0].set_title("(A) W: γόνατο όταν cache ≥ W"); ax[0].set_yscale("log"); ax[0].grid(alpha=.3)
S = rd("sweep_s.csv")
ax[1].plot([r["blk"] for r in S], [r["p1_misses"] for r in S], "s-")
ax[1].set_xscale("log", base=2); ax[1].set_xlabel("Μέγεθος γραμμής (B) - L1D 16 KiB 4-way")
ax[1].set_ylabel("Misses φάσης 1"); ax[1].set_title("(B) s: μισοποίηση ήδη από 8 B ⇒ s = 8"); ax[1].grid(alpha=.3)
for f, lbl in [("sweep_k_sets64.csv", "64 sets"), ("sweep_k_sets512.csv", "512 sets")]:
    K = rd(f); ax[2].plot([r["assoc"] for r in K], [r["p2_misses"] for r in K], "o-", label=lbl)
ax[2].set_xlabel("Associativity L1D (γραμμή 64 B)"); ax[2].set_ylabel("Misses φάσης 2")
ax[2].set_title("(C) k: γόνατο όταν assoc ≥ k"); ax[2].legend(); ax[2].grid(alpha=.3)
fig.suptitle("Μέρος 4 - mystery_aarch64 (ΑΕΜ 11489): sweeps με QEMU libcache")
fig.tight_layout(); fig.savefig("mystery_sweeps.png", dpi=120); print("saved mystery_sweeps.png")
