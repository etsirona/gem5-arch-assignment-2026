#!/bin/bash
# Μέρος 4.3: κόστος σε CPI της φάσης 2 (assoc < k) και πρόταση L1D, MinorCPU + L2
cd ~/gem5; R=~/arch-assignment/part4/minor; mkdir -p $R
SE="configs/deprecated/example/se.py --cpu-type=MinorCPU --caches --l2cache -c mystery_aarch64 -o 11489"
while read -r name opts; do
  ./build/ARM/gem5.opt -d $R/$name $SE $opts > /dev/null 2>&1 &
done << 'LIST'
d64k_a2 --l1d_size=64kB --l1d_assoc=2
d64k_a4 --l1d_size=64kB --l1d_assoc=4
d64k_a8 --l1d_size=64kB --l1d_assoc=8
d216k_a27 --l1d_size=216kB --l1d_assoc=27
d224k_a7 --l1d_size=224kB --l1d_assoc=7
d224k_a14 --l1d_size=224kB --l1d_assoc=14
LIST
wait
for d in $R/*/; do s=$d/stats.txt
  echo "$(basename $d)  CPI=$(awk '/^system.cpu.cpi /{print $2}' $s)  L1D_miss=$(awk '/dcache.overallMissRate::total/{print $2}' $s)"
done
