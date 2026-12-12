;; tb_ade.il -- testbench TV2 trong Virtuoso: schematic TB_<TEN> (lib TV2_TSPC) dung tu tb_<ten>.scs,
;; nguon vpwlf / vpulse / vdc (analogLib); phien ADE L chay va do; ViVA ve dang song.
;; Nap trong CIW: load("<thu muc tb_ade>/tb_ade.il")  (huong dan: Nguyen_Phuoc_An/HUONG_DAN_TEST.md)
;;   tbBuild("TSPC_DFF_R")               -> schematic TV2_TSPC/TB_TSPC_DFF_R
;;   tv2Ade("TSPC_DFF_R" "NN")           -> phien ADE L truoc layout, state ade_NN (them t_pcq, cong suat clock, setup/hold)
;;   tv2Ade("TSPC_DFF_R" "NN" ?post t)   -> sau layout: config view "post", cell TSPC dung view av_extracted
tbLib = "TV2_TSPC"
tbDir = or(getShellEnvVar("TB_DIR") strcat(getShellEnvVar("HOME") "/TV2_PROJ/tb_ade"))          ; ban sao tb/*.scs, tb/*.exp + thu muc pwl/
tbModel = or(getShellEnvVar("TB_MODEL") strcat(getShellEnvVar("HOME") "/cadence/gpdk090_v4.6/models/spectre/gpdk090.scs"))   ; file model gpdk090 (section NN/SS/FF)

procedure(tbWire(cv x1 y1 x2 y2 net)
  let((w)
    w = car(schCreateWire(cv "draw" "full" list(x1:y1 x2:y2) 0.0625 0.0625 0.0))
    when(net
      schCreateWireLabel(cv w (x1 + x2) / 2:(y1 + y2) / 2 + 0.03125 net "lowerCenter" "R0" "stick" 0.0625 nil))
    w))

; tham so tran cua tb: list(list("stop" "512n") list("maxstep" "20p") list("errpreset" "moderate"))
procedure(tbTran(tb)
  let((p line res)
    p = infile(sprintf(nil "%s/tb_%s.scs" tbDir tb))
    while(gets(line p)
      when(rexMatchp("^[A-Za-z_0-9]+ tran " line)
        foreach(w cddr(parseString(line " \n"))
          when(index(w "=") res = cons(parseString(w "=") res)))))
    close(p)
    reverse(res)))

; doc file .scs: list(list('V ten net+ net- thamso) list('X ten nets cell thamso))
; "parameters vdd=1.2" duoc thay vao gia tri nguon (dc=vdd -> 1.2)
procedure(tbParse(file)
  let((p line tok res par head tail)
    par = makeTable("par" nil)
    p = infile(file)
    while(gets(line p)
      tok = parseString(line " ()\n")
      cond(
        (car(tok) == "parameters"
          foreach(w cdr(tok) when(index(w "=") par[car(parseString(w "="))] = cadr(parseString(w "=")))))
        (nth(3 tok) == "vsource" && rexMatchp("^[A-Za-z_][A-Za-z0-9_]* *(" line)
          res = cons(list('V car(tok) nth(1 tok) nth(2 tok)
                          mapcar(lambda((w) let((kv) kv = parseString(w "=")
                                   if(cadr(kv) && par[cadr(kv)] strcat(car(kv) "=" par[cadr(kv)]) w)))
                                 nthcdr(4 tok))) res))
        (rexMatchp("^[A-Za-z_][A-Za-z0-9_]* *([^)]*) *[A-Za-z_]" line)
          head = parseString(car(parseString(line ")")) " (")
          tail = parseString(cadr(parseString(line ")")) " \n")
          res = cons(list('X car(head) cdr(head) car(tail) cdr(tail)) res))))
    close(p)
    reverse(res)))

; noi moi chan instance ra mot doan day 0,375 co nhan ten net
procedure(tbStubs(cv inst nets)
  let((bb px py side n)
    bb = inst~>master~>bBox
    foreach((term net) inst~>master~>terminals nets
      n = car(term~>pins)~>fig~>bBox
      px = (caar(n) + caadr(n)) / 2  py = (cadar(n) + cadadr(n)) / 2
      side = cond((px <= caar(bb) + 0.05 'l) (px >= caadr(bb) - 0.05 'r) (py >= cadadr(bb) - 0.05 't) (t 'b))
      px = px + car(inst~>xy)  py = py + cadr(inst~>xy)
      case(side
        (l tbWire(cv px - 0.375 py px py net))
        (r tbWire(cv px py px + 0.375 py net))
        (t tbWire(cv px py px py + 0.375 net))
        (b tbWire(cv px py - 0.375 px py net))))))

; cell lay tu thu vien khac tbLib (so sanh voi TV1) va thu tu chan cua subckt Spectre tuong ung (symbol co thu tu khac)
tbCellLib = list(list("MS_DFF_SetReset" "VLSI_TV1") list("INV_QB" "VLSI_TV1"))
tbTermOrder = list(list("MS_DFF_SetReset" list("D" "CLK" "CLKB" "SET" "RESET" "Q" "Q_bar" "VDD" "GND"))
                   list("INV_QB" list("Q" "Q_bar" "VDD" "GND")))
; net theo thu tu chan cua symbol
procedure(tbOrderNets(m nets)
  let((ord) ord = cadr(assoc(m~>cellName tbTermOrder))
    if(ord mapcar(lambda((tm) nth(car(setof(i tbIota(length(ord)) nth(i ord) == tm~>name)) nets)) m~>terminals) nets)))

procedure(tbBuild(tb)
  let((cv items k sx sy x m inst nets w pf v pwl res)
    cv = dbOpenCellViewByType(tbLib upperCase(strcat("TB_" tb)) "schematic" "schematic" "w")
    items = tbParse(sprintf(nil "%s/tb_%s.scs" tbDir tb))
    createDir(sprintf(nil "%s/pwl" tbDir))  createDir(sprintf(nil "%s/pwl/%s" tbDir tb))
    ; nguon: luoi 16 hang, moi cot 2,0
    k = 0
    foreach(it items
      when(car(it) == 'V
        sx = -4.0 - 2.0 * (k / 16)  sy = 20.0 - 1.5 * mod(k 16)  k++
        v = nth(4 it)
        cond((car(v) == "type=pwl"
          pf = sprintf(nil "%s/pwl/%s/%s.pwl" tbDir tb nth(2 it))
          pwl = outfile(pf)
          w = cdr(cdr(v))                         ; bo "type=pwl" "wave=["
          while(w && car(w) != "]"
            fprintf(pwl "%s %s\n" car(w) cadr(w))  w = cddr(w))
          close(pwl)
          inst = dbCreateParamInstByMasterName(cv "analogLib" "vpwlf" "symbol" nth(1 it) sx:sy "R0" 1
                   list(list("fileName" "string" pf))))
          (car(v) == "type=pulse"                ; val0 val1 delay rise fall width period -> vpulse
            inst = dbCreateParamInstByMasterName(cv "analogLib" "vpulse" "symbol" nth(1 it) sx:sy "R0" 1
                     setof(x mapcar(lambda((w) let((kv k) kv = parseString(w "=")
                                      k = cadr(assoc(car(kv) '(("val0" "v1") ("val1" "v2") ("delay" "td") ("rise" "tr")
                                                               ("fall" "tf") ("width" "pw") ("period" "per"))))
                                      k && list(k "string" cadr(kv))))
                                    cdr(v)) x)))
          (t
            inst = dbCreateParamInstByMasterName(cv "analogLib" "vdc" "symbol" nth(1 it) sx:sy "R0" 1
                     list(list("vdc" "string" cadr(parseString(car(v) "=")))))))
        tbWire(cv sx sy sx sy + 0.375 nth(2 it))
        tbWire(cv sx sy - 0.375 sx sy - 0.625 nil)
        dbCreateInstByMasterName(cv "analogLib" "gnd" "symbol" nil sx:sy - 0.625 "R0")))
    ; khoi can thu: mot hang, cach nhau 3,0
    x = 2.0
    foreach(it items
      when(car(it) == 'X
        when(nth(3 it) == "dff_mau" && !ddGetObj(tbLib "dff_mau" "symbol") tbDffCell())
        m = dbOpenCellViewByType(or(cadr(assoc(nth(3 it) tbCellLib)) tbLib) nth(3 it) "symbol")
        unless(m error("thieu symbol %s" nth(3 it)))
        inst = dbCreateInst(cv m nth(1 it) x - caar(m~>bBox):-cadar(m~>bBox) "R0")
        foreach(w nth(4 it)                       ; tham so instance (dff_mau q0=0)
          when(index(w "=") dbCreateProp(inst car(parseString(w "=")) "string" cadr(parseString(w "=")))))
        tbStubs(cv inst tbOrderNets(m nth(2 it)))
        x = x + caadr(m~>bBox) - caar(m~>bBox) + 3.0))
    res = schCheck(cv)
    dbSave(cv)
    printf("TB_BUILD %s: %d nguon, %d khoi, schCheck loi=%L canh bao=%L\n" cv~>cellName k
           length(setof(i cv~>instances i~>libName == tbLib)) car(res) cadr(res))
    cv))

; ---------------- do trong ADE ----------------
; bang mong doi tb/<ten>.exp: T, MARGIN, STRICT, OUT, V <k> <do tre> <bit> ; <mo ta>
unless(boundp('tbE) && tbE tbE = makeTable("tbE" nil))   ; nap lai file khong xoa bang dang dung
tbCur = ""                                      ; corner dang chay (ghi vao log)
procedure(tbReadExp(tb)
  let((p line tok e vs)
    e = makeTable("e" nil)  e['strict] = 0
    p = infile(sprintf(nil "%s/tb_%s.exp" tbDir tb))
    while(gets(line p)
      line = car(parseString(line "\n")) || ""
      tok = parseString(line " ")
      when(tok
        case(car(tok)
          ("T" e['T] = evalstring(cadr(tok)))
          ("MARGIN" e['M] = evalstring(cadr(tok)))
          ("STRICT" e['strict] = atoi(cadr(tok)))
          ("OUT" e['out] = cdr(tok))
          ("V" vs = cons(list(atoi(nth(1 tok)) atoi(nth(2 tok)) nth(3 tok)
                              if(index(line ";") substring(index(line ";") 3) "")) vs)))))
    close(p)
    e['vec] = reverse(vs)
    tbE[tb] = e))

; dien ap ngo ra o diem lay mau (k+1)T - MARGIN
procedure(tbGot(e net k) value(VT(strcat("/" net)) (k + 1) * e['T] - e['M]))
procedure(tbBitOk(e w g)
  cond((w == "x" t)
       (e['strict] == 1 if(w == "1" g > 1.08 g < 0.12))
       (t (g > 0.6) == (w == "1"))))
; 1 = vector k dung het moi bit mong doi, 0 = sai
procedure(tbVec(tb k)
  let((e v ok)
    e = tbE[tb]  v = nth(k e['vec])  ok = 1
    foreach((o i) e['out] tbIota(length(e['out]))
      unless(tbBitOk(e substring(nth(2 v) i + 1 1) tbGot(e o k)) ok = 0))
    ok))
procedure(tbIota(n) let((l) for(i 0 n - 1 l = cons(i l)) reverse(l)))

; nhom ngo ra PREFIXn thanh bus: list(list(ten list(chi so bit tu LSB)))
procedure(tbBuses(outs)
  let((b key lst)
    foreach((o i) outs tbIota(length(outs))
      key = o
      while(rexMatchp("[0-9]$" key) && rexMatchp("[A-Za-z_]" key) key = substring(key 1 strlen(key) - 1))
      when(key == o || !rexMatchp("^[A-Za-z_]+[0-9]+$" o) key = o)
      lst = assoc(key b)
      if(lst then rplacd(lst list(append(cadr(lst) list(i)))) else b = append(b list(list(key list(i))))))
    b))
procedure(tbBusVal(bits idx)   ; bits: chuoi "01x..", tra so hoac nil neu co x
  let((s) s = 0
    foreach((i j) idx tbIota(length(idx))
      case(substring(bits i + 1 1) ("1" s = s + (1 << j)) ("x" s = nil)))
    s))

; in bang tung vector ra CIW (CDS.log), tra so vector dung
procedure(tbSummary(tb @optional (corner tbCur))
  let((e B ok got line nb p)
    e = tbE[tb]  B = tbBuses(e['out])  ok = 0
    printf("\n==== %s %s: %d vector, T = %g ns, lay mau (k+1)T - %g ps, %s ====\n" tb corner length(e['vec])
           e['T] * 1e9 e['M] * 1e12 if(e['strict] == 1 "STRICT (<=10% / >=90% VDD)" "nguong VDD/2"))
    printf("%3s %-5s %s   mo ta\n" "k" "kq" buildString(mapcar(lambda((b) sprintf(nil "%s(mong/thuc)" car(b))) B) "  "))
    foreach(v e['vec]
      got = buildString(mapcar(lambda((o) if(tbGot(e o car(v)) > 0.6 "1" "0")) e['out]) "")
      nb = tbVec(tb car(v))  ok = ok + nb
      line = mapcar(lambda((b) sprintf(nil "%s=%L/%L" car(b) tbBusVal(nth(2 v) cadr(b)) tbBusVal(got cadr(b)))) B)
      printf("%3d %-5s %s   %s\n" car(v) if(nb == 1 "PASS" "FAIL") buildString(line "  ") nth(3 v)))
    printf("==== %s %s: %s %d/%d vector dung ====\n" tb corner if(ok == length(e['vec]) "PASS" "FAIL") ok length(e['vec]))
    p = -1.2e6 * average(IT(sprintf(nil "/%s/PLUS" e[(quote vsrc)] || "VVDD")))
    printf("     tre lon nhat %.1f ps, cong suat TB %.2f uW, nang luong/phep %.4f pJ\n" tbDelay(tb) p p * e['T] * 1e6)
    ok))

; tre lon nhat (ps): lan cat VDD/2 cuoi cung cua cac ngo ra trong chu ky vector co do tre (cot 2 = 1), tinh tu kT + 10 ps
procedure(tbDelay(tb)
  let((e worst c xv tc k d)
    e = tbE[tb]  worst = 0.0
    foreach(o e['out]
      c = cross(VT(strcat("/" o)) 0.6 1 "either" t "time")     ; song: moi diem = mot lan cat
      when(c && !numberp(c)
        xv = drGetWaveformXVec(c)
        for(i 0 drVectorLength(xv) - 1
          tc = drGetElem(xv i)  k = floor(tc / e['T])
          when(k < length(e['vec]) && cadr(nth(k e['vec])) == 1
            d = tc - k * e['T] - 10e-12
            when(d > worst worst = d)))))
    worst * 1e12))

; ---------------- phien ADE L ----------------
procedure(tbAde(tb corner @key (post nil) (plotNets nil) (vars nil) (tagx nil) (extra nil))
  let((ses asi an e cell vsrc tag view)
    cell = upperCase(strcat("TB_" tb))
    e = tbReadExp(tb)
    tag = cond((listp(post) && post strcat(corner "_post_" lowerCase(cadar(post)))) (post strcat(corner "_post")) (t corner))
    when(tagx tag = strcat(tag "_" tagx))
    tbCur = tag
    ; nguon cap VDD (Vvdd hoac VVDD) de do cong suat
    vsrc = car(setof(it tbParse(sprintf(nil "%s/tb_%s.scs" tbDir tb)) car(it) == 'V && nth(2 it) == "VDD"))
    vsrc = if(vsrc nth(1 vsrc) "VVDD")
    e[(quote vsrc)] = vsrc
    view = if(post tbConfig(tb post) "schematic")
    ; moi corner mot thu muc du an rieng (~/simulation/<corner>) de chay song song khong ghi de psf
    envSetVal("asimenv.startup" "projectDir" 'string sprintf(nil "%s/simulation/%s" getShellEnvVar("HOME") corner))
    ses = sevStartSession(?lib tbLib ?cell cell ?view view)
    asi = sevEnvironment(ses)
    asiRemoveAllModelLibSelection(asi)
    asiAddModelLibSelection(asi tbModel corner)
    an = asiGetAnalysis(asi 'tran)
    ; stop / maxstep / errpreset lay tu dong "tran" cua tb/<ten>.scs (giong mo phong goc)
    foreach(kv tbTran(tb)
      if(car(kv) == "maxstep" then asiSetAnalysisOptionVal(an 'maxstep cadr(kv))
        else asiSetAnalysisFieldVal(an car(kv) cadr(kv))))
    asiEnableAnalysis(an)
    ; bien thiet ke (quet kich thuoc): list(list("wn" "240n") ...)
    when(vars asiSetDesignVarList(asi vars))
    ; flip-flop mau (vong kin) chi co netlist: Setup > Simulation Files > Definition Files
    ; khoi chi co netlist (dff_mau, CFSR_FB_OPT16 cua TV3): Definition Files = tbDir/<cell>.scs
    let((df) df = setof(f mapcar(lambda((c) tbUses(tb c) && strcat(tbDir "/" c ".scs")) list("dff_mau" "CFSR_FB_OPT16")) f)
      when(df asiSetEnvOptionVal(asi 'definitionFiles df)))
    asiSetKeepOptionVal(asi 'save "allpub")
    asiSetKeepOptionVal(asi 'nestlvl "1")             ; chi luu net cap testbench
    asiSetKeepOptionVal(asi 'currents "all")
    ; Outputs: so do truoc, roi tung vector (1 = dung), cuoi cung song can ve (ADE L chi tinh dong co bat Plot)
    sevAddExpression(ses "SO VECTOR DUNG" sprintf(nil "tbSummary(\"%s\" \"%s\")" tb tag) ?plottingEnabled t)
    when(exists(v e['vec] cadr(v) == 1)             ; chi tb co vector do tre (cot 2 = 1)
      sevAddExpression(ses "tre lon nhat (ps)" sprintf(nil "tbDelay(\"%s\")" tb) ?plottingEnabled t))
    sevAddExpression(ses "cong suat TB (uW)" sprintf(nil "-1.2e6 * average(IT(\"/%s/PLUS\"))" vsrc) ?plottingEnabled t)
    sevAddExpression(ses "nang luong / phep (pJ)"
                     sprintf(nil "-1.2e12 * %g * average(IT(\"/%s/PLUS\"))" e['T] vsrc) ?plottingEnabled t)
    ; do them (TV2: t_pcq, cong suat clock, setup/hold): list(list(ten bieu_thuc) ...), dat truoc cac dong vector
    foreach(x extra sevAddExpression(ses car(x) cadr(x) ?plottingEnabled t))
    foreach(v e['vec]
      sevAddExpression(ses sprintf(nil "v%02d %s  (mong %s)" car(v) nth(3 v) nth(2 v))
                       sprintf(nil "tbVec(\"%s\" %d)" tb car(v)) ?plottingEnabled t))
    foreach(n plotNets
      sevAddExpression(ses n sprintf(nil "VT(\"/%s\")" n) ?plottingEnabled t))
    ; xoa state cu truoc de ADE khong hoi "Overwrite saved state" (hop thoai chan phien)
    system(sprintf(nil "rm -rf %s/%s/ade_%s" ddGetObj(tbLib)~>readPath cell tag))
    asiSaveState(asi ?name sprintf(nil "ade_%s" tag) ?option 'cellview)
    ses))

; chay callback CDF gpdk090 (w -> as ad ps pd) cho moi MOS trong cac schematic cua lib; ve bang lenh chi dat w
; nen as/ad giu mac dinh cua w = 120n
procedure(tbFixCdf(lib)
  let((cv k n)
    n = 0
    foreach(c ddGetObj(lib)~>cells
      when(!rexMatchp("^[Tt][Bb]_" c~>name) && ddGetObj(lib c~>name "schematic")
        cv = dbOpenCellViewByType(lib c~>name "schematic" "schematic" "a")  k = 0
        foreach(i cv~>instances
          when(i~>libName == "gpdk090" && member(i~>cellName list("nmos1v" "pmos1v"))
            cdfgData = cdfGetInstCDF(i)  cdfgForm = nil
            PasCdfFormInit(cdfgData)  evalstring(cdfgData~>w~>callback)  k++))
        when(k > 0 schCheck(cv) dbSave(cv) n = n + k)
        dbClose(cv)))
    printf("TB_FIXCDF %s: %d MOS\n" lib n)
    n))

; ---------------- ViVA: khung strip, bus hien gia tri thap phan ----------------
; gia tri thap phan cua bus tu cac bit (LSB truoc), muc logic = buoc doc tai VDD/2
procedure(tbDec(names)
  let((s)
    s = 0
    foreach((n i) names tbIota(length(names))
      s = s + (1 << i) / (1 + exp(-200 * (VT(strcat("/" n)) - 0.6)))) 
    s))
; nhom: list(list(nhan list(ten bit LSB truoc))) ; bus 1 bit ve dang analog
procedure(tbGroups(names)
  mapcar(lambda((b) list(car(b) mapcar(lambda((i) nth(i names)) cadr(b)))) tbBuses(names)))
; ve cua so ViVA moi: dau vao (bus/bit) roi dau ra, moi nhom mot strip; luu anh png vao tbDir/img
procedure(tbView(tb corner @optional (inSel nil) (psf nil))
  let((e ins w k grp lab wave)
    e = tbE[tb] || tbReadExp(tb)
    ins = setof(n mapcar(lambda((it) nth(2 it)) setof(it tbParse(sprintf(nil "%s/tb_%s.scs" tbDir tb)) car(it) == 'V))
                !member(n list("VDD" "GND" "VSS")))
    ; nguon Qk_s di qua 2 INV_X1 dem thanh Qk: ve net sau dem (dung muc vao mach)
    ins = mapcar(lambda((n) if(rexMatchp("_s$" n) substring(n 1 strlen(n) - 2) n)) ins)
    when(inSel ins = setof(n ins member(n inSel)))
    when(psf openResults(psf))
    selectResult('tran)
    w = awvCreatePlotWindow()
    k = 0
    foreach(g append(tbGroups(ins) tbGroups(e['out]))
      k++
      if(length(cadr(g)) > 1 then
        ; bit lien tuc 0..n-1 -> "Q[7:0]", khong lien tuc (XORTAP8: Q0 Q5 Q6 Q7) -> "Q7,Q6,Q5,Q0" (MSB truoc)
        lab = if(cadr(g) == mapcar(lambda((i) sprintf(nil "%s%d" car(g) i)) tbIota(length(cadr(g))))
                 sprintf(nil "%s[%d:0]" car(g) length(cadr(g)) - 1)
                 buildString(reverse(cadr(g)) ","))
        wave = tbDec(cadr(g))
      else
        lab = car(cadr(g))  wave = VT(strcat("/" lab)))
      awvPlotWaveform(w list(wave) ?expr list(lab) ?stripNumber list(k)))
    awvSetDisplayMode(w "strip")
    createDir(strcat(tbDir "/img"))
    awvSaveWindowImage(w strcat(tbDir "/img") sprintf(nil "%s_%s" tb corner) nil ?format "png")
    printf("TB_VIEW %s %s: %d strip, anh %s/img/%s_%s.png\n" tb corner k tbDir tb corner)
    w))

; doi corner cho phien ADE dang mo (giu Outputs), luu state ade_<corner>
procedure(tbCorner(ses corner)
  let((asi cell)
    tbCur = corner
    asi = sevEnvironment(ses)
    asiRemoveAllModelLibSelection(asi)
    asiAddModelLibSelection(asi tbModel corner)
    cell = asiGetSession(ses)~>cellName || ""
    t))


; tb co dung cell nay khong
procedure(tbUses(tb cellName)
  exists(it tbParse(sprintf(nil "%s/tb_%s.scs" tbDir tb)) car(it) == 'X && nth(3 it) == cellName))

; config view cho TB_<TEN>: cell can thu dung view av_extracted (trich ky sinh sau layout).
; post = t: moi cell khac INV_X1 (dem/tai) va dff_mau, lay trong tbLib, view "post".
; post = list(list(cell lib) ...): chi dinh lib cua cell, view "post_<lib>".
procedure(tbConfig(tb post)
  let((cell binds vname cfg)
    cell = upperCase(strcat("TB_" tb))
    binds = if(listp(post) post
               mapcar(lambda((c) list(c tbLib))
                      setof(c tbUniq(mapcar(lambda((it) nth(3 it))
                                setof(it tbParse(sprintf(nil "%s/tb_%s.scs" tbDir tb)) car(it) == 'X)))
                            !member(c list("INV_X1" "dff_mau")))))
    vname = if(listp(post) strcat("post_" cadar(post)) "post")
    ; ghi thang cellview config (master.tag + expand.cfg): cu phap "cell <lib>.<cell> binding <lib>.<cell>:<view>;"
    let((d f)
      d = sprintf(nil "%s/%s/%s" ddGetObj(tbLib)~>readPath cell vname)
      system(sprintf(nil "mkdir -p %s && rm -f %s/*.cdslck*" d d))
      f = outfile(strcat(d "/master.tag"))  fprintf(f "-- Master.tag File, Rev:1.0\nexpand.cfg\n")  close(f)
      f = outfile(strcat(d "/expand.cfg"))
      fprintf(f "config %s;\ndesign %s.%s:schematic;\nliblist %s;\n" cell tbLib cell buildString(tbUniq(cons(tbLib mapcar((quote cadr) binds))) ", "))   ; lib cua cell binding phai nam trong liblist
      ; cell co schematic dung o schematic (hoac av_extracted neu co binding); cell chi co symbol (dff_mau) dung o symbol + CDF
      fprintf(f "viewlist spectre, schematic, symbol;\nstoplist spectre, symbol;\n")
      foreach(b binds fprintf(f "cell %s.%s binding %s.%s:av_extracted;\n" tbLib car(b) cadr(b) car(b)))
      fprintf(f "endconfig\n")
      close(f)
      ddsRefresh())
    printf("TB_CONFIG %s/%s: %L -> av_extracted\n" cell vname binds)
    vname))

; symbol + CDF cho flip-flop mau dff_mau (D CLK Q, tham so q0) trong tbLib; mo hinh nam trong tbDir/dff_mau.scs
procedure(tbDffCell()
  let((cv cdf)
    cv = dbOpenCellViewByType(tbLib "dff_mau" "symbol" "schematicSymbol" "w")
    dbCreateRect(cv list("device" "drawing") list(0:0 1.0:1.0))
    foreach(pp list(list("D" "input" 0.0 0.75) list("CLK" "input" 0.0 0.25) list("Q" "output" 1.0 0.5))
      let((r net x y)
        x = nth(2 pp)  y = nth(3 pp)
        r = dbCreateRect(cv list("pin" "drawing") list(x - 0.03125:y - 0.03125 x + 0.03125:y + 0.03125))
        net = dbCreateNet(cv car(pp))
        dbCreateTerm(net car(pp) cadr(pp))
        dbCreatePin(net r car(pp))
        dbCreateLabel(cv list("pin" "drawing") if(x == 0.0 x + 0.1:y x - 0.1:y) car(pp)
                      if(x == 0.0 "centerLeft" "centerRight") "R0" "stick" 0.0625)))
    dbCreateLabel(cv list("device" "label") 0.5:1.1 "[@instanceName]" "lowerCenter" "R0" "stick" 0.0625)
    dbCreateLabel(cv list("device" "label") 0.5:0.5 "dff_mau" "centerCenter" "R0" "stick" 0.0625)
    dbSave(cv)  dbClose(cv)
    cdf = cdfGetBaseCellCDF(ddGetObj(tbLib "dff_mau")) || cdfCreateBaseCellCDF(ddGetObj(tbLib "dff_mau"))
    unless(cdfFindParamByName(cdf "q0")
      cdfCreateParam(cdf ?name "q0" ?prompt "q0 (muc dau)" ?type "string" ?defValue "0"))
    cdf->simInfo = list(nil 'spectre list(nil 'termOrder list("D" "CLK" "Q") 'componentName "dff_mau"
                                           'instParameters list('q0) 'otherParameters nil 'netlistProcedure nil))
    cdfSaveCDF(cdf)
    printf("TB_DFF dff_mau: symbol + CDF (q0), mo hinh %s/dff_mau.scs\n" tbDir)
    t))

; bo phan tu trung, giu thu tu
procedure(tbUniq(l) let((r) foreach(x l unless(member(x r) r = cons(x r))) reverse(r)))

; in lai bang tung vector (va tre, cong suat) tu ket qua da luu, khong chay lai mo phong:
;   tbReport("TSPC_DFF_R" "NN")         -> doc ~/simulation/NN/TB_TSPC_DFF_R/spectre/schematic/psf
;   tbReport("TSPC_DFF_R" "NN" "post")  -> ban sau layout (view config "post")
procedure(tbReport(tb corner @optional (view "schematic"))
  let((e psf vsrc tag)
    e = tbReadExp(tb)
    vsrc = car(setof(it tbParse(sprintf(nil "%s/tb_%s.scs" tbDir tb)) car(it) == 'V && nth(2 it) == "VDD"))
    e['vsrc] = if(vsrc nth(1 vsrc) "VVDD")
    psf = sprintf(nil "%s/simulation/%s/%s/spectre/%s/psf" getShellEnvVar("HOME") corner upperCase(strcat("TB_" tb)) view)
    tag = cond((view == "schematic" corner) (view == "post" strcat(corner "_post")) (t strcat(corner "_" lowerCase(view))))
    openResults(psf)  selectResult('tran)
    tbSummary(tb tag)))

; bien the: chep schematic + symbol cua cell goc sang cell moi, doi master mot so instance (symbol cung vi tri chan)
;   tbVariant("<cell goc>" "<cell moi>" list(list("<instance>" "<cell thay>")))
procedure(tbVariant(src dst swaps)
  let((cv inst m new res)
    ; bo ban cu dang mo trong bo nho (neu dung lai ten cell)
    foreach(c dbGetOpenCellViews() when(c~>cellName == dst && c~>libName == tbLib dbPurge(c)))
    foreach(v list("symbol" "schematic")
      dbCopyCellView(dbOpenCellViewByType(tbLib src v) tbLib dst v nil nil t))
    cv = dbOpenCellViewByType(tbLib dst "schematic" "schematic" "a")
    foreach(sw swaps
      inst = car(setof(i cv~>instances i~>name == car(sw)))
      m = dbOpenCellViewByType(tbLib cadr(sw) "symbol")
      let((xy ori) xy = inst~>xy  ori = inst~>orient
        dbDeleteObject(inst)
        new = dbCreateInst(cv m car(sw) xy ori)))
    res = schCheck(cv)
    dbSave(cv)
    printf("TB_VARIANT %s: %L, schCheck loi=%L canh bao=%L
" dst
           mapcar(lambda((i) list(i~>name i~>cellName)) setof(i cv~>instances i~>libName == tbLib)) car(res) cadr(res))
    cv))

; cell quet kich thuoc: chep cell, dat W cua cac MOS theo bien thiet ke; as/ad/ps/pd viet theo cong thuc CDF gpdk090 (dai 0,28 um)
;   tbSizeVar("TSPC_DFF_R" "TSPC_DFF_R_SW" list(list("M4" "wn") list("M6" "wp")))
procedure(tbSizeVar(src dst sets)
  let((cv inst)
    foreach(v list("symbol" "schematic")
      dbCopyCellView(dbOpenCellViewByType(tbLib src v) tbLib dst v nil nil t))
    cv = dbOpenCellViewByType(tbLib dst "schematic" "schematic" "a")
    foreach(st sets
      inst = car(setof(i cv~>instances i~>name == car(st)))
      foreach(kv list(list("w" "%s") list("fw" "%s") list("as" "%s*0.28u") list("ad" "%s*0.28u")
                      list("ps" "2*(%s+0.28u)") list("pd" "2*(%s+0.28u)"))
        dbReplaceProp(inst car(kv) "string" sprintf(nil cadr(kv) cadr(st)))))
    schCheck(cv)  dbSave(cv)
    printf("TB_SIZEVAR %s: %L
" dst mapcar(lambda((st) let((i) i = car(setof(x cv~>instances x~>name == car(st))) list(i~>name i~>w i~>as))) sets))
    cv))

; ---------------- TV2: do flip-flop (t_pcq, cong suat clock, setup, hold) ----------------
; thoi diem cat VDD/2 cua mot net: list so (s), dir "rising" | "falling" | "either"
procedure(tv2X(net dir)
  let((c xv l)
    c = cross(VT(strcat("/" net)) 0.6 1 dir t "time")
    when(c && !numberp(c)
      xv = drGetWaveformXVec(c)
      for(i 0 drVectorLength(xv) - 1 l = cons(drGetElem(xv i) l)))
    when(numberp(c) l = list(c))
    reverse(l)))
; t_pcq trung binh (ps): moi lan Q cat VDD/2 theo huong dir, tinh tu canh len CLK gan nhat truoc do (trong 1 ns);
; bo lan Q doi do RST/SET (chan dieu khien doi giua canh CLK va Q)
procedure(tv2Tpcq(dir @optional (q "Q") (clk "CLK"))
  let((ck s n rs)
    ck = tv2X(clk "rising")  s = 0.0  n = 0
    rs = append(car(errset(tv2X("RST" "either"))) car(errset(tv2X("SET" "either"))))
    foreach(tq tv2X(q dir)
      let((tc) tc = car(last(setof(c ck c < tq)))
        when(tc && tq - tc < 1e-9 && !exists(r rs r > tc && r < tq) s = s + tq - tc n++)))
    if(n > 0 s / n * 1e12 0.0)))
; cong suat clock (uW): mach lai clock CMOS lay tu VDD phan dien tich nap vao chan CLK (dong nguon CLK chay ra),
; P = VDD x trung binh max(-I, 0); (V x I cua nguon ly tuong ~ 0 vi nap / xa tu cong khong ton hao)
procedure(tv2Pclk() let((i) i = IT("/VCLK/PLUS") 1.2e6 * average((abs(i) - i) / 2)))
; nang luong clock moi chu ky (fJ)
procedure(tv2Eclk(tb) tv2Pclk() * (tbE[tb] || tbReadExp(tb))['T] * 1e9)

; quet setup / hold: moi chu ky k (canh CLK thu k) mot lan D doi; tra list(list(huong offset tCQ) ...) ps, tCQ nil = khong chot dung
; setup: D doi thu j (j = 0..) o canh j+1 - t_DC ; hold: D doi thu j (j >= 1) o canh j + t_CD, D doi thu 0 dat gia tri chu ky 1
procedure(tv2Sweep(kind)
  let((ck dx qx res k tc td tq dir)
    ck = tv2X("CLK" "rising")  dx = tv2X("D" "either")  qx = tv2X("Q" "either")
    for(j if(kind == "hold" 1 0) length(dx) - 1
      k = if(kind == "hold" j j + 1)
      when(k < length(ck)
        tc = nth(k ck)  td = nth(j dx)
        tq = car(setof(q qx q > tc && q < tc + 1e-9))
        ; huong cua gia tri phai chot: setup -> D doi thu j len khi j chan; hold -> gia tri truoc lan doi j (len khi j le)
        dir = if(kind == "hold" if(oddp(j) "len" "xuong") if(evenp(j) "len" "xuong"))
        ; Q sau canh 0,9 ns phai bang gia tri do; sai (chot tre / chot gia tri moi) -> tq = nil
        unless((value(VT("/Q") tc + 0.9e-9) > 0.6) == (dir == "len") tq = nil)
        res = cons(list(dir if(kind == "hold" (td - tc) * 1e12 (tc - td) * 1e12) tq && (tq - tc) * 1e12) res)))
    reverse(res)))
; setup / hold (ps): offset nho nhat con chot dung va t_CQ <= 1,1 x t_CQ chu ky dau cung huong (truoc lan sai dau tien), lay huong xau hon
procedure(tv2Limit(kind @optional (pr nil))
  let((rs worst)
    rs = tv2Sweep(kind)  worst = nil
    foreach(dir list("len" "xuong")
      let((pts ref best stop)
        pts = setof(p rs car(p) == dir)  ref = caddr(car(pts))
        foreach(p pts
          unless(stop
            if(caddr(p) && caddr(p) <= 1.1 * ref then best = cadr(p) else stop = t)))
        when(pr printf("  %s %s: t_CQ chuan %.1f ps, %s = %L ps\n" kind dir ref kind best))
        when(best && (!worst || best > worst) worst = best)))
    worst))
; in bang quet ra CIW
procedure(tv2Table(kind)
  printf("\n==== %s %s: %s ====\n%-6s %10s %10s\n" tbCur kind if(kind == "hold" "t_CD = D doi sau canh" "t_DC = D doi truoc canh")
         "huong" if(kind == "hold" "t_CD(ps)" "t_DC(ps)") "t_CQ(ps)")
  foreach(p tv2Sweep(kind) printf("%-6s %10.1f %10s\n" car(p) cadr(p) if(caddr(p) sprintf(nil "%.1f" caddr(p)) "khong chot")))
  tv2Limit(kind t))
; ve t_CQ theo t_DC (hoac t_CD) trong ViVA, moi huong mot duong; luu anh tbDir/img/<tb>_<tag>_curve.png
procedure(tv2Curve(tb tag kind)
  let((w rs k)
    rs = tv2Sweep(kind)  w = awvCreatePlotWindow()  k = 0
    foreach(dir list("len" "xuong")
      let((pts xv yv)
        pts = sort(setof(p rs car(p) == dir && caddr(p)) lambda((a b) cadr(a) < cadr(b)))
        xv = drCreateVec('double length(pts))  yv = drCreateVec('double length(pts))
        foreach(p pts drAddElem(xv cadr(p)) drAddElem(yv caddr(p)))
        k++
        awvPlotWaveform(w list(drCreateWaveform(xv yv)) ?expr list(sprintf(nil "t_CQ (ps), D %s" dir)))))
    errset(awvSetXAxisLabel(w if(kind == "hold" "t_CD (ps)" "t_DC (ps)")))
    createDir(strcat(tbDir "/img"))
    awvSaveWindowImage(w strcat(tbDir "/img") sprintf(nil "%s_%s_curve" tb tag) nil ?format "png")
    w))

; phien ADE L cho TV2: tbAde + Outputs t_pcq, cong suat clock; tb setup/hold them gioi han va bang quet
procedure(tv2Ade(tb corner @key (post nil))
  let((ex)
    ex = list(list("t_pcq Q len (ps)" "tv2Tpcq(\"rising\")")
              list("t_pcq Q xuong (ps)" "tv2Tpcq(\"falling\")")
              list("cong suat clock (uW)" "tv2Pclk()")
              list("nang luong clock / chu ky (fJ)" sprintf(nil "tv2Eclk(\"%s\")" tb)))
    foreach(kind list("setup" "hold")
      when(rexMatchp(strcat("_" kind "$") tb)
        ex = append(ex list(list(sprintf(nil "%s (ps)" kind) sprintf(nil "tv2Table(\"%s\")" kind))))))
    tbAde(tb corner ?post post ?extra ex)))

; ---------------- TV2: so sanh voi MS-DFF cua TV1 (tb SO_SANH_TV1) ----------------
; so MOS va tong W x L cong (um2) cua schematic, de quy qua cell con
procedure(tv2Count(lib cell)
  let((cv n wl)
    cv = dbOpenCellViewByType(lib cell "schematic" "" "r")  n = 0  wl = 0.0
    foreach(i cv~>instances
      cond((i~>libName == "gpdk090" && member(i~>cellName list("nmos1v" "pmos1v"))
              n++  wl = wl + cdfParseFloatString(i~>w) * cdfParseFloatString(i~>l) * 1e12)
           ((i~>master && ddGetObj(i~>libName i~>cellName "schematic"))
              let((r) r = tv2Count(i~>libName i~>cellName)  n = n + car(r)  wl = wl + cadr(r)))))
    list(n wl)))
; cong suat lay tu nguon src (uW); clock: phan dien tich nguon clock nap vao chan (x VDD)
procedure(tv2Pcell(src) -1.2e6 * average(IT(strcat("/" src "/PLUS"))))
procedure(tv2PclkOf(src) let((i) i = IT(strcat("/" src "/PLUS")) 1.2e6 * average((abs(i) - i) / 2)))
; in bang so sanh R, S, MS ra CIW; tra muc giam cong suat clock cua R so voi MS (%)
procedure(tv2CmpTable()
  let((rows ms pct)
    rows = mapcar(lambda((f)
             let((c pc pk) c = tv2Count(nth(4 f) nth(5 f))  pc = tv2Pcell(nth(3 f))
               pk = tv2PclkOf(nth(2 f)) + if(car(f) == "MS" tv2Pcell("VVDDC") 0.0)
               list(car(f) car(c) cadr(c) tv2Tpcq("rising" nth(1 f) strcat("CLK" if(car(f) == "MS" "M" car(f))))
                    tv2Tpcq("falling" nth(1 f) strcat("CLK" if(car(f) == "MS" "M" car(f)))) pc pk pc + pk)))
             list(list("R" "QR" "VCLKR" "VVDDR" "TV2_TSPC" "TSPC_DFF_R") list("S" "QS" "VCLKS" "VVDDS" "TV2_TSPC" "TSPC_DFF_S")
                  list("MS" "QM" "VCLKM" "VVDDM" "VLSI_TV1" "MS_DFF_SetReset")))
    ms = nth(2 rows)
    pct = lambda((a b) 100.0 * (a - b) / b)
    printf("\n==== %s SO SANH TV1: 1 GHz, D mau 16 chu ky, Q tai FO4, QB de ho; %% = so voi MS ====\n" tbCur)
    printf("%-4s %4s %8s %10s %10s %12s %13s %10s\n" "cell" "MOS" "WxL um2" "tpcq len" "tpcq xuong" "P cell uW" "P clock uW" "tong uW")
    foreach(r rows
      printf("%-4s %4d %8.3f %10.1f %10.1f %12.2f %13.2f %10.2f\n" nth(0 r) nth(1 r) nth(2 r) nth(3 r) nth(4 r) nth(5 r) nth(6 r) nth(7 r))
      unless(car(r) == "MS"
        printf("  %-2s so voi MS: MOS %.0f%%, WxL %.0f%%, tpcq %.0f%% / %.0f%%, P cell %.0f%%, P clock %.0f%%, tong %.0f%%\n" car(r)
          funcall(pct float(nth(1 r)) float(nth(1 ms))) funcall(pct nth(2 r) nth(2 ms)) funcall(pct nth(3 r) nth(3 ms))
          funcall(pct nth(4 r) nth(4 ms)) funcall(pct nth(5 r) nth(5 ms)) funcall(pct nth(6 r) nth(6 ms)) funcall(pct nth(7 r) nth(7 ms)))))
    funcall(pct nth(6 car(rows)) nth(6 ms))))
; phien ADE L cho tb SO_SANH_TV1: moi flip-flop t_pcq, cong suat cell, cong suat clock, so transistor
procedure(tv2CmpAde(corner)
  let((ex)
    foreach(f list(list("R" "QR" "CLKR" "VVDDR" "TV2_TSPC" "TSPC_DFF_R" "tv2PclkOf(\"VCLKR\")")
                   list("S" "QS" "CLKS" "VVDDS" "TV2_TSPC" "TSPC_DFF_S" "tv2PclkOf(\"VCLKS\")")
                   list("MS" "QM" "CLKM" "VVDDM" "VLSI_TV1" "MS_DFF_SetReset" "tv2PclkOf(\"VCLKM\") + tv2Pcell(\"VVDDC\")"))
      ex = append(ex list(
        list(sprintf(nil "%s: so transistor" car(f)) sprintf(nil "car(tv2Count(\"%s\" \"%s\"))" nth(4 f) nth(5 f)))
        list(sprintf(nil "%s: W x L cong (um2)" car(f)) sprintf(nil "cadr(tv2Count(\"%s\" \"%s\"))" nth(4 f) nth(5 f)))
        list(sprintf(nil "%s: t_pcq Q len (ps)" car(f)) sprintf(nil "tv2Tpcq(\"rising\" \"%s\" \"%s\")" nth(1 f) nth(2 f)))
        list(sprintf(nil "%s: t_pcq Q xuong (ps)" car(f)) sprintf(nil "tv2Tpcq(\"falling\" \"%s\" \"%s\")" nth(1 f) nth(2 f)))
        list(sprintf(nil "%s: cong suat cell (uW)" car(f)) sprintf(nil "tv2Pcell(\"%s\")" nth(3 f)))
        list(sprintf(nil "%s: cong suat clock (uW)" car(f)) nth(6 f)))))
    tbAde("SO_SANH_TV1" corner ?extra cons(list("P clock R so voi MS (%)" "tv2CmpTable()") ex))))

; ---------------- TV2: toi uu tpd (t_CQ do tai 50 % VDD = 0,6 V) ----------------
; testbench tb_<CELL>_TPD.scs: CLKin, Din -> 2 INV_X1 -> XDUT (<CELL>_W) -> Q tai 4 INV_X1. Cell <CELL>_W: W moi MOS = bieu thuc
; theo bien thiet ke (k, s1, sPre, sA, sB, sC, sP, sN); bang 1 = kich thuoc goc.
;   tbWVar("TSPC_DFF_R" "TSPC_DFF_R_W" list(list("M4" "0.48u*sA*k") ...))
procedure(tbWVar(src dst sets)
  let((cv inst w a p)
    foreach(c dbGetOpenCellViews() when(c~>cellName == dst && c~>libName == tbLib dbPurge(c)))
    foreach(v list("symbol" "schematic")
      dbCopyCellView(dbOpenCellViewByType(tbLib src v) tbLib dst v nil nil t))
    cv = dbOpenCellViewByType(tbLib dst "schematic" "schematic" "a")
    foreach(st sets
      inst = car(setof(i cv~>instances i~>name == car(st)))
      w = sprintf(nil "max(%s,0.12u)" cadr(st))
      ; as/ad/ps/pd nhu callback CDF gpdk090: w < 0,2u -> khuech tan toi thieu 0,58u
      a = sprintf(nil "((%s)<0.2u ? (%s)*0.58u : (%s)*0.28u)" w w w)
      p = sprintf(nil "((%s)<0.2u ? 1.16u : 2*((%s)+0.28u))" w w)
      foreach(kv list(list("w" w) list("fw" w) list("as" a) list("ad" a) list("ps" p) list("pd" p))
        dbReplaceProp(inst car(kv) "string" cadr(kv))))
    schCheck(cv)  dbSave(cv)
    printf("TB_WVAR %s: %L\n" dst sets)
    cv))

; cac lan song cat 0,6 V theo huong dir, tang dan
procedure(tbX(w dir)
  let((c xv l)
    c = cross(w 0.6 1 dir t "time")
    cond((numberp(c) l = list(c))
         (c xv = drGetWaveformXVec(c) for(i 0 drVectorLength(xv) - 1 l = cons(drGetElem(xv i) l))))
    sort(l 'lessp)))

; suon Q cham nhat theo huong dir: list(tre_ps t_clk t_q); moc = canh len cua ck gan nhat truoc Q, bo canh dau (truoc 2 ns)
procedure(tv2TcqW(ck q dir)
  let((cs best tc)
    cs = tbX(ck "rising")  best = list(-1.0 0.0 0.0)
    foreach(tq tbX(q dir)
      tc = car(last(setof(c cs c < tq)))
      when(tq > 2e-9 && tc && (tq - tc) * 1e12 > car(best) best = list((tq - tc) * 1e12 tc tq)))
    best))

; t_CQ (ps) theo huong Q dir ("falling" = tpHL, "rising" = tpLH); ck = "CLK" (chan DUT) hoac "CLKin" (tu nguon, ca duong).
; Ket qua Parametric Analysis -> song t_CQ theo bien quet (ADE L ve do thi theo W).
procedure(tv2Tcq(dir @optional (ck "CLK"))
  let((q c nm xs ys)
    q = VT("/Q")  c = VT(strcat("/" ck))
    nm = car(remove("time" sweepNames(q)))
    if(nm then
      xs = drCreateVec('double nil)  ys = drCreateVec('double nil)
      foreach(x sweepValues(q)
        drAddElem(xs x)  drAddElem(ys car(tv2TcqW(value(c nm x) value(q nm x) dir))))
      drCreateWaveform(xs ys)
    else car(tv2TcqW(c q dir)))))

; bien thiet ke cua cell _W (gia tri 1 = kich thuoc goc)
tv2WNames = list("k" "s1" "sPre" "sA" "sB" "sC" "sP" "sN")
procedure(tv2Vars(vals) mapcar(lambda((nm) list(nm or(cadr(assoc(nm vals)) "1"))) tv2WNames))

; phien ADE L do tpd: Outputs = so vector dung, tpHL, tpLH, tpd, lech, tpd ca duong (tu CLKin); ve CLKin, CLK, D, Q.
;   tv2TpAde("TSPC_DFF_R_TPD" "NN" list(list("sC" "2")) "toi_uu")   ; tb ..._TPD_setup: Outputs setup, t_pcq
;   tv2TpAde("TSPC_DFF_R_OPT_PL" "NN" nil "post" t)                 ; sau layout: DUT dung view av_extracted
procedure(tv2TpAde(tb corner vals tag @optional post)
  let((ses)
    ses = tbAde(tb corner ?post post ?vars tv2Vars(vals) ?plotNets list("CLKin" "CLK" "D" "Q") ?tagx tag
      ?extra if(rexMatchp("_setup$" tb)
        list(list("setup (ps)" "tv2Table(\"setup\")") list("t_pcq Q len (ps)" "tv2Tpcq(\"rising\")")
             list("t_pcq Q xuong (ps)" "tv2Tpcq(\"falling\")"))
        list(
        list("tpHL = t_CQ Q xuong (ps)" "tv2Tcq(\"falling\")")
        list("tpLH = t_CQ Q len (ps)" "tv2Tcq(\"rising\")")
        list("tpd = (tpHL+tpLH)/2 (ps)" "(tv2Tcq(\"falling\") + tv2Tcq(\"rising\")) / 2")
        list("lech |tpHL-tpLH| (ps)" "abs(tv2Tcq(\"falling\") - tv2Tcq(\"rising\"))")
        list("tpd ca duong tu CLKin (ps)" "(tv2Tcq(\"falling\" \"CLKin\") + tv2Tcq(\"rising\" \"CLKin\")) / 2"))))
    ; state ten ngan ade_<tag> (ade_goc, ade_toi_uu) thay cho ade_<corner>_<tag>
    system(sprintf(nil "rm -rf %s/TB_%s/ade_%s %s/TB_%s/ade_%s_%s" ddGetObj(tbLib)~>readPath upperCase(tb) tag
                   ddGetObj(tbLib)~>readPath upperCase(tb) corner tag))
    asiSaveState(sevEnvironment(ses) ?name strcat("ade_" tag) ?option 'cellview)
    ses))

; anh ViVA t_CQ: CLK (chan DUT) + Q chong tren mot truc, phong quanh suon cham nhat, vach ngang 0,6 V,
; vach doc tai hai lan cat 0,6 V; tieu de ghi tre. dir "falling" -> tpHL, "rising" -> tpLH. psf = thu muc ket qua.
procedure(tv2TpView(tb dir psf name)
  let((at w lab)
    openResults(psf)  selectResult('tran)
    at = tv2TcqW(VT("/CLK") VT("/Q") dir)
    lab = if(dir == "falling" "tpHL" "tpLH")
    w = awvCreatePlotWindow()
    hiResizeWindow(w list(0:0 1000:640))
    awvPlotWaveform(w list(VT("/CLK") VT("/Q")) ?expr list("CLK (vao DUT)" "Q (ra DUT)")
                    ?color list("red" "blue") ?lineThickness list("thick" "thick"))
    awvZoomGraphX(w list(cadr(at) - 50e-12 caddr(at) + 70e-12))
    awvPlaceYMarker(w 0.6)
    awvPlaceXMarker(w cadr(at))
    awvPlaceXMarker(w caddr(at))
    awvDisplayTitle(w sprintf(nil "%s: %s = V2 - V1 = %.2f ps (50%% CLK -> 50%% Q, H1 = 0,6 V)" tb lab car(at)))
    createDir(strcat(tbDir "/img"))
    awvSaveWindowImage(w strcat(tbDir "/img") name nil ?format "png")
    printf("TB_TPVIEW %s %s = %.2f ps (t_clk %g, t_q %g) anh %s/img/%s.png\n" tb lab car(at) cadr(at) caddr(at) tbDir name)
    w))

; anh ViVA so sanh W sau Parametric Analysis (quet k): tpHL, tpLH, tpd va tpd ca duong theo k.
; V1 = diem tpd ca duong nho nhat trong cac diem |tpHL-tpLH| <= 5 % tpd (diem chon).
procedure(tv2TpSweepView(tb psf name)
  let((hl lh tpd tong xv yv x y l1 l2 b nm w)
    openResults(psf)  selectResult('tran)
    nm = car(remove("time" sweepNames(VT("/Q"))))
    hl = tv2Tcq("falling")  lh = tv2Tcq("rising")
    tpd = (hl + lh) / 2
    tong = (tv2Tcq("falling" "CLKin") + tv2Tcq("rising" "CLKin")) / 2
    xv = drGetWaveformXVec(tong)  yv = drGetWaveformYVec(tong)
    for(i 0 drVectorLength(xv) - 1
      x = drGetElem(xv i)  y = drGetElem(yv i)
      l1 = value(hl x)  l2 = value(lh x)
      printf("TB_TPPT %s %s=%g tpHL %.2f tpLH %.2f lech %.1f %% tpd_ca_duong %.2f\n"
             tb nm x l1 l2 200.0 * abs(l1 - l2) / (l1 + l2) y)
      when(abs(l1 - l2) <= 0.05 * (l1 + l2) / 2 && (!b || y < cadr(b)) b = list(x y)))
    w = awvCreatePlotWindow()
    hiResizeWindow(w list(0:0 1000:640))
    awvPlotWaveform(w list(hl lh tpd tong)
      ?expr list("tpHL (ps)" "tpLH (ps)" "tpd cell = (tpHL+tpLH)/2 (ps)" "tpd ca duong tu CLKin (ps)")
      ?showSymbols 1)
    when(b awvPlaceXMarker(w car(b)))
    printf("TB_TPSWEEP %s bien %s: V1 (lech <= 5%%) %s = %L tpd ca duong %L ps; anh %s/img/%s.png\n"
           tb nm nm car(b) cadr(b) tbDir name)
    createDir(strcat(tbDir "/img"))
    awvSaveWindowImage(w strcat(tbDir "/img") name nil ?format "png")
    w))

; ---------------- TV2: DFF trong thanh ghi 8 bit voi khoi hoi tiep CFSR_FB_OPT16 cua TV3 (tb TSPC_DFF_R_O16) ----------------
; symbol cho khoi chi co netlist (mo hinh tbDir/<cell>.scs dua vao Definition Files): chan trai = vao, phai = ra
;   tv2BlockCell("CFSR_FB_OPT16" list("Q0" ... "Q7n") list("FB") list("VDD" "GND"))
procedure(tv2BlockCell(cell ins outs sup)
  let((cv cdf h y pins)
    pins = append(ins append(outs sup))
    h = 0.25 * (max(length(ins) length(outs) + length(sup)) + 1)
    cv = dbOpenCellViewByType(tbLib cell "symbol" "schematicSymbol" "w")
    dbCreateRect(cv list("device" "drawing") list(0:0 1.5:h))
    foreach(pp append(mapcar(lambda((n) list(n "input" 0.0)) ins)
                      append(mapcar(lambda((n) list(n "output" 1.5)) outs) mapcar(lambda((n) list(n "inputOutput" 1.5)) sup)))
      let((r net x i)
        x = nth(2 pp)
        i = if(x == 0.0 car(setof(j tbIota(length(ins)) nth(j ins) == car(pp)))
               length(ins) + car(setof(j tbIota(length(outs) + length(sup)) nth(j append(outs sup)) == car(pp))))
        y = h - 0.25 * (if(x == 0.0 i i - length(ins)) + 1)
        r = dbCreateRect(cv list("pin" "drawing") list(x - 0.03125:y - 0.03125 x + 0.03125:y + 0.03125))
        net = dbCreateNet(cv car(pp))
        dbCreateTerm(net car(pp) cadr(pp))
        dbCreatePin(net r car(pp))
        dbCreateLabel(cv list("pin" "drawing") if(x == 0.0 x + 0.1:y x - 0.1:y) car(pp)
                      if(x == 0.0 "centerLeft" "centerRight") "R0" "stick" 0.0625)))
    dbCreateLabel(cv list("device" "label") 0.75:h + 0.1 "[@instanceName]" "lowerCenter" "R0" "stick" 0.0625)
    dbCreateLabel(cv list("device" "label") 0.75:h / 2 cell "centerCenter" "R90" "stick" 0.0625)
    dbSave(cv)  dbClose(cv)
    ; view "spectre" (ban sao symbol) = view dung cua netlister, instance ra theo CDF simInfo
    dbCopyCellView(dbOpenCellViewByType(tbLib cell "symbol") tbLib cell "spectre" nil nil t)
    cdf = cdfGetBaseCellCDF(ddGetObj(tbLib cell)) || cdfCreateBaseCellCDF(ddGetObj(tbLib cell))
    cdf->simInfo = list(nil 'spectre list(nil 'termOrder pins 'componentName cell
                                           'instParameters nil 'otherParameters nil 'netlistProcedure nil))
    cdfSaveCDF(cdf)
    printf("TB_BLOCK %s: symbol %d chan, mo hinh %s/%s.scs\n" cell length(pins) tbDir cell)
    t))

; t_CQ lon nhat (ps) cua mot net ra theo huong dir, moc = canh len CLK gan nhat truoc do (trong 0,9 ns), bo canh dau
procedure(tv2TcqMax(net dir)
  let((cs best tc)
    cs = tbX(VT("/CLK") "rising")  best = -1.0
    foreach(tq tbX(VT(strcat("/" net)) dir)
      tc = car(last(setof(c cs c < tq)))
      when(tq > 1.5e-9 && tc && tq - tc < 0.9e-9 best = max(best (tq - tc) * 1e12)))
    best))
; lon nhat tren Q0..Q7 (sfx "") hoac QB = Q0n..Q7n (sfx "n"), ca hai huong; in tung net ra CIW
procedure(tv2O16Tcq(sfx)
  let((w r)
    w = -1.0
    for(i 0 7
      foreach(d list("rising" "falling")
        r = tv2TcqMax(sprintf(nil "Q%d%s" i sfx) d)
        printf("  clk->Q%d%s %s: %.2f ps\n" i sfx if(d == "rising" "len" "xuong") r)
        w = max(w r)))
    w))
; muc QB 0,9 ns sau moi canh: kind "hi" -> muc cao thap nhat, "lo" -> muc thap cao nhat (V)
procedure(tv2O16Lvl(kind)
  let((r v)
    r = if(kind == "hi" 9.0 -9.0)
    foreach(tc cdr(tbX(VT("/CLK") "rising"))
      for(i 0 7
        v = value(VT(sprintf(nil "/Q%dn" i)) tc + 0.9e-9)
        if(kind == "hi" when(v > 0.6 r = min(r v)) when(v < 0.6 r = max(r v)))))
    r))
; so lan sai: Q_i sau canh khac D_i truoc canh, hoac QB_i khong nguoc Q_i
procedure(tv2O16Bad()
  let((n)
    n = 0
    foreach(tc cdr(tbX(VT("/CLK") "rising"))
      for(i 0 7
        let((dv qv qbv)
          dv = value(VT(if(i == 0 "/FB" sprintf(nil "/Q%d" i - 1))) tc - 10e-12)
          qv = value(VT(sprintf(nil "/Q%d" i)) tc + 0.9e-9)  qbv = value(VT(sprintf(nil "/Q%dn" i)) tc + 0.9e-9)
          unless((dv > 0.6) == (qv > 0.6) && (qbv > 0.6) != (qv > 0.6) n++))))
    n))
; phien ADE L cho tb TSPC_DFF_R_O16: so vector dung (day trang thai), clk->Q, clk->QB lon nhat, muc QB, so lan dich sai
procedure(tv2O16Ade(corner vals tag)
  let((ses tb)
    tb = "TSPC_DFF_R_O16"
    ses = tbAde(tb corner ?vars tv2Vars(vals) ?plotNets list("CLK" "FB" "Q0" "Q0n" "Q6" "Q7n") ?tagx tag
      ?extra list(
        list("clk->Q lon nhat, Q0..Q7 (ps)" "tv2O16Tcq(\"\")")
        list("clk->QB lon nhat, Q0n..Q7n (ps)" "tv2O16Tcq(\"n\")")
        list("QB muc cao thap nhat (V)" "tv2O16Lvl(\"hi\")")
        list("QB muc thap cao nhat (V)" "tv2O16Lvl(\"lo\")")
        list("so lan dich sai (Q != D truoc canh, QB != !Q)" "tv2O16Bad()")))
    system(sprintf(nil "rm -rf %s/TB_%s/ade_%s %s/TB_%s/ade_%s_%s" ddGetObj(tbLib)~>readPath upperCase(tb) tag
                   ddGetObj(tbLib)~>readPath upperCase(tb) corner tag))
    asiSaveState(sevEnvironment(ses) ?name strcat("ade_" tag) ?option 'cellview)
    ses))
; anh ViVA suon cham nhat trong thanh ghi: CLK + net ra cham nhat (Q0..Q7 khi sfx "", Q0n..Q7n khi sfx "n"),
; vach ngang 0,6 V, vach doc tai lan cat 0,6 V cua CLK va cua net ra; luu tbDir/img/TSPC_DFF_R_O16_<tag>_clkQ<sfx>.png
procedure(tv2O16View(tag sfx)
  let((psf best nm w)
    psf = sprintf(nil "%s/simulation/NN/TB_TSPC_DFF_R_O16/spectre/schematic/psf" getShellEnvVar("HOME"))
    openResults(psf)  selectResult('tran)
    best = list(-1.0 0 0)
    for(i 0 7
      foreach(d list("rising" "falling")
        let((r n) n = sprintf(nil "Q%d%s" i sfx)  r = tv2TcqW(VT("/CLK") VT(strcat("/" n)) d)
          when(car(r) > car(best) best = r nm = n))))
    w = awvCreatePlotWindow()
    hiResizeWindow(w list(0:0 1000:640))
    awvPlotWaveform(w list(VT("/CLK") VT(strcat("/" nm))) ?expr list("CLK" sprintf(nil "%s (tai CFSR_FB_OPT16)" nm))
                    ?color list("red" "blue") ?lineThickness list("thick" "thick"))
    awvZoomGraphX(w list(cadr(best) - 50e-12 caddr(best) + 70e-12))
    awvPlaceYMarker(w 0.6)
    awvPlaceXMarker(w cadr(best))
    awvPlaceXMarker(w caddr(best))
    awvDisplayTitle(w sprintf(nil "TSPC_DFF_R %s, tai CFSR_FB_OPT16: clk->%s = V2 - V1 = %.2f ps (H1 = 0,6 V)" tag nm car(best)))
    createDir(strcat(tbDir "/img"))
    awvSaveWindowImage(w strcat(tbDir "/img") sprintf(nil "TSPC_DFF_R_O16_%s_clkQ%s" tag sfx) nil ?format "png")
    printf("TB_O16VIEW %s clk->%s = %.2f ps\n" tag nm car(best))
    w))

; in so do cua lan chay vua xong ra CIW (dong KQ / O16KQ trong log), tb TPD con ve anh tpHL, tpLH
procedure(tv2Kq(tb tag @optional (view "schematic"))
  let((psf hl lh hl0 lh0)
    psf = sprintf(nil "%s/simulation/NN/TB_%s/spectre/%s/psf" getShellEnvVar("HOME") upperCase(tb) view)
    openResults(psf) selectResult('tran)
    hl = tv2Tcq("falling") lh = tv2Tcq("rising") hl0 = tv2Tcq("falling" "CLKin") lh0 = tv2Tcq("rising" "CLKin")
    printf("KQ %s %s tpHL %.2f tpLH %.2f tpd %.2f lech %.1f%% tpd_ca_duong %.2f\n" tb tag hl lh (hl + lh) / 2
           200.0 * abs(hl - lh) / (hl + lh) (hl0 + lh0) / 2)
    tv2TpView(tb "falling" psf sprintf(nil "%s_%s_tpHL" tb tag))
    tv2TpView(tb "rising" psf sprintf(nil "%s_%s_tpLH" tb tag))))
procedure(tv2O16Kq(tag)
  let((psf)
    psf = sprintf(nil "%s/simulation/NN/TB_TSPC_DFF_R_O16/spectre/schematic/psf" getShellEnvVar("HOME"))
    openResults(psf) selectResult('tran)
    printf("O16KQ %s clkQ %.2f clkQB %.2f QBhi %.4f QBlo %.4f bad %d\n" tag tv2O16Tcq("") tv2O16Tcq("n")
           tv2O16Lvl("hi") tv2O16Lvl("lo") tv2O16Bad())))

; ban W co dinh: chep schematic + symbol cua cell goc sang cell moi, dat W cac MOS, chay callback CDF gpdk090 (as ad ps pd)
;   tv2Fix("TSPC_DFF_R" "TSPC_DFF_R_OPT" list(list("M9" "800n") ...))
procedure(tv2Fix(src dst ws)
  let((cv)
    foreach(c dbGetOpenCellViews() when(c~>cellName == dst && c~>libName == tbLib dbPurge(c)))
    foreach(v list("symbol" "schematic")
      dbCopyCellView(dbOpenCellViewByType(tbLib src v) tbLib dst v nil nil t))
    cv = dbOpenCellViewByType(tbLib dst "schematic" "schematic" "a")
    foreach(st ws
      let((i) i = car(setof(x cv~>instances x~>name == car(st)))
        cdfgData = cdfGetInstCDF(i)  cdfgForm = nil
        cdfgData~>w~>value = cadr(st)
        PasCdfFormInit(cdfgData)  evalstring(cdfgData~>w~>callback)))
    schCheck(cv)  dbSave(cv)
    foreach(i cv~>instances when(i~>libName == "gpdk090" printf("TB_FIX %s %s w=%s as=%s ps=%s\n" dst i~>name i~>w i~>as i~>ps)))
    cv))
