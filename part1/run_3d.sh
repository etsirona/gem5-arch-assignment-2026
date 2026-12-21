#!/bin/bash
# Ερώτημα 3δ: simInsts = a*N + b, για -O2 και -O0 (MinorCPU)
cd ~/gem5
D=~/arch-assignment/part1; R=$D/results
for n in 28093 56186 112372; do              # N, 2N, 4N
  for opt in O2 O0; do
    bin=$D/myprog_arm; [ $opt = O0 ] && bin=$D/myprog_arm_O0
    ./build/ARM/gem5.opt -d $R/3d_${opt}_$n configs/deprecated/example/se.py \
      --cpu-type=MinorCPU --caches -c $bin -o "$n" > /dev/null 2>&1 &
  done
done
./build/ARM/gem5.opt -d $R/3d_hello configs/deprecated/example/se.py \
  --cpu-type=MinorCPU --caches -c $D/hello_arm > /dev/null 2>&1 &
wait
grep -E "^simInsts|cpu.cpi " $R/3d_*/stats.txt

