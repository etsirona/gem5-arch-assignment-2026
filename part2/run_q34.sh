#!/bin/bash
# Μέρος 2, ερωτήματα 3 (συχνότητα) και 4 (μνήμη)
cd ~/gem5; R=~/arch-assignment/part2/results_q34; B=cpu_benchmarks; mkdir -p $R
SE="configs/deprecated/example/se.py --cpu-type=MinorCPU --caches --l2cache -I 100000000"
for f in 1GHz 2.75GHz 4GHz; do
  ./build/ARM/gem5.opt -d $R/jacobi2d_$f $SE --cpu-clock=$f -c $B/jacobi2d/src/jacobi2d > /dev/null 2>&1 &
  ./build/ARM/gem5.opt -d $R/sha_$f $SE --cpu-clock=$f -c $B/sha/src/sha \
    -o "$B/sha/data/input_large.asc $B/sha/data/input_large.asc" > /dev/null 2>&1 &
done
./build/ARM/gem5.opt -d $R/jacobi2d_DDR3_2133 $SE --mem-type=DDR3_2133_8x8 \
  -c $B/jacobi2d/src/jacobi2d > /dev/null 2>&1 &
wait; echo "Q3/Q4 DONE"
