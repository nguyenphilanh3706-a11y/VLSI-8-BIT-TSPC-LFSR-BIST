;; tb_tv1.il -- mo phong MS_DFF_SetReset (TV1) truoc / sau layout trong ADE L.
;; Nap trong CIW: load("<duong dan>/tb_tv1.il")
;;   msAde("MS_DFF_SetReset_tb" "NN")      -> truoc layout (view schematic), state ade_NN
;;   msAde("MS_DFF_SetReset_tb" "NN" t)    -> sau layout: switch view list dat av_extracted truoc schematic,
;;                                            chi MS_DFF_SetReset co view av_extracted nen chi cell nay bi thay
;; (khong dung config view: ten thu vien 24119080 bat dau bang chu so, Virtuoso 6.1.5 bi loi khi mo config)
;; Cot Outputs: so diem kiem dung / tong, tre CLK->Q (len / xuong), SET->Q, RESET->Q, cong suat. Bang kiem in ra CIW.
msLib = "24119080"
msModel = or(getShellEnvVar("TB_MODEL") strcat(getShellEnvVar("HOME") "/cadence/gpdk090_v4.6/models/spectre/gpdk090.scs"))
msStop = 22e-9

procedure(msV(net t0) if(member(net list("SET" "RESET")) && msTb == "MS_DFF_SetReset_timing" 0.0 value(VT(strcat("/" net)) t0)))
procedure(msB(net t0) if(msV(net t0) > 0.6 1 0))

; thoi diem cat VDD/2 cua mot net (giay)
procedure(msX(net dir)
  let((c xv l)
    c = cross(VT(strcat("/" net)) 0.6 1 dir t "time")
    when(c && !numberp(c)
      xv = drGetWaveformXVec(c)
      for(i 0 drVectorLength(xv) - 1 l = cons(drGetElem(xv i) l)))
    when(numberp(c) l = list(c))
    reverse(l)))

