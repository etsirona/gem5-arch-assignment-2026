#!/bin/bash
# Μέρος 2, Βήμα 2 - Γύρος 3: φθηνή L2 μαζί με μεγάλη γραμμή / μεγάλη L1D (κόστος/απόδοση)
cd ~/gem5; R=~/arch-assignment/part2/results_r3; B=cpu_benchmarks; mkdir -p $R
SE="configs/deprecated/example/se.py --cpu-type=MinorCPU --caches --l2cache -I 100000000"
JAC="-c $B/jacobi2d/src/jacobi2d"
GAP="-c $B/gapbs_pr/src/gapbs_pr -o '-f $B/gapbs_pr/data/graph.sg -n 2'"
while read -r b name opts; do
  [ -z "$b" ] && continue
  if [ "$b" = jacobi2d ]; then CMD=$JAC; else CMD=$GAP; fi
  while [ $(jobs -r | wc -l) -ge 6 ]; do wait -n; done        # το πολύ 6 μαζί
  eval nice -n 19 ./build/ARM/gem5.opt -d $R/${b}_$name $SE $opts $CMD > $R/${b}_$name.log 2>&1 &
done << 'LIST'
jacobi2d r3a --l2_size=512kB --cacheline_size=128
jacobi2d r3b --l2_size=512kB --cacheline_size=256
jacobi2d r3c --l2_size=512kB --cacheline_size=256 --l1i_size=16kB
gapbs_pr r3a --l2_size=512kB --l1d_size=128kB --cacheline_size=128
gapbs_pr r3b --l2_size=512kB --l1d_size=128kB --cacheline_size=256
gapbs_pr r3c --l2_size=256kB --l1d_size=128kB --cacheline_size=256
gapbs_pr r3d --l2_size=512kB --l1d_size=128kB --cacheline_size=256 --l1i_size=16kB
LIST
wait; echo "R3 DONE"
