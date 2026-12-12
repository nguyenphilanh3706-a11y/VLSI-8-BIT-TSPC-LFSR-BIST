;; tb_bilbo.il -- mo phong BILBO_8BIT truoc / sau layout trong ADE L (testbench tb_BILBO_8BIT cua TV5).
;; Nap trong CIW: load("<duong dan>/tb_bilbo.il")
;;   bbCopy4()                          -> tb_BILBO_8BIT_4CD: ban chep tb_BILBO_8BIT, chi sua chu ky nguon C0 = 20n
;;   bbAde("tb_BILBO_8BIT" "NN")        -> phien ADE L truoc layout (view schematic), state ade_NN
;;   bbAde("tb_BILBO_8BIT" "NN" t)      -> sau layout: config view "post", BILBO_8BIT dung view av_extracted
;;   bbAde("tb_BILBO_8BIT_256" "SS" t)  -> 256 trang thai che do Test (C1C0 = 01, D = 11111111), 522 ns
;; Bam Run; cot Outputs: so chu ky dung / tong, tre CLK->Q lon nhat, cong suat. Bang tung chu ky in ra CIW.
bbLib = "QUOC_ANH_BILBO"
bbModel = or(getShellEnvVar("TB_MODEL") strcat(getShellEnvVar("HOME") "/cadence/gpdk090_v4.6/models/spectre/gpdk090.scs"))
bbT = 2e-9                                    ; chu ky CLK cua testbench (V1: per 2n, canh len tai 0, 2n, 4n ...)
bbStop = 42e-9
bbD = list(0 1 0 1 0 1 0 1)                   ; D0..D7 trong testbench: D1, D3, D5, D7 noi VDC (1,2 V), con lai noi dat

; testbench 256: sau reset (4 ns) chay Test voi D = 11111111 -> Qi+ = Si, thanh ghi CFSR di du 256 trang thai
procedure(bbSetTb(tb)
  if(tb == "tb_BILBO_8BIT_256" then
    bbStop = 522e-9  bbD = list(1 1 1 1 1 1 1 1)
  else
    bbStop = 42e-9  bbD = list(0 1 0 1 0 1 0 1))
  bbStop)

procedure(bbNCyc() fix(bbStop / bbT + 0.5) - 1)   ; so canh CLK duoc kiem (2n .. 40n)
procedure(bbBit(net t0) if(value(VT(strcat("/" net)) t0) > 0.6 1 0))
procedure(bbStr(q) let((s) s = "" foreach(b q s = strcat(sprintf(nil "%d" b) s)) s))   ; chuoi Q7..Q0
procedure(bbMode(c1 c0) nth(c1 * 2 + c0 list("SCAN" "TEST" "RESET" "NORMAL")))

; mo hinh: Qi+ = (Di . C0) xor not(Si + C1); Si = Q(i-1); RST = 1 -> Q = 0 (bat dong bo).
; S0 = FB cua CFSR_FB_OPT16 (TV3): Q0 xor Q5 xor Q6 xor Q7 xor NOR(Q0..Q6) (hoi tiep LFSR + thoat trang thai 0).
; C1, C0, RST lay 50 ps truoc canh CLK; Q do 1,8 ns sau canh. In bang tung chu ky ra CIW, tra so chu ky dung.
procedure(bbCheck(tag)
  let((q ok n tk rst c1 c0 si nq got)
    q = list(0 0 0 0 0 0 0 0)  ok = 0  n = 0
    printf("==== %s: chu ky | t canh (ns) | RST C1 C0 | che do | Q[7:0] mong | Q[7:0] do | ket qua\n" tag)
    for(k 1 bbNCyc()
      tk = k * bbT
      rst = bbBit("RST" tk - 50e-12)  c1 = bbBit("C1" tk - 50e-12)  c0 = bbBit("C0" tk - 50e-12)
      nq = nil
      for(i 0 7
        si = if(i == 0 bbFB(q) nth(i - 1 q))
        nq = append(nq list(if(rst == 1 0 mod(nth(i bbD) * c0 + (1 - if(si + c1 > 0 1 0)) 2)))))
      q = nq
      got = mapcar(lambda((i) bbBit(sprintf(nil "Q%d" i) tk + 1.8e-9)) list(0 1 2 3 4 5 6 7))
      n = n + 1
      when(got == q ok = ok + 1)
      printf("  %2d | %5.1f | %d %d %d | %-6s | %s | %s | %s\n" k tk * 1e9 rst c1 c0
             if(rst == 1 "RST" bbMode(c1 c0)) bbStr(q) bbStr(got) if(got == q "DUNG" "SAI")))
    printf("==== %s: %s %d/%d chu ky\n" tag if(ok == n "PASS" "FAIL") ok n)
    ok))