; mo hinh: canh len CLK -> q = D (50 ps truoc canh); RESET = 1 -> q = 0 (uu tien); SET = 1 -> q = 1 (bat dong bo).
; Xu ly theo su kien (canh CLK, canh SET / RESET); kiem Q, Q_bar tai moi canh CLK + 0,9 ns va + 1,9 ns
; khi mo hinh da on dinh >= 0,35 ns (diem 16,93 ns cach canh RESET dung 0,40 ns: tranh nguong sat).
procedure(msCheck(tag @optional (quiet nil))
  let((q st rs last ok n ev ckl tq got gotb qn)
    q = 0  st = 0  rs = 0  last = 0.0  ok = 0  n = 0
    ev = mapcar(lambda((c) list(c 'C)) msX("CLK" "rising"))
    ckl = sort(foreach(mapcan e ev list(car(e) + 0.9e-9 car(e) + 1.9e-9)) 'lessp)
    unless(msTb == "MS_DFF_SetReset_timing"
      foreach(s '(("SET" "rising" S1) ("SET" "falling" S0) ("RESET" "rising" R1) ("RESET" "falling" R0))
        ev = append(ev mapcar(lambda((c) list(c caddr(s))) msX(car(s) cadr(s))))))
    ev = sort(ev lambda((a b) car(a) < car(b)))
    unless(quiet printf("==== %s: t (ns) | CLK D SET RESET | Q mong | Q do | Q_bar do | ket qua\n" tag))
    foreach(tq ckl
      while(ev && car(car(ev)) <= tq
        qn = q
        case(cadr(car(ev))
          (C  qn = if(rs == 1 0 if(st == 1 1 msB("D" car(car(ev)) - 50e-12))))
          (S1 st = 1 unless(rs == 1 qn = 1))
          (S0 st = 0)
          (R1 rs = 1 qn = 0)
          (R0 rs = 0 when(st == 1 qn = 1)))
        unless(qn == q q = qn last = car(car(ev)))
        ev = cdr(ev))
      when(tq - last >= 0.35e-9 && tq < msStop
        got = msB("Q" tq)  gotb = msB("Q_bar" tq)
        n = n + 1
        when(got == q && gotb == 1 - q ok = ok + 1)
        unless(quiet
          printf("  %5.2f | %d %d %d %d | %d | %d | %d | %s\n" tq * 1e9 msB("CLK" tq) msB("D" tq) msB("SET" tq) msB("RESET" tq)
                 q got gotb if(got == q && gotb == 1 - q "DUNG" "SAI")))))
    unless(quiet printf("==== %s: %s %d/%d diem kiem\n" tag if(ok == n "PASS" "FAIL") ok n))
    if(quiet n ok)))

; tre tu canh len cua net "src" toi lan Q cat VDD/2 theo huong dir ("rising" / "falling"), lay lon nhat (ps)
; chi tinh lan Q doi muc nam trong 0,5 ns sau canh src; voi CLK bo cac lan Q doi do SET / RESET dang bat
procedure(msAsync(tq) exists(dt list(0.0 0.25e-9 0.5e-9) msB("SET" tq - dt) == 1 || msB("RESET" tq - dt) == 1))
procedure(msDelay(src dir)
  let((s worst tc)
    s = msX(src "rising")  worst = 0.0
    foreach(tq msX("Q" dir)
      tc = car(last(setof(c s c < tq)))
      when(tc && tq - tc < 0.5e-9 && !(src == "CLK" && msAsync(tq)) worst = max(worst tq - tc)))
    round(worst * 1e13) / 10.0))

procedure(msAde(tb corner @optional (post nil))
  let((ses asi an tag st)
    msTb = tb
    tag = sprintf(nil "%s_%s%s" tb corner if(post "_post" ""))
    st = sprintf(nil "ade_%s%s" corner if(post "_post" ""))
    envSetVal("asimenv.startup" "projectDir" 'string sprintf(nil "%s/simulation/%s%s" getShellEnvVar("HOME") corner if(post "_post" "")))
    envSetVal("spectre.envOpts" "switchViewList" 'string
      if(post "spectre av_extracted cmos_sch cmos.sch schematic veriloga" "spectre cmos_sch cmos.sch schematic veriloga"))
    ses = sevStartSession(?lib msLib ?cell tb ?view "schematic")
    asi = sevEnvironment(ses)
    asiRemoveAllModelLibSelection(asi)
    asiAddModelLibSelection(asi msModel corner)
    an = asiGetAnalysis(asi 'tran)
    asiSetAnalysisFieldVal(an "stop" "22n")
    asiSetAnalysisFieldVal(an "errpreset" "moderate")
    asiSetAnalysisOptionVal(an 'maxstep "5p")
    asiEnableAnalysis(an)
    asiSetKeepOptionVal(asi 'save "allpub")
    asiSetKeepOptionVal(asi 'nestlvl "1")
    asiSetKeepOptionVal(asi 'currents "all")
    sevAddExpression(ses "SO DIEM KIEM DUNG" sprintf(nil "msCheck(\"%s\")" tag) ?plottingEnabled t)
    sevAddExpression(ses "tong so diem kiem" sprintf(nil "msCheck(\"%s\" t)" tag) ?plottingEnabled t)
    sevAddExpression(ses "tCQ Q len (ps)" "msDelay(\"CLK\" \"rising\")" ?plottingEnabled t)
    sevAddExpression(ses "tCQ Q xuong (ps)" "msDelay(\"CLK\" \"falling\")" ?plottingEnabled t)
    unless(tb == "MS_DFF_SetReset_timing"
      sevAddExpression(ses "SET->Q (ps)" "msDelay(\"SET\" \"rising\")" ?plottingEnabled t)
      sevAddExpression(ses "RESET->Q (ps)" "msDelay(\"RESET\" \"falling\")" ?plottingEnabled t))
    sevAddExpression(ses "cong suat TB (uW)" "round(-1.2e7 * average(IT(\"/V0/PLUS\"))) / 10.0" ?plottingEnabled t)
    ; cung cua so 5..21 ns nhu bao cao tuan 1 cua TV1 (bo giai doan khoi dong)
    sevAddExpression(ses "cong suat 5-21 ns (uW)" "round(-1.2e7 * average(clip(IT(\"/V0/PLUS\") 5e-9 21e-9))) / 10.0" ?plottingEnabled t)
    sevAddExpression(ses "nang luong / chu ky 5-21 ns (fJ)" "round(-1.2e16 * 2e-9 * average(clip(IT(\"/V0/PLUS\") 5e-9 21e-9))) / 10.0" ?plottingEnabled t)
    system(sprintf(nil "rm -rf %s/%s/%s" ddGetObj(msLib)~>readPath tb st))
    asiSaveState(asi ?name st ?option 'cellview)
    ses))

; ViVA: CLK, CLKB, D, SET, RESET, Q, Q_bar (moi net mot strip); luu png vao dir
procedure(msView(tag psf dir)
  let((w k)
    openResults(psf) selectResult('tran)
    w = awvCreatePlotWindow()
    k = 0
    foreach(n if(msTb == "MS_DFF_SetReset_timing" list("CLK" "CLKB" "D" "Q" "Q_bar") list("CLK" "CLKB" "D" "SET" "RESET" "Q" "Q_bar"))
      k = k + 1
      awvPlotWaveform(w list(VT(strcat("/" n))) ?expr list(n) ?stripNumber list(k)))
    awvSetDisplayMode(w "strip")
    createDir(dir)
    awvSaveWindowImage(w dir tag nil ?format "png")
    printf("MS_VIEW %s: %d strip\n" tag k)
    w))
