#!/bin/bash
# Μέρος 2, Βήμα 1: τα 5 benchmarks, MinorCPU + L1/L2, 10^8 εντολές, παράλληλα
cd ~/gem5
R=~/arch-assignment/part2/results; B=cpu_benchmarks
SE="configs/deprecated/example/se.py --cpu-type=MinorCPU --caches --l2cache -I 100000000"
run() { name=$1; shift
  /usr/bin/time -f "$name: %e s" ./build/ARM/gem5.opt -d $R/$name $SE "$@" > $R/$name.log 2>&1 & }
mkdir -p $R
run bzip2    -c $B/bzip2/src/bzip2_bench   -o "$B/bzip2/data/input.mixed"
run gapbs_pr -c $B/gapbs_pr/src/gapbs_pr   -o "-f $B/gapbs_pr/data/graph.sg -n 2"
run sha      -c $B/sha/src/sha             -o "$B/sha/data/input_large.asc $B/sha/data/input_large.asc"
run qsort    -c $B/qsort/src/qsort_large   -o "$B/qsort/data/input_large.dat"
run jacobi2d -c $B/jacobi2d/src/jacobi2d
wait
tail -n1 $R/*.log
