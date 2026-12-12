#!/bin/bash
# ve_bieu_do.sh - ve cac do thi quet (f_max, PVT, suon clock) trong ViVA va chup toan man hinh -> out/img32/bd_*.png
B=/mnt/hgfs/cadence-work; n=0
ciw() { n=$((n+1)); f=$B/in/ciw/b$(date +%s)_$n.il; printf '%s\n' "$1" > $f.tmp; mv $f.tmp $f; nm=$(basename $f .il)
        for i in $(seq 1 100); do [ -f $B/out/$nm.done ] && return 0; sleep 3; done; }
shot() { export DISPLAY=:0.0; sleep 3; python $B/in/goi/vmax.py "Visualization & Analysis" > /dev/null 2>&1; sleep 3; python $B/in/goi/shot6.py $1 1 > /dev/null 2>&1; }
L='load("/mnt/hgfs/cadence-work/in/tv4_bieu_do.il")'
K='lambda((r) strcat(tv4aCot(r "nhan") " " tv4aCot(r "corner")))'
ciw "$L tv4aVe(tv4aSong(tv4aChon(tv4aDoc(\"c_fmax_truoc_layout.csv\") lambda((r) !rexMatchp(\"^cmp\" tv4aCot(r \"nhan\")))) $K \"T\" \"dung\") \"Chu ky clock T (ps)\" \"So vector dung / 301\" \"f_max truoc layout: TSPC_LFSR, MS_LFSR, LT_RTPG\")"; shot bd_fmax_truoc_layout
ciw "$L tv4aVe(tv4aSong(tv4aChon(tv4aDoc(\"c_fmax_truoc_layout.csv\") lambda((r) rexMatchp(\"^cmp\" tv4aCot(r \"nhan\")))) $K \"T\" \"dung\") \"Chu ky clock T (ps)\" \"So vector dung / 301\" \"f_max: so sanh khoi hoi tiep CFSR (schematic va RCX)\")"; shot bd_fmax_so_sanh_cfsr
ciw "$L tv4aVe(tv4aSong(tv4aDoc(\"d_fmax_sau_layout.csv\") $K \"T\" \"dung\") \"Chu ky clock T (ps)\" \"So vector dung / 301\" \"f_max sau layout (av_extracted)\")"; shot bd_fmax_sau_layout
for m in TSPC_LFSR MS_LFSR TSPC_LFSR_post; do
ciw "$L tv4aVe(tv4aSong(tv4aChon(tv4aDoc(\"e_pvt.csv\") lambda((r) tv4aCot(r \"nhan\") == \"$m\")) lambda((r) strcat(tv4aCot(r \"corner\") \" \" tv4aCot(r \"VDD\") \"V\")) \"temp\" \"tre\") \"Nhiet do (C)\" \"Tre max (ps)\" \"PVT $m, 500 MHz\")"; shot bd_pvt_$m
done
ciw "$L tv4aVe(append(tv4aSong(tv4aDoc(\"f_suon_clock.csv\") lambda((r) strcat(tv4aCot(r \"nhan\") \" dung\")) \"trf\" \"dung\") tv4aSong(tv4aDoc(\"f_suon_clock.csv\") lambda((r) strcat(tv4aCot(r \"nhan\") \" tre\")) \"trf\" \"tre\")) \"Suon clock trf (ps)\" \"\" \"Do doc suon clock, NN, 500 MHz\" ?strip t)"; shot bd_suon_clock
echo HET > /home/buet/sim_ade_tv4/bieu_do.log
