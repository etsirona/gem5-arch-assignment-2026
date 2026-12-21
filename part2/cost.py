# cost.py - Μέρος 2, Βήμα 3: κόστος caches και δείκτες απόδοσης/κόστους
# Διαβάζει τα config.ini (μεγέθη, assoc, γραμμή) και τα stats.txt (CPI)
# όλων των εκτελέσεων jacobi2d / gapbs_pr και γράφει το cost.csv
import glob, math, os, configparser

K_L1, K_L2 = 10.0, 1.0      # κόστος ανά KB: η L1 ~10x ακριβότερη από την L2
A_ASSOC = 0.10              # +10% κόστος για κάθε διπλασιασμό του associativity
B_LINE = 0.05               # +5% για κάθε διπλασιασμό της γραμμής (πλατύτεροι δίαυλοι/fill)

def cache_cost(k, size_b, assoc, line):
    kb = size_b / 1024
    return k * kb * (1 + A_ASSOC * math.log2(assoc)) * (1 + B_LINE * math.log2(line / 64))

def cpi_of(stats):
    for l in open(stats):
        if l.startswith("system.cpu.cpi "):
            return float(l.split()[1])

rows = []
dirs = glob.glob("results/*/") + glob.glob("results_sweep/*/") + glob.glob("results_r2/*/") + glob.glob("results_r3/*/")
for d in sorted(dirs):
    name = os.path.basename(d.rstrip("/"))
    if not name.startswith(("jacobi2d", "gapbs_pr")) or not os.path.exists(d + "stats.txt"):
        continue
    cfg = configparser.ConfigParser(strict=False, interpolation=None)
    cfg.read(d + "config.ini")
    line = int(cfg["system"]["cache_line_size"])
    c = {}
    for sec in ["system.cpu.icache", "system.cpu.dcache", "system.l2"]:
        c[sec] = (int(cfg[sec]["size"]), int(cfg[sec]["assoc"]))
    cost = (cache_cost(K_L1, *c["system.cpu.icache"], line)
            + cache_cost(K_L1, *c["system.cpu.dcache"], line)
            + cache_cost(K_L2, *c["system.l2"], line))
    cpi = cpi_of(d + "stats.txt")
    bench = "jacobi2d" if name.startswith("jacobi2d") else "gapbs_pr"
    desc = (f"L1I {c['system.cpu.icache'][0]//1024}K/{c['system.cpu.icache'][1]} "
            f"L1D {c['system.cpu.dcache'][0]//1024}K/{c['system.cpu.dcache'][1]} "
            f"L2 {c['system.l2'][0]//1024}K/{c['system.l2'][1]} line {line}")
    rows.append((bench, name, desc, cpi, cost, cpi * cost, cpi**2 * cost))

with open("cost.csv", "w") as f:
    f.write("bench,run,config,cpi,cost,cpi_x_cost,cpi2_x_cost\n")
    for r in rows:
        f.write(",".join([r[0], r[1], r[2]] + [f"{v:.3f}" for v in r[3:]]) + "\n")

for bench in ["jacobi2d", "gapbs_pr"]:
    rb = [r for r in rows if r[0] == bench]
    for col, label in [(5, "CPI x Cost"), (6, "CPI^2 x Cost")]:
        print(f"\n=== {bench}: top 5 κατά {label}")
        for r in sorted(rb, key=lambda r: r[col])[:5]:
            print(f"{r[1]:22s} {r[2]:42s} CPI={r[3]:.2f} Cost={r[4]:7.0f} {label}={r[col]:9.0f}")
print("\nsaved cost.csv")
