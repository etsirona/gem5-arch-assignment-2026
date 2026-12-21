#!/bin/bash
# Μέρος 2, Βήμα 2: ένας παράγοντας τη φορά, από το βασικό σύστημα
# Βάση: L1I 32kB/2, L1D 64kB/2, L2 2MB/8, line 64 (ήδη στο results/)
cd ~/gem5; R=~/arch-assignment/part2/results_sweep; B=cpu_benchmarks; mkdir -p $R
SE="configs/deprecated/example/se.py --cpu-type=MinorCPU --caches --l2cache -I 100000000"
declare -A CMD=(
 [jacobi2d]="-c $B/jacobi2d/src/jacobi2d"
 [gapbs_pr]="-c $B/gapbs_pr/src/gapbs_pr -o '-f $B/gapbs_pr/data/graph.sg -n 2'" )
CFGS="line32:--cacheline_size=32 line128:--cacheline_size=128 line256:--cacheline_size=256
l1d32k:--l1d_size=32kB l1d128k:--l1d_size=128kB
l1da1:--l1d_assoc=1 l1da4:--l1d_assoc=4 l1da8:--l1d_assoc=8
l2_512k:--l2_size=512kB l2_1M:--l2_size=1MB l2_4M:--l2_size=4MB
l2a2:--l2_assoc=2 l2a4:--l2_assoc=4 l2a16:--l2_assoc=16
l1i16k:--l1i_size=16kB l1i64k:--l1i_size=64kB"
for b in jacobi2d gapbs_pr; do for c in $CFGS; do
  name=${b}_${c%%:*}; opt=${c#*:}
  while [ $(jobs -r | wc -l) -ge 8 ]; do wait -n; done   # το πολύ 8 μαζί
  eval ./build/ARM/gem5.opt -d $R/$name $SE $opt ${CMD[$b]} > $R/$name.log 2>&1 &
done; done
wait; echo "SWEEP DONE"
