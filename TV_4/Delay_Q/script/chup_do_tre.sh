#!/bin/bash
# chup_do_tre.sh - chay trong may ao: chup anh minh chung do tre chuan nhom (ADE, ViVA, bang so, schematic testbench)
# Anh goc 1440 x 875 o /mnt/hgfs/cadence-work/out/img32/; tien do ghi /home/buet/sim_ade_tv4/do_tre_anh.log
B=/mnt/hgfs/cadence-work; LOG=/home/buet/sim_ade_tv4/do_tre_anh.log; n=0
ciw() { n=$((n+1)); f=$B/in/ciw/dt$(date +%s)_$n.il; printf '%s\n' "$1" > $f.tmp; mv $f.tmp $f; nm=$(basename $f .il)
        for i in $(seq 1 200); do [ -f $B/out/$nm.done ] && return 0; sleep 3; done; echo "het gio $nm" >> $LOG; }
shot() { export DISPLAY=:0.0; python $B/in/goi/an_term.py > /dev/null 2>&1; sleep 2; python $B/in/goi/shot6.py $1 1 > /dev/null 2>&1; }
vmx() { DISPLAY=:0.0 python $B/in/goi/vmax.py "Visualization & Analysis" > /dev/null 2>&1; sleep 3; }
A=/home/buet/pjck_tv4/gh10/ade
printf 'save CLK RST Q0 Q1 Q2 Q3 Q4 Q5 Q6 Q7\n' > $A/luu_do_tre_q.scs
printf 'save CLK RST Q0 Q1 Q2 Q3 Q4 Q5 Q6 Q7 V0 V1 V2 V3 V4 V5 V6 V7\n' > $A/luu_do_tre_v.scs
L='load("/mnt/hgfs/cadence-work/in/tv4_ade_c.il") load("/mnt/hgfs/cadence-work/in/tv4_anh_f.il") load("/mnt/hgfs/cadence-work/in/dotre2/dt_anh.il")'
SQ='"CLK" "RST" "Q0" "Q1" "Q2" "Q3" "Q4" "Q5" "Q6" "Q7"'
SV='"CLK" "V0" "V1" "V2" "V3" "V4" "V5" "V6" "V7"'
SM='"CLK" "Q0" "V0" "Q5" "V5" "Q6" "V6" "Q7" "V7"'
# ten | cell | lp | file luu | tin hieu ve | canh phong to (ns)
while IFS='|' read -r K C LP S SIG Z; do
  Z2=$((Z+1)); echo "$(date +%T) bat dau $K" >> $LOG
  R=/home/buet/sim_ade_tv4/gui/$C/spectre/schematic/psf/spectre.out; M=/home/buet/sim_ade_tv4/moc_$K; touch $M; sleep 1
  ciw "$L dtShot1(\"$C\" $LP \"$S\")"
  for i in $(seq 1 150); do
    if [ -f $R ] && [ $R -nt $M ] && grep -q "Total time required for tran\|spectre completes\|terminated" $R; then break; fi; sleep 4; done
  sleep 20
  ciw "$L dtDonViva() dtShot2(\"$C\")"; sleep 3; shot ade_DO_$K
  ciw "$L dtDonViva()"; sleep 3
  ciw "$L dtViva(\"$C\" list($SIG) 0 42e-9)"; sleep 4; vmx; shot viva_DO_$K
  ciw "$L dtZoom(${Z}.95e-9 ${Z2}.25e-9)"; sleep 4; vmx; shot viva_DO_${K}_canh$((Z2))
  echo "$(date +%T) xong $K $(grep -o 'spectre completes.*' $R)" >> $LOG
done <<EOF
LFSR|tb_DO_TRE_LFSR|0|luu_do_tre_q.scs|$SQ|29
CFSR|tb_DO_TRE_CFSR|0|luu_do_tre_q.scs|$SQ|29
LT_LP0|tb_DO_TRE_LT|0|luu_do_tre_v.scs|$SM|29
LT_LP1|tb_DO_TRE_LT|1|luu_do_tre_v.scs|$SV|9
EOF
ciw "$L dtDonViva() dtBang(\"$B/out/dotre2/bang_tre.txt\")"; sleep 3; DISPLAY=:0.0 python $B/in/goi/vmax.py "bang_tre.txt" > /dev/null 2>&1; sleep 3; shot bang_DO_tre
ciw 'load("/mnt/hgfs/cadence-work/in/dotre2/xuat_anh.il") foreach(c list("tb_DO_TRE_LFSR" "tb_DO_TRE_LT" "tb_DO_TRE_CFSR") vdExpD(c "schematic" sprintf(nil "/mnt/hgfs/cadence-work/out/dotre2/img/sch_%s.png" c)))'
echo "HET" >> $LOG
