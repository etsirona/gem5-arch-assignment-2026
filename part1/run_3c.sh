#!/bin/bash
# Ερώτημα 3γ: επίδραση συχνότητας CPU και τεχνολογίας μνήμης
cd ~/gem5
P=~/arch-assignment/part1/myprog_arm
R=~/arch-assignment/part1/results
for cpu in TimingSimpleCPU MinorCPU; do
  # αλλάζει μόνο η συχνότητα
  for f in 1GHz 4GHz; do
    ./build/ARM/gem5.opt -d $R/3c_${cpu}_${f} configs/deprecated/example/se.py \
      --cpu-type=$cpu --caches --cpu-clock=$f -c $P -o "28093" > /dev/null 2>&1 &
  done
  # αλλάζει μόνο η μνήμη
  for m in DDR3_2133_8x8 LPDDR3_1600_1x32; do
    ./build/ARM/gem5.opt -d $R/3c_${cpu}_${m} configs/deprecated/example/se.py \
      --cpu-type=$cpu --caches --mem-type=$m -c $P -o "28093" > /dev/null 2>&1 &
  done
done
wait
grep -E "^simSeconds|cpu.cpi " $R/3c_*/stats.txt $R/sum_*/stats.txt
