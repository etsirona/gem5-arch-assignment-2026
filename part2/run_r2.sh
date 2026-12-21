#!/bin/bash
# Μέρος 2, Βήμα 2 - Γύρος 2: συνδυασμοί των καλύτερων τιμών + "γόνατο" L2 για jacobi2d
# Μορφή κάθε γραμμής: <benchmark> <όνομα> <επιλογές se.py>
cd ~/gem5; R=~/arch-assignment/part2/results_r2; B=cpu_benchmarks; mkdir -p $R
SE="configs/deprecated/example/se.py --cpu-type=MinorCPU --caches --l2cache -I 100000000"
JAC="-c $B/jacobi2d/src/jacobi2d"
GAP="-c $B/gapbs_pr/src/gapbs_pr -o '-f $B/gapbs_pr/data/graph.sg -n 2'"
while read -r b name opts; do
  [ -z "$b" ] && continue
  if [ "$b" = jacobi2d ]; then CMD=$JAC; else CMD=$GAP; fi
  while [ $(jobs -r | wc -l) -ge 6 ]; do wait -n; done        # το πολύ 6 μαζί
  eval nice -n 19 ./build/ARM/gem5.opt -d $R/${b}_$name $SE $opts $CMD > $R/${b}_$name.log 2>&1 &
done << 'LIST'
jacobi2d L2_3M_a12 --l2_size=3MB --l2_assoc=12
jacobi2d c1 --cacheline_size=128 --l2_size=4MB
jacobi2d c2 --cacheline_size=256 --l2_size=4MB
jacobi2d c3 --cacheline_size=256 --l2_size=4MB --l1d_size=128kB
gapbs_pr c1 --l1d_size=128kB --cacheline_size=128
gapbs_pr c2 --l1d_size=128kB --cacheline_size=256
gapbs_pr c3 --l1d_size=128kB --l1d_assoc=4 --cacheline_size=256
gapbs_pr c4 --l1d_size=128kB --l1d_assoc=8 --cacheline_size=256
gapbs_pr c5 --l1d_size=128kB --l1d_assoc=4 --cacheline_size=256 --l2_size=4MB
LIST
wait; echo "R2 DONE"