procedure(bbFB(q)
  mod(nth(0 q) + nth(5 q) + nth(6 q) + nth(7 q) + if(apply('plus list(nth(0 q) nth(1 q) nth(2 q) nth(3 q) nth(4 q) nth(5 q) nth(6 q))) == 0 1 0) 2))

; so trang thai khac nhau cua Q[7:0] do duoc trong 256 chu ky Test (canh 6 ns .. 516 ns) va co quay lai trang thai dau o chu ky 257
procedure(bbStates()
  let((seen v first n back)
    seen = makeTable("st" nil)  n = 0
    for(k 3 258
      v = 0
      for(i 0 7 v = v + (2 ** i) * bbBit(sprintf(nil "Q%d" i) k * bbT + 1.8e-9))
      when(k == 3 first = v)
      unless(seen[v] seen[v] = t n = n + 1))
    v = 0
    for(i 0 7 v = v + (2 ** i) * bbBit(sprintf(nil "Q%d" i) 259 * bbT + 1.8e-9))
    back = (v == first)
    printf("==== bbStates: %d trang thai khac nhau, chu ky 257 %s trang thai dau
" n if(back "quay ve" "KHONG quay ve"))
    if(back n -n)))

; thoi diem cat VDD/2 cua mot net (giay)
procedure(bbX(net dir)
  let((c xv l)
    c = cross(VT(strcat("/" net)) 0.6 1 dir t "time")
    when(c && !numberp(c)
      xv = drGetWaveformXVec(c)
      for(i 0 drVectorLength(xv) - 1 l = cons(drGetElem(xv i) l)))
    when(numberp(c) l = list(c))
    reverse(l)))

; tre CLK -> Q lon nhat (ps): moi lan Qi cat VDD/2 sau khi het reset, tinh tu lan CLK cat VDD/2 len gan nhat truoc do (trong 1 ns)
procedure(bbDelay()
  let((ck worst tc)
    ck = bbX("CLK" "rising")  worst = 0.0
    for(i 0 7
      foreach(tq bbX(sprintf(nil "Q%d" i) "either")
        tc = car(last(setof(c ck c < tq)))
        when(tc && tq > 4.5e-9 && tq - tc < 1e-9 worst = max(worst tq - tc))))
    worst * 1e12))

; ban chep testbench, chi doi chu ky nguon C0 (V3) tu "20" (20 s) thanh "20n": du 4 che do trong 0..40 ns
procedure(bbCopy4()
  let((s d)
    s = dbOpenCellViewByType(bbLib "tb_BILBO_8BIT" "schematic" nil "r")
    d = dbCopyCellView(s bbLib "tb_BILBO_8BIT_4CD" "schematic" nil nil t)
    dbClose(s)
    when(d dbClose(d))
    d = dbOpenCellViewByType(bbLib "tb_BILBO_8BIT_4CD" "schematic" nil "a")
    foreach(i d~>instances
      when(i~>name == "V3"
        cdfFindParamByName(cdfGetInstCDF(i) "per")~>value = "20n"
        printf("BB_COPY V3 per = %L\n" cdfFindParamByName(cdfGetInstCDF(i) "per")~>value)))
    schCheck(d) dbSave(d) dbClose(d)
    t))

; config view "post" cua testbench: BILBO_8BIT dung view av_extracted (ghi thang expand.cfg)
procedure(bbConfig(tb)
  let((d f)
    d = sprintf(nil "%s/%s/post" ddGetObj(bbLib)~>readPath tb)
    system(sprintf(nil "mkdir -p %s && rm -f %s/*.cdslck*" d d))
    f = outfile(strcat(d "/master.tag"))  fprintf(f "-- Master.tag File, Rev:1.0\nexpand.cfg\n")  close(f)
    f = outfile(strcat(d "/expand.cfg"))
    fprintf(f "config %s;\ndesign %s.%s:schematic;\nliblist %s;\n" tb bbLib tb bbLib)
    fprintf(f "viewlist spectre, schematic, symbol;\nstoplist spectre, symbol;\n")
    fprintf(f "cell %s.BILBO_8BIT binding %s.BILBO_8BIT:av_extracted;\nendconfig\n" bbLib bbLib)
    close(f)
    ddsRefresh()
    printf("BB_CONFIG %s/post: BILBO_8BIT -> av_extracted\n" tb)
    "post"))

; file Spectre them lenh save dong nguon V0 (de do cong suat) khi chi luu nut cap cao nhat
procedure(bbSaveFile()
  let((f p)
    p = strcat(getShellEnvVar("HOME") "/simulation/save_v0.scs")
    createDir(strcat(getShellEnvVar("HOME") "/simulation"))
    f = outfile(p)  fprintf(f "save V0:p\n")  close(f)
    p))

procedure(bbAde(tb corner @optional (post nil))
  let((ses asi an tag st)
    bbSetTb(tb)
    tag = sprintf(nil "%s_%s%s" tb corner if(post "_post" ""))
    st = sprintf(nil "ade_%s%s" corner if(post "_post" ""))
    envSetVal("asimenv.startup" "projectDir" 'string sprintf(nil "%s/simulation/%s" getShellEnvVar("HOME") corner))
    ses = sevStartSession(?lib bbLib ?cell tb ?view if(post bbConfig(tb) "schematic"))
    asi = sevEnvironment(ses)
    asiRemoveAllModelLibSelection(asi)
    asiAddModelLibSelection(asi bbModel corner)
    an = asiGetAnalysis(asi 'tran)
    asiSetAnalysisFieldVal(an "stop" sprintf(nil "%gn" bbStop * 1e9))
    asiSetAnalysisFieldVal(an "errpreset" "moderate")
    asiSetAnalysisOptionVal(an 'maxstep "10p")
    asiEnableAnalysis(an)
    ; chi luu nut cap cao nhat + dong qua V0 (file save_v0.scs): ban luu tat ca cho 256 chu ky ra gan 1 GB
    asiSetKeepOptionVal(asi 'save "lvlpub")
    asiSetKeepOptionVal(asi 'nestlvl "1")
    asiSetKeepOptionVal(asi 'currents "selected")
    asiSetEnvOptionVal(asi 'definitionFiles list(bbSaveFile()))
    sevAddExpression(ses "SO CHU KY DUNG" sprintf(nil "bbCheck(\"%s\")" tag) ?plottingEnabled t)
    sevAddExpression(ses "tong so chu ky" "bbNCyc()" ?plottingEnabled t)
    when(tb == "tb_BILBO_8BIT_256"
      sevAddExpression(ses "so trang thai (256 = du)" "bbStates()" ?plottingEnabled t))
    sevAddExpression(ses "tre CLK->Q lon nhat (ps)" "round(10 * bbDelay()) / 10.0" ?plottingEnabled t)
    sevAddExpression(ses "cong suat TB (uW)" "round(-1.2e7 * average(IT(\"/V0/PLUS\"))) / 10.0" ?plottingEnabled t)
    sevAddExpression(ses "nang luong / chu ky (fJ)" "round(-1.2e16 * 2e-9 * average(IT(\"/V0/PLUS\"))) / 10.0" ?plottingEnabled t)
    system(sprintf(nil "rm -rf %s/%s/%s" ddGetObj(bbLib)~>readPath tb st))
    asiSaveState(asi ?name st ?option 'cellview)
    ses))

; ViVA: CLK, RST, C1, C0, Q0..Q7 (moi net mot strip) + Q[7:0] thap phan; luu png vao thu muc dir
procedure(bbView(tag psf dir)
  let((w k dec)
    openResults(psf) selectResult('tran)
    w = awvCreatePlotWindow()
    k = 0
    foreach(n list("CLK" "RST" "C1" "C0" "Q0" "Q1" "Q2" "Q3" "Q4" "Q5" "Q6" "Q7")
      k = k + 1
      awvPlotWaveform(w list(VT(strcat("/" n))) ?expr list(n) ?stripNumber list(k)))
    ; Q[7:0] thap phan: moi bit qua ham bac thang muc VDD/2
    dec = 0
    for(i 0 7 dec = dec + (2 ** i) / (1 + exp(-200 * (VT(sprintf(nil "/Q%d" i)) - 0.6))))
    k = k + 1
    awvPlotWaveform(w list(dec) ?expr list("Q[7:0]") ?stripNumber list(k))
    awvSetDisplayMode(w "strip")
    createDir(dir)
    awvSaveWindowImage(w dir tag nil ?format "png")
    printf("BB_VIEW %s: %d strip\n" tag k)
    w))
