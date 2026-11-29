;; tb_ade.il -- testbench TV3 trong Virtuoso: schematic TB_<TEN> (lib TV3_CELLS) dung tu tb_<ten>.scs,
;; nguon vpwlf / vpulse / vdc (analogLib); phien ADE L chay va do; ViVA ve dang song.
;; Nap trong CIW: load("<thu muc tb_ade>/tb_ade.il")  (huong dan: Vo_Minh_Tam/docs/HUONG_DAN_TEST.md)
;;   tbBuild("CFSR_FB")                  -> schematic TV3_CELLS/TB_CFSR_FB
;;   tbAde("CFSR_FB" "NN")               -> phien ADE L truoc layout, state ade_NN
;;   tbAde("CFSR_FB" "NN" ?post t)       -> sau layout: config view "post", khoi can thu dung view av_extracted
tbLib = "TV3_CELLS"
tbDir = or(getShellEnvVar("TB_DIR") strcat(getShellEnvVar("HOME") "/TSPC_TV3/tb_ade"))          ; ban sao tb/*.scs, tb/*.exp + thu muc pwl/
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
        m = dbOpenCellViewByType(tbLib nth(3 it) "symbol")
        unless(m error("thieu symbol %s/%s" tbLib nth(3 it)))
        inst = dbCreateInst(cv m nth(1 it) x - caar(m~>bBox):-cadar(m~>bBox) "R0")
        foreach(w nth(4 it)                       ; tham so instance (dff_mau q0=0)
          when(index(w "=") dbCreateProp(inst car(parseString(w "=")) "string" cadr(parseString(w "=")))))
        tbStubs(cv inst nth(2 it))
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
procedure(tbAde(tb corner @key (post nil) (plotNets nil) (vars nil) (tagx nil))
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
    when(tbUses(tb "dff_mau")
      asiSetEnvOptionVal(asi 'definitionFiles list(strcat(tbDir "/dff_mau.scs"))))
    asiSetKeepOptionVal(asi 'save "allpub")
    asiSetKeepOptionVal(asi 'nestlvl "1")             ; chi luu net cap testbench
    asiSetKeepOptionVal(asi 'currents "all")
    ; Outputs: so do truoc, roi tung vector (1 = dung), cuoi cung song can ve (ADE L chi tinh dong co bat Plot)
    sevAddExpression(ses "SO VECTOR DUNG" sprintf(nil "tbSummary(\"%s\" \"%s\")" tb tag) ?plottingEnabled t)
    sevAddExpression(ses "tre lon nhat (ps)" sprintf(nil "tbDelay(\"%s\")" tb) ?plottingEnabled t)
    sevAddExpression(ses "cong suat TB (uW)" sprintf(nil "-1.2e6 * average(IT(\"/%s/PLUS\"))" vsrc) ?plottingEnabled t)
    sevAddExpression(ses "nang luong / phep (pJ)"
                     sprintf(nil "-1.2e12 * %g * average(IT(\"/%s/PLUS\"))" e['T] vsrc) ?plottingEnabled t)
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
; post = list(list(cell lib) ...): chi dinh lib (vd XOR2_X1 cua TV3_OPT), view "post_<lib>".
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
;   tbReport("CFSR_FB" "NN")            -> doc ~/simulation/NN/TB_CFSR_FB/spectre/schematic/psf
;   tbReport("CFSR_FB" "NN" "post")     -> ban sau layout (view config "post")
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
;   tbVariant("XORTAP8" "XORTAP8_6T" list(list("I2" "XOR2_TG6")))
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
;   tbSizeVar("XOR2_TG6" "XOR2_TG6_SW" list(list("MN1" "wn") list("MP1" "wp")))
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
