#!/bin/bash
# Διαβάζει τα stats.txt όλων των εκτελέσεων ενός φακέλου και γράφει ένα CSV
# Χρήση: ./collect.sh <φάκελος_αποτελεσμάτων> > out.csv
get() { awk -v k="$1" '$1==k {print $2; exit}' "$2"; }   # τιμή ενός στατιστικού
echo "run,simSeconds,cpi,simInsts,l1d_miss,l1i_miss,l2_miss,l2_mpki"
for d in "$1"/*/; do
  s="$d/stats.txt"; [ -f "$s" ] || continue
  echo "$(basename $d),$(get simSeconds $s),$(get system.cpu.cpi $s),$(get simInsts $s),\
$(get system.cpu.dcache.overallMissRate::total $s),\
$(get system.cpu.icache.overallMissRate::total $s),\
$(get system.l2.overallMissRate::total $s),$(get system.l2.overallMisses::total $s | awk "{printf \"%.3f\", \$1/100000}")"
done
