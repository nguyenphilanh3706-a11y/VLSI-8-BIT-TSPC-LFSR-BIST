;; tv4_ade.il - ham dung trong cot Outputs cua ADE L (TV4, Huynh Anh Tuan)
;; Nap trong CIW truoc khi chay ADE:  load("<repo>/Huynh_Anh_Tuan/ade/tv4_ade.il")
;; Bang gia tri mong doi (ade/exp/*.exp) sinh tu golden model MATLAB bang ade/gen_exp.py.
;;   tv4aPass(exp tclk vdd) : so vector dung / tong (lay mau tai (k+1)T - 5 % T, muc logic cach ray <= 10 % VDD)
;;   tv4aTre(exp tclk vdd)  : tre lon nhat (ps): lan cat VDD/2 cuoi cung cua moi ngo ra trong chu ky k, tru (kT + 10 ps)
;;   tv4aP(term vdd)        : cong suat trung binh (uW) cua nguon, vd tv4aP("/VVDD/PLUS" VAR("vdd"))

tv4aExp = makeTable("tv4aExp" nil)

procedure(tv4aReadExp(path)
  let((p l outs vecs t1 v)
    unless(tv4aExp[path]
      p = infile(path) outs = nil vecs = nil
      while(gets(l p)
        l = car(parseString(l ";"))
        t1 = parseString(l)
        cond(
          (car(t1) == "OUT" outs = cdr(t1))
          (car(t1) == "V" vecs = cons(list(atoi(cadr(t1)) atoi(caddr(t1)) cadddr(t1)) vecs))))
      close(p)
      tv4aExp[path] = list(outs reverse(vecs)))
    tv4aExp[path]))

procedure(tv4aWave(n) let((w) w = car(errset(VT(strcat("/" n)) nil)) unless(w w = car(errset(v(n) nil))) w))

procedure(tv4aEval(path tclk vdd)
  let((e outs vecs nv ok worst last w n tc k ts g good bit res)
    e = tv4aReadExp(path) outs = car(e) vecs = cadr(e) nv = length(vecs)
    ok = 0 worst = -1.0 last = makeTable("last" nil)
    ;; lan cat VDD/2 cuoi cung trong moi chu ky
    foreach(o outs
      w = tv4aWave(o) n = 1
      when(w
        while(tc = car(errset(cross(w vdd / 2.0 n "either") nil))
          k = floor(tc / tclk)
          when(!last[k] || tc > last[k] last[k] = tc)
          n++)))
    foreach(vv vecs
      k = car(vv) ts = (k + 1) * tclk - 0.05 * tclk good = t
      for(i 0 length(outs) - 1
        bit = substring(caddr(vv) i + 1 1)
        unless(bit == "x"
          w = tv4aWave(nth(i outs))
          g = if(w value(w ts) -1.0)
          unless(if(bit == "1" g > 0.9 * vdd g < 0.1 * vdd) good = nil)))
      when(good ok++)
      when(cadr(vv) == 1 && last[k]
        tc = last[k] - k * tclk - 10e-12
        when(tc > worst worst = tc)))
    res = list(ok nv worst * 1e12)
    res))

procedure(tv4aR1(x) if(numberp(x) round(x * 10.0) / 10.0 x))   ;; lam tron 0,1 de cot Value cua ADE hien du so
procedure(tv4aPass(path tclk vdd) car(tv4aEval(path tclk vdd)))
procedure(tv4aTre(path tclk vdd) tv4aR1(caddr(tv4aEval(path tclk vdd))))
procedure(tv4aP(term vdd) let((i) i = car(errset(IT(term) nil)) if(i abs(average(i)) * vdd * 1e6 nil)))
procedure(tv4aE(term vdd tclk) let((p) p = tv4aP(term vdd) if(p p * tclk * 1e6 nil)))   ;; pJ / chu ky

;; thu muc ket qua rieng (khong ghi de ~/simulation cua phien khac), dong ADE khong hoi luu state
envSetVal("asimenv.startup" "projectDir" 'string "/home/buet/sim_ade_tv4")
envSetVal("asimenv" "saveQuery" 'boolean nil)


;; ---- phien ADE L: dung phien, dat bien, model, tran, Outputs (dung chung cho moi testbench)
;; vars: list(list("tclk" "2n") ...); outs: list(list(ten bieu_thuc plot?) ...); keep: cac chan nguon can luu dong
procedure(tv4aAde(cell corner vars outs @key (temp "27") (stop nil) (view "schematic") (save "luu_tin_hieu.scs"))
  let((s e an)
    s = sevStartSession(?lib "tv4" ?cell cell ?view view)
    e = sevEnvironment(s)
    asiSetDesignVarList(e vars)
    asiSetEnvOptionVal(e 'modelFiles list(list("/home/buet/cadence/gpdk090_v4.6/models/spectre/gpdk090.scs" corner)
                                          list(strcat("/home/buet/pjck_tv4/gh10/ade/" save) "")))
    asiSetSimOptionVal(e 'temp temp)
    asiSetKeepOptionVal(e 'save "selected")
    an = asiGetAnalysis(e 'tran)
    ;; stop = 301,2 chu ky (301 vector), tinh tu tclk (o tran khong nhan bien thiet ke)
    asiSetAnalysisFieldVal(an 'stop or(stop sprintf(nil "%gn" 301.2 * aelNumber(cadr(assoc("tclk" vars))) * 1e9)))
    asiSetAnalysisFieldVal(an 'errpreset "moderate")
    errset(asiSetAnalysisOptionVal(an 'maxstep "20p"))
    asiEnableAnalysis(an)
    asiDisplayAnalysis(e)
    foreach(o outs sevAddExpression(s car(o) cadr(o) ?plottingEnabled caddr(o)))
    s))

;; bo Outputs chuan cho testbench 301 vector: exp = "lfsr" | "cfsr" | "lt_lp0" | "lt_lp1"; sigs: tin hieu ve dang song
tv4aExpDir = "/home/buet/pjck_tv4/gh10/ade/exp"
procedure(tv4aOuts(exp sigs @key (clk t))
  let((x l)
    x = sprintf(nil "\"%s/%s.exp\" VAR(\"tclk\") VAR(\"vdd\")" tv4aExpDir exp)
    l = list(list("so_vector_dung_301" sprintf(nil "tv4aPass(%s)" x) t)
             list("tre_max_ps" sprintf(nil "tv4aTre(%s)" x) t)
             list("P_DUT_uW" "tv4aR1(tv4aP(\"/VVDD/PLUS\" VAR(\"vdd\")))" t))
    when(clk l = append1(l list("P_clk_uW" "tv4aR1(tv4aP(\"/VVDDCK/PLUS\" VAR(\"vdd\")))" t)))
    l = append1(l list("P_tai_uW" "tv4aR1(tv4aP(\"/VVDDL/PLUS\" VAR(\"vdd\")))" t))
    foreach(n sigs l = append1(l list(n sprintf(nil "VT(\"/%s\")" n) t)))
    l))

;; ---- chay hang loat bang OCEAN (cung bo netlist + Spectre voi ADE L), dung cho quet f_max / PVT / suon clock
;; job: list(nhan cell view corner exp vars temp save clk?)  vars: list(list("tclk" 2e-9) ...) (so)
tv4aCsv = nil
unless(boundp('tv4aTag) tv4aTag = "")   ;; tien to thu muc ket qua (chay song song nhieu tien trinh OCEAN)
procedure(tv4aVar(vars n d) let((x) x = assoc(n vars) if(x cadr(x) d)))
procedure(tv4aRun(lab cell view corner exp vars @key (temp 27) (save "luu_tin_hieu.scs") (clk t))
  let((tclk vdd rd r p1 p2 p3)
    tclk = tv4aVar(vars "tclk" 2e-9) vdd = tv4aVar(vars "vdd" 1.2)
    r = tv4aDone[tv4aKey(lab cell corner tclk vdd temp tv4aVar(vars "trf" 20e-12))]
    if(r then r else
    rd = sprintf(nil "/home/buet/sim_ade_tv4/ocean/%s%s_%s" tv4aTag cell view)
    ;; moi tien trinh (tv4aTag) mot thu muc netlist rieng: chay song song khong ghi de netlist cua nhau
    envSetVal("asimenv.startup" "projectDir" 'string sprintf(nil "/home/buet/sim_ade_tv4/proj_%s" tv4aTag))
    simulator('spectre)
    design("tv4" cell view)
    resultsDir(rd)
    modelFile(list("/home/buet/cadence/gpdk090_v4.6/models/spectre/gpdk090.scs" corner)
              list(strcat("/home/buet/pjck_tv4/gh10/ade/" save) ""))
    foreach(v vars desVar(car(v) cadr(v)))
    unless(assoc("vdd" vars) desVar("vdd" 1.2))
    unless(assoc("trf" vars) desVar("trf" 20e-12))
    unless(assoc("lp" vars) desVar("lp" 0))
    analysis('tran ?stop 301.2 * tclk ?errpreset "moderate" ?maxstep "20p")
    saveOption('save "selected")
    temp(temp)
    run()
    r = car(errset(tv4aEval(sprintf(nil "%s/%s.exp" tv4aExpDir exp) tclk vdd) nil))
    p1 = tv4aP("/VVDD/PLUS" vdd) p2 = if(clk tv4aP("/VVDDCK/PLUS" vdd) 0.0) p3 = tv4aP("/VVDDL/PLUS" vdd)
    unless(r r = list(-1 301 -1.0))
    when(tv4aCsv
      fprintf(tv4aCsv "%s,%s,%s,%g,%g,%g,%g,%s,%d,%d,%.1f,%.3f,%.3f,%.3f,%.4f,%.4f\n" lab cell corner float(tclk*1e12) float(vdd) float(temp)
              float(tv4aVar(vars "trf" 20e-12)*1e12) if(car(r) == cadr(r) "PASS" "FAIL") car(r) cadr(r) caddr(r)
              or(p1 0.0) or(p2 0.0) or(p3 0.0) or(p1 0.0)*tclk*1e6 or(p2 0.0)*tclk*1e6)
      drain(tv4aCsv))
    r)))

tv4aDone = makeTable("done" nil)
procedure(tv4aKey(lab cell corner tclk vdd temp trf)
  sprintf(nil "%s,%s,%s,%g,%g,%g,%g" lab cell corner float(tclk*1e12) float(vdd) float(temp) float(trf*1e12)))
;; mo file CSV; diem da co trong file (lan chay truoc bi ngat) duoc doc lai, khong chay lai
procedure(tv4aOpen(path)
  let((p l f old)
    tv4aDone = makeTable("done" nil) old = nil
    when(isFile(path)
      p = infile(path)
      while(gets(l p)
        f = parseString(l ",\n")
        when(length(f) >= 11 && nth(7 f) != "ket_qua" && atof(nth(10 f)) > -1.0   ;; bo diem hong (tre -1e12) de chay lai
          old = t
          tv4aDone[buildString(list(nth(0 f) nth(1 f) nth(2 f) nth(3 f) nth(4 f) nth(5 f) nth(6 f)) ",")] =
            list(atoi(nth(8 f)) atoi(nth(9 f)) atof(nth(10 f)))))
      close(p))
    tv4aCsv = outfile(path "a")
    unless(old fprintf(tv4aCsv "nhan,cell,corner,T_ps,VDD,temp_C,trf_ps,ket_qua,dung,tong,tre_max_ps,P_DUT_uW,P_clk_uW,P_tai_uW,E_DUT_pJ,E_clk_pJ\n")) drain(tv4aCsv)))
procedure(tv4aClose() close(tv4aCsv) tv4aCsv = nil)

;; f_max: quet chu ky giam dan tu t0 (ps), buoc st (ps), dung sau 2 diem FAIL lien tiep; f_max = chu ky nho nhat ma moi chu ky lon hon deu PASS
procedure(tv4aFmax(lab cell view corner exp t0 st @key (tmin 100) (save "luu_tin_hieu.scs") (clk t) (vars nil))
  let((T nf ok best r)
    T = t0 nf = 0 ok = t best = nil
    while(nf < 2 && T >= tmin
      r = tv4aRun(lab cell view corner exp cons(list("tclk" T * 1e-12) vars) ?save save ?clk clk)
      if(car(r) == cadr(r) then when(ok best = T) nf = 0 else ok = nil nf++)
      T = T - st)
    best))
