#!/bin/bash
# chup_anh.sh - chay trong may ao: lan luot mo phien ADE L cho tung testbench, cho Spectre xong, chup cua so ADE va ViVA
# (anh 1440x850 o /mnt/hgfs/cadence-work/out/img32/ade_<ten>.png va viva_<ten>.png). Ghi tien do vao anh.log
B=/mnt/hgfs/cadence-work; LOG=/home/buet/sim_ade_tv4/anh.log; n=0
ciw() { n=$((n+1)); f=$B/in/ciw/a$(date +%s)_$n.il; printf '%s\n' "$1" > $f.tmp; mv $f.tmp $f; nm=$(basename $f .il)
        for i in $(seq 1 200); do [ -f $B/out/$nm.done ] && return 0; sleep 3; done; echo "het gio $nm" >> $LOG; }
shot() { export DISPLAY=:0.0; python $B/in/goi/an_term.py > /dev/null 2>&1; sleep 2; python $B/in/goi/shot6.py $1 1 > /dev/null 2>&1; }
L='load("/mnt/hgfs/cadence-work/in/tv4_ade_c.il") load("/mnt/hgfs/cadence-work/in/tv4_anh_f.il")'
# ten | cell | view | exp | bien | save | clk | tin hieu ViVA | t1
while IFS='|' read -r K C V E VARS S CK SIG T1; do
  [ -z "$K" ] && continue; case "$K" in \#*) continue;; esac
  echo "$(date +%T) bat dau $K" >> $LOG
  R=/home/buet/sim_ade_tv4/gui/$C/spectre/$V/psf
  ciw "$L tv4aShot1(\"$K\" \"$C\" \"$V\" \"NN\" list($VARS) \"$E\" nil ?save \"$S\" ?clk $CK)"
  sleep 30
  for i in $(seq 1 300); do grep -q "Total time required for tran\|spectre completes\|terminated" $R/spectre.out 2>/dev/null && break; sleep 4; done
  sleep 25
  ciw "$L tv4aShot2(\"$C\" ?view \"$V\")"; sleep 3; shot ade_$K
  ciw "$L tv4aShot3(\"$C\" \"$V\" list($SIG) 0 $T1)"; sleep 4
  DISPLAY=:0.0 python $B/in/goi/vmax.py "Visualization & Analysis" > /dev/null 2>&1; sleep 3; shot viva_$K
  echo "$(date +%T) xong $K $(grep -o 'spectre completes.*' $R/spectre.out)" >> $LOG
done < "${1:-/home/buet/sim_ade_tv4/ds_anh.txt}"   # danh sach testbench: ade/anh/ds_anh.txt
echo "HET" >> $LOG
