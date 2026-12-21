#!/bin/bash
# Μέρος 3, ερώτημα 2: ταχύτητα εξομοίωσης (εντολές/δευτερόλεπτο του host)
# ΣΕΙΡΙΑΚΑ, χωρίς άλλο φορτίο στο VM, ώστε οι χρόνοι να είναι συγκρίσιμοι.
# Πρόγραμμα: sum με όρισμα 1000*N = 28093000 (~1.7e8 εντολές)
P=~/arch-assignment/part1/myprog_arm; ARG=28093000
R=~/arch-assignment/part3/speed; mkdir -p $R; OUT=$R/speed.csv
echo "tool,seconds" > $OUT
t() { /usr/bin/time -f "%e" -o $R/t.tmp "$@"; echo "$NAME,$(cat $R/t.tmp)" >> $OUT; }

# --- QEMU: χωρίς plugin, με libinsn, με libcache ---
NAME=qemu_plain;   t qemu-aarch64 $P $ARG > /dev/null
NAME=qemu_insn;    t qemu-aarch64 -plugin $QEMU_PLUGINS/libinsn.so -d plugin -D $R/qemu_insn.log $P $ARG > /dev/null
NAME=qemu_cache;   t qemu-aarch64 -plugin $QEMU_PLUGINS/libcache.so -d plugin -D $R/qemu_cache.log $P $ARG > /dev/null

# --- gem5: 4 μοντέλα CPU, ίδιο σύστημα (se.py, L1+L2) ---
cd ~/gem5
for cpu in AtomicSimpleCPU TimingSimpleCPU MinorCPU O3CPU; do
  NAME=gem5_$cpu
  t ./build/ARM/gem5.opt -d $R/gem5_$cpu configs/deprecated/example/se.py \
     --cpu-type=$cpu --caches --l2cache -c $P -o "$ARG" > /dev/null 2>&1
done

# --- Πλήθος εντολών ολόκληρου του benchmark B (jacobi2d) με QEMU ---
NAME=qemu_insn_jacobi2d_full
t qemu-aarch64 -plugin $QEMU_PLUGINS/libinsn.so -d plugin -D $R/jacobi2d_full_insn.log \
  ~/gem5/cpu_benchmarks/jacobi2d/src/jacobi2d > /dev/null
echo "SPEED DONE"; column -s, -t $OUT
