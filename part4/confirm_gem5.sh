#!/bin/bash
# Μέρος 4.2: επιβεβαίωση W, s, k στον gem5 (AtomicSimpleCPU), λίγο πριν / λίγο μετά από κάθε γόνατο
cd ~/gem5; R=~/arch-assignment/part4/gem5; mkdir -p $R
SE="configs/deprecated/example/se.py --cpu-type=AtomicSimpleCPU --caches -c mystery_aarch64 -o 11489"
while read -r name opts; do
  ./build/ARM/gem5.opt -d $R/$name $SE $opts > /dev/null 2>&1 &
done << 'LIST'
W_216k --l1d_size=216kB --l1d_assoc=216
W_224k --l1d_size=224kB --l1d_assoc=224
s_line8 --l1d_size=16kB --l1d_assoc=8 --cacheline_size=8
s_line16 --l1d_size=16kB --l1d_assoc=8 --cacheline_size=16
k_5way --l1d_size=20kB --l1d_assoc=5
k_6way --l1d_size=24kB --l1d_assoc=6
LIST
wait
for d in $R/*/; do
  echo "$(basename $d)  L1D misses = $(awk '/system.cpu.dcache.overallMisses::total/{print $2}' $d/stats.txt)"
done
