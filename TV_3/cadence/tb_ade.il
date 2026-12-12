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

; chan cua symbol: list(x y phia) so voi goc symbol; phia l r t b theo canh bBox
procedure(tbPinRel(m term)
  let((bb n px py)
    bb = m~>bBox
    n = car(term~>pins)~>fig~>bBox
    px = (caar(n) + caadr(n)) / 2  py = (cadar(n) + cadadr(n)) / 2
    list(px py cond((px <= caar(bb) + 0.05 'l) (px >= caadr(bb) - 0.05 'r) (py >= cadadr(bb) - 0.05 't) (t 'b)))))

; doan day 0,375 co nhan ten net tu chan p = list(x y phia); tra ve doan (x1 y1 x2 y2)
procedure(tbStub(cv p net)
  let((px py s)
    px = car(p)  py = cadr(p)
    s = case(caddr(p)
          (l list(px - 0.375 py px py)) (r list(px py px + 0.375 py))
          (t list(px py px py + 0.375)) (b list(px py - 0.375 px py)))
    tbWire(cv car(s) cadr(s) caddr(s) cadddr(s) net)
    s))

; noi moi chan instance ra mot doan day 0,375 co nhan ten net
procedure(tbStubs(cv inst nets)
  foreach((term net) inst~>master~>terminals nets
    let((p) p = tbPinRel(inst~>master term)
      tbStub(cv list(car(p) + car(inst~>xy) cadr(p) + cadr(inst~>xy) caddr(p)) net))))

