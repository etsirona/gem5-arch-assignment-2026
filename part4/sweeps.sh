#!/bin/bash
# Μέρος 4.1: sweeps με το libcache του QEMU για να βρούμε W, s, k του mystery
# Φάση 1 = load 0x400910 (σειριακή σάρωση), φάση 2 = load 0x400a10 (conflict set)
M=~/gem5/mystery_aarch64; AEM=11489
cd ~/arch-assignment/part4; mkdir -p logs
P1=0x400910; P2=0x400a10
# run <όνομα> <size> <assoc> <blk>  -> τυπώνει size,assoc,blk,misses_φάσης1,misses_φάσης2
run() {
  log=logs/$1.log
  qemu-aarch64 -plugin $QEMU_PLUGINS/libcache.so,dcachesize=$2,dassoc=$3,dblksize=$4,limit=40 \
    -d plugin -D $log $M $AEM > /dev/null
  m1=$(awk -F', ' -v a=$P1 '$1==a{print $2}' $log); m2=$(awk -F', ' -v a=$P2 '$1==a{print $2}' $log)
  echo "$2,$3,$4,${m1:-0},${m2:-0}"
}

# (A) W: 16 sets x 64 B, assoc 32..512 => μέγεθος 32..512 KiB ανά 8 KiB (ψηλό assoc => χωρίς conflicts)
echo "size,assoc,blk,p1_misses,p2_misses" > sweep_W.csv
for a in $(seq 32 8 512); do run W_$a $((16*a*64)) $a 64 >> sweep_W.csv; done

# (B) s: μικρή cache (16 KiB, 4-way) << W, μεταβάλλουμε τη γραμμή 8..1024 B
echo "size,assoc,blk,p1_misses,p2_misses" > sweep_s.csv
for b in 8 16 32 64 128 256 512 1024; do run s_$b 16384 4 $b >> sweep_s.csv; done

# (C) k: σταθερά sets (64 και 512), γραμμή 64 B, assoc 1..16
for sets in 64 512; do
  echo "size,assoc,blk,p1_misses,p2_misses" > sweep_k_sets$sets.csv
  for a in $(seq 1 16); do run k${sets}_$a $((sets*a*64)) $a 64 >> sweep_k_sets$sets.csv; done
done
echo "SWEEPS DONE"
