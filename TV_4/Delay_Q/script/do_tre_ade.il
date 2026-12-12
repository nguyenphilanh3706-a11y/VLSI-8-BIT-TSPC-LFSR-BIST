;; do_tre_ade.il - do tre theo chuan nhom (TV4), cap nhat 12/12/2026
;; Chay 3 testbench schematic thu vien tv4: tb_DO_TRE_LFSR, tb_DO_TRE_LT (LP = 0, 1), tb_DO_TRE_CFSR (V34 + TSPC_DFF_R_OPT)
;; o 3 corner NN, SS, FF bang OCEAN (cung netlist ADE sinh tu schematic). VDD 1,2 V, CLK tr = tf = 50 ps, tai 10 fF, moc 0,6 V,
;; 27 C, T = 2 ns, 40 canh clock. Moi canh ra ghep voi canh len CLK gan nhat truoc do (bo qua luc reset, t < 2,05 ns).
;; Ket qua: /mnt/hgfs/cadence-work/out/dotre2/tre.csv (tb, lp, corner, duong, bit, LH tb/max/min, HL tb/max/min, ps)
;;          /mnt/hgfs/cadence-work/out/dotre2/calc.txt (bieu thuc Calculator delay() o canh dau sau 20 ns, NN)
;;          /mnt/hgfs/cadence-work/out/dotre2/outs.il (cung cac bieu thuc, de dua vao Outputs cua phien ADE khi chup anh)
dtDir = "/mnt/hgfs/cadence-work/out/dotre2"
procedure(dtCross(w ty) let((l n t1) n = 1 l = nil while(t1 = cross(w 0.6 n ty) l = cons(t1 l) n++) reverse(l)))
procedure(dtPairs(win wout same)
  let((ti up dn tlast) up = nil dn = nil
    foreach(ty '("rising" "falling")
      ti = dtCross(win if(same ty "rising"))
      foreach(to dtCross(wout ty)
        when(to > 2.05e-9 tlast = nil foreach(x ti when(x < to tlast = x))
          when(tlast && (to - tlast) < 1.5e-9 if(ty == "rising" then up = cons(to - tlast up) else dn = cons(to - tlast dn))))))
    list(up dn)))
procedure(dtMx(l) if(l apply('max l)*1e12 0.0))
procedure(dtMn(l) if(l apply('min l)*1e12 0.0))
procedure(dtAv(l) if(l apply('plus l)/length(l)*1e12 0.0))
procedure(dtRun(cell lp corner)
  let((rd) rd = sprintf(nil "/home/buet/simulation/dotre2/%s_LP%d_%s" cell lp corner)
    simulator('spectre) design("tv4" cell "schematic") resultsDir(rd)
    modelFile(list("/home/buet/cadence/gpdk090_v4.6/models/spectre/gpdk090.scs" corner))
    desVar("tclk" 2n) desVar("trf" 50p) desVar("lp" lp)
    analysis('tran ?stop "82.4n" ?maxstep "5p" ?errpreset "conservative")
    temp(27)
    save('v "/CLK" "/RST" "/Q0" "/Q1" "/Q2" "/Q3" "/Q4" "/Q5" "/Q6" "/Q7" "/V0" "/V1" "/V2" "/V3" "/V4" "/V5" "/V6" "/V7")
    printf("run %s %d %s %L\n" cell lp corner run())
    openResults(strcat(rd "/psf")) selectResult('tran)
    rd))
procedure(dtRow(f tb lp corner path k p)
  fprintf(f "%s,%d,%s,%s,%d,%.1f,%.1f,%.1f,%.1f,%.1f,%.1f\n" tb lp corner path k
          dtAv(car(p)) dtMx(car(p)) dtMn(car(p)) dtAv(cadr(p)) dtMx(cadr(p)) dtMn(cadr(p))))
;; bieu thuc Calculator delay() cho canh ra dau tien sau 20 ns (tu = "CLK" hoac "Qk")
procedure(dtCalc(fc fo key tu den)
  let((to tl e d td)
    to = car(setof(x dtCross(v(strcat("/" den)) "either") x > 20e-9))
    tl = nil foreach(x dtCross(v(strcat("/" tu)) if(tu == "CLK" "rising" "either")) when(x < to tl = x))
    td = sprintf(nil "%.1fn" (tl - 0.1e-9) * 1e9)
    e = sprintf(nil "delay(?wf1 v(\"/%s\" ?result \"tran\") ?value1 0.6 ?edge1 \"%s\" ?nth1 1 ?td1 %s ?wf2 v(\"/%s\" ?result \"tran\") ?value2 0.6 ?edge2 \"either\" ?nth2 1 ?td2 0 ?td2r0 nil)"
                tu if(tu == "CLK" "rising" "either") td den)
    d = car(errset(evalstring(e)))
    fprintf(fc "%s | %s -> %s | %s | %.2f ps\n" key tu den e if(d d*1e12 -1.0))
    fprintf(fo "(%L %L t)\n" sprintf(nil "%s_%s" tu den) e)))
let((f fc fo jobs p out)
  f = outfile(strcat(dtDir "/tre.csv"))
  fprintf(f "tb,lp,corner,duong,bit,LH_tb,LH_max,LH_min,HL_tb,HL_max,HL_min\n")
  fc = outfile(strcat(dtDir "/calc.txt")) fo = outfile(strcat(dtDir "/outs.il"))
  jobs = list(list("tb_DO_TRE_LFSR" 0 "Q") list("tb_DO_TRE_CFSR" 0 "Q") list("tb_DO_TRE_LT" 0 "V") list("tb_DO_TRE_LT" 1 "V"))
  foreach(corner '("NN" "SS" "FF")
    foreach(j jobs
      dtRun(car(j) cadr(j) corner) out = caddr(j)
      for(k 0 7
        dtRow(f car(j) cadr(j) corner sprintf(nil "CLK->%s" out) k dtPairs(v("/CLK") v(sprintf(nil "/%s%d" out k)) nil))
        when(out == "V" && cadr(j) == 0
          dtRow(f car(j) cadr(j) corner "Q->V" k dtPairs(v(sprintf(nil "/Q%d" k)) v(sprintf(nil "/V%d" k)) t))))
      when(corner == "NN"
        fprintf(fo ";; %s LP%d\n" car(j) cadr(j))
        for(k 0 7
          if(out == "V" && cadr(j) == 0
            then dtCalc(fc fo sprintf(nil "%s_LP0" car(j)) sprintf(nil "Q%d" k) sprintf(nil "V%d" k))
            else dtCalc(fc fo sprintf(nil "%s_LP%d" car(j) cadr(j)) "CLK" sprintf(nil "%s%d" out k)))))))
  close(f) close(fc) close(fo))
println("do tre xong")