; tang tin hieu: nguon = 0, khoi = 1 + tang lon nhat cua cac khoi lai ngo vao (bo qua vong hoi tiep)
procedure(tbLevel(nm tins drv lev)
  let((v best d)
    v = lev[nm]
    cond((v == 'busy 0)
         (v v)
         (t lev[nm] = 'busy  best = 0
            foreach(n tins[nm]
              d = drv[n]
              when(d && d != nm best = max(best tbLevel(d tins drv lev))))
            lev[nm] = best + 1))))

procedure(tbMean(l) let((s) s = 0.0 foreach(x l s = s + x) s / length(l)))

; diem (px py) nam tren doan o = (x1 y1 x2 y2) (doan ngang hoac doc, ke ca hai dau)
procedure(tbOn(px py o)
  and(px >= min(car(o) caddr(o)) - 1e-4  px <= max(car(o) caddr(o)) + 1e-4
      py >= min(cadr(o) cadddr(o)) - 1e-4  py <= max(cadr(o) cadddr(o)) + 1e-4))
; cac doan cua mot net cham doan cua net khac (dau doan nam tren doan kia) -> chap net
procedure(tbHit(segs obs)
  let((hit)
    foreach(a segs foreach(o obs
      when(or(tbOn(car(a) cadr(a) o) tbOn(caddr(a) cadddr(a) o) tbOn(car(o) cadr(o) a) tbOn(caddr(o) cadddr(o) a))
        hit = t)))
    hit))

tbRoute = t                                     ; nil: chi noi bang nhan net nhu ban dau
; schematic TB_<TEN>: cot 0 la nguon, moi tang tin hieu (dem -> khoi can thu -> tai) la mot cot,
; chuoi nguon -> dem nam tren mot hang, cach deu; nguon VDD/GND mot hang phia tren.
; Net mot nguon lai, moi chan nhan o cot ke tiep: ve day that (doan thang, hoac truc doc giua hai cot);
; con lai (VDD, GND, hoi tiep) noi bang nhan net. Cuoi cung so net tung chan voi netlist.
procedure(tbBuild(tb)
  let((cv items k sx sy m inst w pf v pwl res srcs sups blk drv tins lev cols maxL rowP ry oyT outY
       des anc rel pl prev sh shifted colW colX gap trk need pins sinks obs ox oy tx ys
       up dn bad nm lvl bb top srcNet routed x1)
    cv = dbOpenCellViewByType(tbLib upperCase(strcat("TB_" tb)) "schematic" "schematic" "w")
    items = tbParse(sprintf(nil "%s/tb_%s.scs" tbDir tb))
    createDir(sprintf(nil "%s/pwl" tbDir))  createDir(sprintf(nil "%s/pwl/%s" tbDir tb))
    srcs = setof(it items car(it) == 'V && !rexMatchp("^dc=" car(nth(4 it))))
    sups = setof(it items car(it) == 'V && rexMatchp("^dc=" car(nth(4 it))))
    ; khoi: list(ten master nets item)
    foreach(it items
      when(car(it) == 'X
        when(nth(3 it) == "dff_mau" && !ddGetObj(tbLib "dff_mau" "symbol") tbDffCell())
        m = tbSym(nth(3 it))
        unless(m error("thieu symbol %s/%s" tbLib nth(3 it)))
        blk = cons(list(nth(1 it) m nth(2 it) it) blk)))
    blk = reverse(blk)
    drv = makeTable("drv" nil)  tins = makeTable("tins" nil)  lev = makeTable("lev" nil)
    foreach(b blk
      foreach((term n) cadr(b)~>terminals caddr(b)
        case(term~>direction
          ("output" drv[n] = car(b))
          ("input" tins[car(b)] = append(tins[car(b)] list(n))))))
    foreach(s srcs drv[nth(2 s)] = nth(1 s)  lev[nth(1 s)] = 0)
    cols = makeTable("cols" nil)  maxL = 0
    foreach(b blk
      lvl = tbLevel(car(b) tins drv lev)
      cols[lvl] = append(cols[lvl] list(b))  maxL = max(maxL lvl))
    ; hang cua nguon tin hieu
    rowP = 1.75
    foreach(b blk rowP = max(rowP min(3.0 cadadr(cadr(b)~>bBox) - cadar(cadr(b)~>bBox) + 1.0)))
    ry = makeTable("ry" nil)  outY = makeTable("oy" nil)  oyT = makeTable("oyT" nil)
    k = 0
    foreach(s srcs ry[nth(1 s)] = -rowP * k  outY[nth(1 s)] = -rowP * k  k++)
    ; dat y tung cot: chan vao dau tien ngang voi trung binh diem ra cua cac khoi lai no
    for(L 1 maxL
      des = nil
      foreach(b cols[L]
        ys = nil
        foreach(n tins[car(b)] when(drv[n] && outY[drv[n]] ys = cons(outY[drv[n]] ys)))
        m = cadr(b)
        anc = setof(term m~>terminals term~>direction == "input")
        anc = if(anc tbMean(mapcar(lambda((x) cadr(tbPinRel(m x))) anc)) (cadar(m~>bBox) + cadadr(m~>bBox)) / 2)
        des = cons(list(b if(ys tbMean(ys) 0.0) anc) des))
      des = sort(des lambda((a c) cadr(a) > cadr(c)))
      prev = nil  shifted = nil  pl = nil
      foreach(d des
        m = cadr(car(d))
        oy = cadr(d) - caddr(d)
        top = oy + cadadr(m~>bBox)
        when(prev && top > prev - 1.0  oy = oy - (top - (prev - 1.0))  shifted = t)
        prev = oy + cadar(m~>bBox)
        pl = cons(list(car(d) oy cadr(d) caddr(d)) pl))
      when(shifted
        sh = tbMean(mapcar(lambda((p) nth(2 p) - (cadr(p) + nth(3 p))) pl))
        pl = mapcar(lambda((p) list(car(p) cadr(p) + sh)) pl))
      foreach(p pl
        nm = car(car(p))  m = cadr(car(p))  oyT[nm] = cadr(p)
        w = car(setof(term m~>terminals term~>direction == "output"))
        when(w outY[nm] = cadr(p) + cadr(tbPinRel(m w)))))
    ; chan cua tung net: list(ten term huong tang master)
    pins = makeTable("pins" nil)
    foreach(b blk
      foreach((term n) cadr(b)~>terminals caddr(b)
        pins[n] = cons(list(car(b) term term~>direction lev[car(b)] cadr(b)) pins[n])))
    srcNet = makeTable("srcNet" nil)
    foreach(s srcs srcNet[nth(2 s)] = s)
    ; net ve day: mot nguon lai (nguon tin hieu, hoac chan ra phia phai), moi chan nhan la chan vao phia trai o tang ke tiep
    routed = makeTable("routed" nil)  trk = makeTable("trk" nil)
    foreach(n pins
      let((outs ins oth L sy2 oy2)
        foreach(p pins[n]
          cond((nth(2 p) == "output" outs = cons(p outs)) (nth(2 p) == "input" ins = cons(p ins)) (t oth = cons(p oth))))
        L = cond((srcNet[n] && !outs 0)
                 (length(outs) == 1 && caddr(tbPinRel(nth(4 car(outs)) cadr(car(outs)))) == 'r nth(3 car(outs))))
        when(tbRoute && L && ins && !oth && !member(n list("VDD" "GND" "VSS" "0" "gnd!"))
             && forall(p ins nth(3 p) == L + 1 && caddr(tbPinRel(nth(4 p) cadr(p))) == 'l)
          oy2 = if(outs outY[car(car(outs))] ry[nth(1 srcNet[n])])
          sy2 = mapcar(lambda((p) oyT[car(p)] + cadr(tbPinRel(nth(4 p) cadr(p)))) ins)
          need = cond((length(ins) == 1 && abs(car(sy2) - oy2) < 1e-6 0)
                      (oy2 > apply('min sy2) + 1e-6 && oy2 < apply('max sy2) - 1e-6 2) (t 1))
          routed[n] = list(L outs ins need)
          trk[L] = (trk[L] || 0) + need)))
    ; x cac cot
    colW = makeTable("colW" 0.0)  colX = makeTable("colX" 0.0)
    for(L 1 maxL foreach(b cols[L] bb = cadr(b)~>bBox colW[L] = max(colW[L] caadr(bb) - caar(bb))))
    colX[0] = 0.0
    for(L 0 maxL - 1
      gap = max(2.0 1.25 + 0.25 * (trk[L] || 0))
      colX[L + 1] = colX[L] + colW[L] + gap)
    ; tao khoi
    foreach(b blk
      m = cadr(b)
      inst = dbCreateInst(cv m car(b) colX[lev[car(b)]] - caar(m~>bBox):oyT[car(b)] "R0")
      foreach(w nth(4 nth(3 b))                   ; tham so instance (dff_mau q0=0)
        when(index(w "=") dbCreateProp(inst car(parseString(w "=")) "string" cadr(parseString(w "="))))))
    ; tao nguon: tin hieu o cot 0, VDD/GND mot hang phia tren
    top = 0.0
    foreach(b blk top = max(top oyT[car(b)] + cadadr(cadr(b)~>bBox) + 0.375))
    k = 0
    foreach(it append(srcs sups)
      if(member(it srcs)
        then sx = 0.0  sy = ry[nth(1 it)] - 0.5
        else sx = 1.5 * k  sy = top + 1.5  k++)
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
      tbWire(cv sx sy - 0.375 sx sy - 0.625 nil)
      dbCreateInstByMasterName(cv "analogLib" "gnd" "symbol" nil sx:sy - 0.625 "R0")
      if(member(it srcs)
        then unless(routed[nth(2 it)] obs = cons(tbStub(cv list(sx sy 't) nth(2 it)) obs))
        else obs = cons(tbStub(cv list(sx sy 't) nth(2 it)) obs)))
    ; chan khong ve day: doan 0,375 co nhan
    foreach(b blk
      inst = dbFindAnyInstByName(cv car(b))
      foreach((term n) cadr(b)~>terminals caddr(b)
        unless(routed[n]
          rel = tbPinRel(cadr(b) term)
          obs = cons(tbStub(cv list(car(rel) + car(inst~>xy) cadr(rel) + cadr(inst~>xy) caddr(rel)) n) obs))))
    ; ve day cac net con lai theo tung khe giua hai cot; cham net khac thi quay ve nhan
    for(L 0 maxL
      x1 = colX[L] + colW[L] + 0.625
      foreach(n sort(setof(n routed->? car(routed[n]) == L) 'alphalessp)
        let((r outs ins segs2 sp lab txd)
          r = routed[n]  outs = cadr(r)  ins = caddr(r)
          if(outs
            then inst = dbFindAnyInstByName(cv car(car(outs)))
                 rel = tbPinRel(nth(4 car(outs)) cadr(car(outs)))
                 ox = car(rel) + car(inst~>xy)  oy = cadr(rel) + cadr(inst~>xy)  segs2 = nil
            else ox = 0.0  oy = ry[nth(1 srcNet[n])]  segs2 = list(list(0.0 oy - 0.5 0.0 oy)))
          sp = mapcar(lambda((p) let((i2 r2) i2 = dbFindAnyInstByName(cv car(p))  r2 = tbPinRel(nth(4 p) cadr(p))
                                   list(car(r2) + car(i2~>xy) cadr(r2) + cadr(i2~>xy)))) ins)
          up = setof(p sp cadr(p) > oy + 1e-6)  dn = setof(p sp cadr(p) < oy - 1e-6)
          if(nth(3 r) == 0
            then segs2 = cons(list(ox oy car(car(sp)) oy) segs2)
            else tx = x1  x1 = x1 + 0.25 * nth(3 r)
                 ; truc len o tx, truc xuong o tx + 0.25 (khi co ca hai) de khong co diem 4 dau day
                 txd = if(up && dn tx + 0.25 tx)
                 segs2 = cons(list(ox oy txd oy) segs2)
                 when(up segs2 = cons(list(tx oy tx apply('max mapcar('cadr up))) segs2)
                         foreach(p up segs2 = cons(list(tx cadr(p) car(p) cadr(p)) segs2)))
                 when(dn segs2 = cons(list(txd oy txd apply('min mapcar('cadr dn))) segs2)
                         foreach(p dn segs2 = cons(list(txd cadr(p) car(p) cadr(p)) segs2)))
                 foreach(p setof(p sp abs(cadr(p) - oy) < 1e-6) segs2 = cons(list(txd oy car(p) oy) segs2)))
          segs2 = setof(s segs2 abs(car(s) - caddr(s)) + abs(cadr(s) - cadddr(s)) > 1e-6)
          if(tbHit(segs2 obs)
            then printf("TB_BUILD %s: net %s cham net khac, dung nhan\n" tb n)
                 unless(outs obs = cons(tbStub(cv list(ox oy - 0.5 't) n) obs))
                 foreach(p append(outs ins)
                   inst = dbFindAnyInstByName(cv car(p))  rel = tbPinRel(nth(4 p) cadr(p))
                   obs = cons(tbStub(cv list(car(rel) + car(inst~>xy) cadr(rel) + cadr(inst~>xy) caddr(rel)) n) obs))
            else lab = t
                 foreach(s reverse(segs2)
                   ; nhan net dat tren doan ngang dau tien
                   tbWire(cv car(s) cadr(s) caddr(s) cadddr(s)
                          if(lab && cadr(s) == cadddr(s) n nil))
                   when(cadr(s) == cadddr(s) lab = nil))
                 obs = append(segs2 obs)))))
    res = schCheck(cv)
    dbSave(cv)
    ; kiem: net cua tung chan khop netlist
    bad = 0
    foreach(b blk
      inst = dbFindAnyInstByName(cv car(b))
      foreach((term n) cadr(b)~>terminals caddr(b)
        w = car(setof(x inst~>instTerms x~>name == term~>name))
        unless(w && w~>net && w~>net~>name == n
          bad++  printf("TB_BUILD %s: %s.%s = %L, can %s\n" tb car(b) term~>name w && w~>net && w~>net~>name n))))
    foreach(s append(srcs sups)
      inst = dbFindAnyInstByName(cv nth(1 s))
      w = car(setof(x inst~>instTerms x~>name == "PLUS"))
      unless(w && w~>net && w~>net~>name == nth(2 s)
        bad++  printf("TB_BUILD %s: %s.PLUS = %L, can %s\n" tb nth(1 s) w && w~>net && w~>net~>name nth(2 s))))
    printf("TB_BUILD %s: %d nguon, %d khoi, %d cot, schCheck loi=%L canh bao=%L, chan sai=%d\n" cv~>cellName
           length(srcs) + length(sups) length(blk) maxL + 1 car(res) cadr(res) bad)
    ; canh bao con lai la ngo ra tai de ho (ld0...), co san trong netlist
    if(tbRoute && (bad > 0 || car(res) > 0)
      then printf("TB_BUILD %s: ve lai chi dung nhan net\n" tb)
           tbRoute = nil  cv = tbBuild(tb)  tbRoute = t
           cv
      else cv)))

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
          ("IN" e['in] = cdr(tok))
          ("V" vs = cons(list(atoi(nth(1 tok)) atoi(nth(2 tok)) nth(3 tok)
                              if(index(line ";") substring(index(line ";") 3) "")) vs)))))
    close(p)
    e['vec] = reverse(vs)
    ; nguon cap VDD (Vvdd hoac VVDD) de do cong suat
    vs = car(setof(it tbParse(sprintf(nil "%s/tb_%s.scs" tbDir tb)) car(it) == 'V && nth(2 it) == "VDD"))
    e['vsrc] = if(vs nth(1 vs) "VVDD")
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
    e = tbE[tb] || tbReadExp(tb)  v = nth(k e['vec])  ok = 1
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
    e = tbE[tb] || tbReadExp(tb)  B = tbBuses(e['out])  ok = 0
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
    e = tbE[tb] || tbReadExp(tb)  worst = 0.0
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

;; symbol DUT: tim trong tbLib roi cac lib trong tbSymLibs (vd TB o TV3_TB4, khoi o TV3_CFSR4, dem INV_X1 o TV3_CELLS)
tbSymLibs = nil
procedure(tbSym(cell)
  let((m) foreach(l cons(tbLib tbSymLibs) unless(m m = ddGetObj(l cell "symbol") && dbOpenCellViewByType(l cell "symbol"))) m))

; thoi diem cat 0,6 V cua mot net (danh sach so)
procedure(tbXs(net)
  let((c xv r)
    c = cross(VT(strcat("/" net)) 0.6 1 "either" t "time")
    when(c && !numberp(c)
      xv = drGetWaveformXVec(c)
      for(i 0 drVectorLength(xv) - 1 r = cons(drGetElem(xv i) r)))
    when(numberp(c) r = list(c))
    r))

; tre mach thu B (ps), do tai 0,6 V, lay suon cham nhat:
;   "rise" tpLH, "fall" tpHL: tu lan cat cuoi cung cua ngo vao khoi (dong IN trong .exp) toi ngo ra
;   "full" ca duong: tu giua suon nguon (kT + 5 ps, suon 10 ps) qua 2 INV dem toi ngo ra
procedure(tbTpB(tb out dir)
  let((e T ins worst k ref up d)
    e = tbE[tb] || tbReadExp(tb)  T = e['T]  worst = 0.0
    foreach(n e['in] ins = append(tbXs(n) ins))
    foreach(tc tbXs(out)
      k = floor(tc / T)
      up = value(VT(strcat("/" out)) tc + 1e-12) > 0.6
      if(dir == "full" then d = tc - k * T - 5e-12
        else
          ref = nil
          foreach(x ins when(x >= k * T && x <= tc && (!ref || x > ref) ref = x))
          d = if(ref && (up == (dir == "rise")) tc - ref 0.0))
      when(d > worst worst = d))
    worst * 1e12))

; thoi gian chay Spectre (s) cua lan mo phong ADE L: doc dong "Total time required for tran analysis" trong spectre.out
;   kind "cpu" hoac "elapsed"
procedure(tbSimTime(cell corner kind)
  let((f p line r)
    f = sprintf(nil "%s/simulation/%s/%s/spectre/schematic/psf/spectre.out" getShellEnvVar("HOME") corner cell)
    when(isFile(f)
      p = infile(f)
      while(gets(line p)
        when(rexMatchp("Total time required for tran analysis" line)
          rexCompile(if(kind == "cpu" "CPU = \\([0-9.e+-]+\\) \\([mu]*\\)s" "elapsed = \\([0-9.e+-]+\\) \\([mu]*\\)s"))
          when(rexExecute(line)
            r = evalstring(rexSubstitute("\\1")) * case(rexSubstitute("\\2") ("m" 1e-3) ("u" 1e-6) (t 1.0)))))
      close(p))
    r))

; ---------------- phien ADE L ----------------
procedure(tbAde(tb corner @key (post nil) (plotNets nil) (vars nil) (tagx nil) (extra nil))
  let((ses asi an e cell vsrc tag view)
    cell = upperCase(strcat("TB_" tb))
    e = tbReadExp(tb)
    tag = cond((listp(post) && post strcat(corner "_post_" lowerCase(cadar(post)))) (post strcat(corner "_post")) (t corner))
    when(tagx tag = strcat(tag "_" tagx))
    tbCur = tag
    vsrc = e['vsrc]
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
    ; dong do them: list(list(ten bieu_thuc) ...)
    foreach(x extra sevAddExpression(ses car(x) cadr(x) ?plottingEnabled t))
    foreach(v e['vec]
      sevAddExpression(ses sprintf(nil "v%02d %s  (mong %s)" car(v) nth(3 v) nth(2 v))
                       sprintf(nil "tbVec(\"%s\" %d)" tb car(v)) ?plottingEnabled t))
    ; mac dinh ve song: net do nguon vao lai (tru VDD/GND) + ngo ra trong .exp
    unless(plotNets
      plotNets = append(mapcar('caddr setof(it tbParse(sprintf(nil "%s/tb_%s.scs" tbDir tb))
                                            car(it) == 'V && !member(caddr(it) list("VDD" "GND" "0"))))
                        e['out]))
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
                !member(n list("VDD" "GND" "VSS")) && !rexMatchp("VDDD$" n))   ; bo nguon VDD rieng cua khoi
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

; ---------------- toi uu tpd: tpHL / tpLH do tai 50 % VDD (0,6 V) ----------------
; testbench tb_<CELL>_TPD.scs: nguon <chan>in -> 2 INV_X1 -> XDUT (<CELL>_W) -> 4 INV_X1; chuoi vector di qua moi
; canh doi 1 ngo vao (bat duoc suon cham nhat). Cell <CELL>_W: W moi MOS = bieu thuc theo bien thiet ke (s_<nhom>, k).
;   tbWVar("INV_X1" "INV_X1_W" list(list("MN0" "0.12u*s_N*k") list("MP0" "0.24u*s_P*k")))
procedure(tbWVar(src dst sets)
  let((cv inst w a p)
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

; cac lan song cat 0,6 V theo huong dir ("rising" "falling" "either"), tang dan
procedure(tbX(w dir)
  let((c xv l)
    c = cross(w 0.6 1 dir t "time")
    cond((numberp(c) l = list(c))
         (c xv = drGetWaveformXVec(c)
            for(i 0 drVectorLength(xv) - 1 l = cons(drGetElem(xv i) l))))
    sort(l 'lessp)))

; chan vao DUT va nguon tuong ung (doc tu XDUT trong tb_<tb>.scs)
procedure(tbDutIns(tb)
  let((x)
    x = car(setof(it tbParse(sprintf(nil "%s/tb_%s.scs" tbDir tb)) car(it) == 'X && cadr(it) == "XDUT"))
    setof(n caddr(x) !member(n list("Y" "VDD" "GND")))))

; suon Y cham nhat theo huong dir: list(tre_ps t_vao t_ra). Moc = lan cat 0,6 V GAN NHAT cua mot chan vao
; (moi vector chi doi 1 chan). ws = song cac chan vao (hoac nguon), y = song Y (mot diem quet).
procedure(tbTpW(ws y dir)
  let((tin best t0)
    tin = nil  best = list(-1.0 0.0 0.0)
    foreach(w ws tin = append(tin tbX(w "either")))
    foreach(ty tbX(y dir)
      t0 = nil
      foreach(ti tin when(!t0 || abs(ty - ti) < abs(ty - t0) t0 = ti))
      when(t0 && (ty - t0) * 1e12 > car(best) best = list((ty - t0) * 1e12 t0 ty)))
    best))
procedure(tbTpAt(tb dir @optional src)
  tbTpW(mapcar(lambda((n) VT(strcat("/" n if(src "in" "")))) tbDutIns(tb)) VT("/Y") dir))

; tre (ps). Chay Parametric Analysis (ket qua la ho song theo bien quet): tra ve song tre theo bien quet,
; ADE L ve thanh do thi tpHL / tpLH / tpd theo W.
procedure(tbTp(tb dir @optional src)
  let((y ws nm xs ys)
    y = VT("/Y")
    ws = mapcar(lambda((n) VT(strcat("/" n if(src "in" "")))) tbDutIns(tb))
    nm = car(remove("time" sweepNames(y)))
    if(nm then
      xs = drCreateVec('double nil)  ys = drCreateVec('double nil)
      foreach(x sweepValues(y)
        drAddElem(xs x)
        drAddElem(ys car(tbTpW(mapcar(lambda((w) value(w nm x)) ws) value(y nm x) dir))))
      drCreateWaveform(xs ys)
    else car(tbTpW(ws y dir)))))

; phien ADE L do tpd: Outputs = so vector dung, tpHL, tpLH, tpd, lech, tre ca duong; ve nguon, chan vao DUT, Y.
;   tbTpAde("INV_X1_TPD" "NN" list(list("k" "1") list("s_N" "1.75") list("s_P" "2")) "toi_uu")
procedure(tbTpAde(tb corner vars tag)
  let((ses asi an ins)
    tbReadExp(tb)  tbCur = tag
    envSetVal("asimenv.startup" "projectDir" 'string sprintf(nil "%s/simulation/%s" getShellEnvVar("HOME") corner))
    ses = sevStartSession(?lib tbLib ?cell upperCase(strcat("TB_" tb)) ?view "schematic")
    asi = sevEnvironment(ses)
    asiRemoveAllModelLibSelection(asi)
    asiAddModelLibSelection(asi tbModel corner)
    an = asiGetAnalysis(asi 'tran)
    foreach(kv tbTran(tb)
      if(car(kv) == "maxstep" then asiSetAnalysisOptionVal(an 'maxstep cadr(kv))
        else asiSetAnalysisFieldVal(an car(kv) cadr(kv))))
    asiEnableAnalysis(an)
    asiSetDesignVarList(asi vars)
    asiSetKeepOptionVal(asi 'save "allpub")
    asiSetKeepOptionVal(asi 'nestlvl "1")
    foreach(ex list(
        list("SO VECTOR DUNG" sprintf(nil "tbSummary(\"%s\" \"%s\")" tb tag))
        list("tpHL (ps)" sprintf(nil "tbTp(\"%s\" \"falling\")" tb))
        list("tpLH (ps)" sprintf(nil "tbTp(\"%s\" \"rising\")" tb))
        list("tpd = (tpHL+tpLH)/2 (ps)" sprintf(nil "(tbTp(\"%s\" \"falling\") + tbTp(\"%s\" \"rising\")) / 2" tb tb))
        list("lech |tpHL-tpLH| (ps)" sprintf(nil "abs(tbTp(\"%s\" \"falling\") - tbTp(\"%s\" \"rising\"))" tb tb))
        list("tpd ca duong, tu nguon (ps)" sprintf(nil "(tbTp(\"%s\" \"falling\" t) + tbTp(\"%s\" \"rising\" t)) / 2" tb tb)))
      sevAddExpression(ses car(ex) cadr(ex) ?plottingEnabled t))
    ins = tbDutIns(tb)
    foreach(n append(mapcar(lambda((p) strcat(p "in")) ins) append(ins list("Y")))
      sevAddExpression(ses n sprintf(nil "VT(\"/%s\")" n) ?plottingEnabled t))
    system(sprintf(nil "rm -rf %s/%s/ade_%s" ddGetObj(tbLib)~>readPath upperCase(strcat("TB_" tb)) tag))
    asiSaveState(asi ?name sprintf(nil "ade_%s" tag) ?option 'cellview)
    ses))

; anh ViVA do tre: chan vao + Y chong tren mot truc, phong quanh suon cham nhat, vach ngang 0,6 V,
; vach doc tai hai lan cat 0,6 V; tieu de ghi tre. dir "falling" -> tpHL, "rising" -> tpLH. psf = thu muc ket qua.
procedure(tbTpView(tb dir psf name)
  let((at w n lab)
    openResults(psf)  selectResult('tran)
    at = tbTpAt(tb dir)
    ; chan vao gay ra suon: chan co lan cat gan t_vao nhat
    n = car(setof(p tbDutIns(tb) exists(x tbX(VT(strcat("/" p)) "either") abs(x - cadr(at)) < 1e-15)))
    lab = if(dir == "falling" "tpHL" "tpLH")
    w = awvCreatePlotWindow()
    hiResizeWindow(w list(0:0 1000:640))
    awvPlotWaveform(w list(VT(strcat("/" n)) VT("/Y")) ?expr list(sprintf(nil "%s (vao DUT)" n) "Y (ra DUT)")
                    ?color list("red" "blue") ?lineThickness list("thick" "thick"))
    awvZoomGraphX(w list(cadr(at) - 50e-12 caddr(at) + 70e-12))
    ; H1 = 0,6 V (50 % VDD); V1 = lan cat 0,6 V cua ngo vao, V2 = cua ngo ra
    awvPlaceYMarker(w 0.6)
    awvPlaceXMarker(w cadr(at))
    awvPlaceXMarker(w caddr(at))
    awvDisplayTitle(w sprintf(nil "%s: %s = V2 - V1 = %.2f ps (50%% %s -> 50%% Y, H1 = 0,6 V)" tb lab car(at) n))
    createDir(strcat(tbDir "/img"))
    awvSaveWindowImage(w strcat(tbDir "/img") name nil ?format "png")
    printf("TB_TPVIEW %s %s = %.2f ps (t_vao %g, t_ra %g) anh %s/img/%s.png\n" tb lab car(at) cadr(at) caddr(at) tbDir name)
    w))

; anh ViVA so sanh W: sau khi chay Parametric Analysis (quet k hoac s_*), ve tpHL, tpLH, tpd cua cell
; va tpd ca duong tu nguon theo bien quet. V1 = diem tpd ca duong nho nhat trong cac diem |tpHL-tpLH| <= 5 % tpd
; (diem chon); V2 = diem tpd ca duong nho nhat khi bo dieu kien can bang (neu khac V1).
procedure(tbTpSweepView(tb psf name)
  let((hl lh tpd tong xv yv x y l1 l2 b a nm w)
    openResults(psf)  selectResult('tran)
    nm = car(remove("time" sweepNames(VT("/Y"))))
    hl = tbTp(tb "falling")  lh = tbTp(tb "rising")
    tpd = (hl + lh) / 2
    tong = (tbTp(tb "falling" t) + tbTp(tb "rising" t)) / 2
    xv = drGetWaveformXVec(tong)  yv = drGetWaveformYVec(tong)
    for(i 0 drVectorLength(xv) - 1
      x = drGetElem(xv i)  y = drGetElem(yv i)
      l1 = value(hl x)  l2 = value(lh x)
      printf("TB_TPPT %s %s=%g tpHL %.2f tpLH %.2f lech %.1f %% tpd_ca_duong %.2f\n"
             tb nm x l1 l2 200.0 * abs(l1 - l2) / (l1 + l2) y)
      when(!a || y < cadr(a) a = list(x y))
      when(abs(l1 - l2) <= 0.05 * (l1 + l2) / 2 && (!b || y < cadr(b)) b = list(x y)))
    w = awvCreatePlotWindow()
    hiResizeWindow(w list(0:0 1000:640))
    awvPlotWaveform(w list(hl lh tpd tong)
      ?expr list("tpHL (ps)" "tpLH (ps)" "tpd cell = (tpHL+tpLH)/2 (ps)" "tpd ca duong tu nguon (ps)")
      ?showSymbols 1)
    when(b awvPlaceXMarker(w car(b)))
    when(a && (!b || car(a) != car(b)) awvPlaceXMarker(w car(a)))
    printf("TB_TPSWEEP %s bien %s: V1 (lech <= 5%%) %s = %L tpd ca duong %L ps; V2 (khong rang buoc) %s = %g tpd ca duong %.2f ps; anh %s/img/%s.png\n"
           tb nm nm car(b) cadr(b) nm car(a) cadr(a) tbDir name)
    createDir(strcat(tbDir "/img"))
    awvSaveWindowImage(w strcat(tbDir "/img") name nil ?format "png")
    w))
