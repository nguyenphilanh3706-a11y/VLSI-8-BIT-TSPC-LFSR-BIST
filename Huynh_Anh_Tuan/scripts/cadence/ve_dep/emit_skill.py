"""emit_skill.py - sinh SKILL ve symbol + schematic trong thu vien tv4 (Virtuoso IC6.1.5)"""
import os as _os, sys as _sys
if _os.environ.get("PYTHONHASHSEED") != "0":   # thu tu set/dict on dinh -> ket qua giong nhau moi lan chay
    _os.environ["PYTHONHASHSEED"] = "0"
    _os.execv(_sys.executable, [_sys.executable] + _sys.argv)

import os, sys, os
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import symdef, cells

TV3 = ["INV_X1", "NAND2_X1", "NOR2_X1", "NOR3_X1", "XOR2_X1", "XOR2_TG6", "AOI21_X1", "XNOR2_X1", "NOR3_LP30", "AOI21_LP",
       "XNOR2_TG6", "XOR2_TG6B", "XORTAP8", "XORTAP8_CMOS", "ZERO7", "CFSR_FB", "CFSR_FB_OPT", "CFSR_FB_OPT3"]
TV2 = ["TSPC_DFF_R", "TSPC_DFF_S"]

HEAD = r''';; ve_dep.il - SINH TU DONG boi scripts/cadence/ve_dep/emit_skill.py (khong sua tay).
;; Ve lai symbol + schematic thu vien tv4: cong logic dung ky hieu chuan, khoi hinh chu nhat, day noi day du.
;; Cell cua TV2, TV3 chep nguyen tu thu vien goc cua ban (TV2_NEW = TV2_TSPC, TV3_NEW = TV3_CELLS) roi doi tham chieu sang tv4.
vdLib = "tv4"
vdLog = outfile("/home/buet/pjck_tv4/ve_dep_log.txt" "w")
procedure(vdOut(fmt @rest a) apply('printf cons(fmt a)) apply('fprintf cons(vdLog cons(fmt a))))

procedure(vdCopy(srcLib cell)
  let((src dst n)
    n = 0
    foreach(v '("symbol" "schematic")
      src = car(errset(dbOpenCellViewByType(srcLib cell v nil "r") t))
      foreach(o dbGetOpenCellViews() when(o~>libName == vdLib && o~>cellName == cell && o~>viewName == v dbPurge(o)))
      when(ddGetObj(vdLib cell v) ddDeleteObj(ddGetObj(vdLib cell v)))
      if(src then
        dst = car(errset(dbCopyCellView(src vdLib cell v nil t) t))
        dbClose(src)
        when(dst dbClose(dst))
        dst = dbOpenCellViewByType(vdLib cell v nil "a")
        foreach(ih dst~>instHeaders
          when(member(ih~>libName '("TV3_CELLS" "TV3_CELLS37" "TV3_NEW" "TV2_TSPC" "TV2_NEW" "TV2_E" "TV3_L4"))
            dbSetInstHeaderMasterName(ih vdLib ih~>cellName ih~>viewName)
            n = n + 1))
        when(v == "schematic" vdOut("  %s schCheck %L\n" cell schCheck(dst)))
        dbSave(dst) dbClose(dst)
      else vdOut("!! khong mo duoc %s/%s/%s\n" srcLib cell v)))
    vdOut("chep %s/%s (doi %d tham chieu)\n" srcLib cell n)
    t))

;; ---------------- symbol
procedure(vdSymBegin(cell)
  dbOpenCellViewByType(vdLib cell "symbol" "schematicSymbol" "w"))
procedure(vdLine(cv pts) dbCreateLine(cv list("device" "drawing") pts))
procedure(vdEll(cv bb) dbCreateEllipse(cv list("device" "drawing") bb))
procedure(vdTxt(cv lpp xy txt just h) dbCreateLabel(cv lpp xy txt just "R0" "stick" h))
procedure(vdSymPin(cv name dir xy lxy just)
  let((net term fig x y)
    x = car(xy) y = cadr(xy)
    net = dbMakeNet(cv name)
    term = dbCreateTerm(net name dir)
    fig = dbCreateRect(cv list("pin" "drawing") list(list(x - 0.03125 y - 0.03125) list(x + 0.03125 y + 0.03125)))
    dbCreatePin(net fig name)
    when(lxy vdTxt(cv list("pin" "annotate") lxy name just 0.05))
    t))
procedure(vdSymEnd(cv cell bb namexy namejust iny)
  let((l)
    dbCreateRect(cv list("instance" "drawing") bb)
    vdTxt(cv list("annotate" "drawing8") namexy cell namejust 0.0625)
    l = vdTxt(cv list("annotate" "drawing7") list(0.0 iny) "[@instanceName]" "lowerLeft" 0.0625)
    l~>labelType = "NLPLabel"
    dbSave(cv) dbClose(cv)
    vdOut("symbol %s\n" cell)))

;; ---------------- schematic
procedure(vdSchBegin(cell) dbOpenCellViewByType(vdLib cell "schematic" "schematic" "w"))
procedure(vdM(lib cell) dbOpenCellViewByType(lib cell "symbol" nil "r"))
procedure(vdParam(inst name value)
  let((cdf p)
    cdf = cdfGetInstCDF(inst)
    p = cdf && cdfFindParamByName(cdf name)
    if(p then p~>value = value t else nil)))
procedure(vdInst(cv lib cell name xy orient)
  schCreateInst(cv vdM(lib cell) name xy orient))
procedure(vdMos(cv dev name xy orient w l)
  let((i)
    i = vdInst(cv "gpdk090" dev name xy orient)
    vdParam(i "w" w) vdParam(i "l" l) vdParam(i "fw" w) vdParam(i "fingers" "1")
    i))
procedure(vdW(cv pts) schCreateWire(cv "draw" "direct" pts 0.0625 0.0625 0.0))
procedure(vdLab(cv w xy name) when(w schCreateWireLabel(cv car(w) xy name "lowerLeft" "R0" "stick" 0.0625 nil)))
procedure(vdPin(cv name dir xy)
  let((m o)
    m = vdM("basic" cond((dir == "input" "ipin") (dir == "output" "opin") (t "iopin")))
    o = cond((dir == "input" list(car(xy) + 0.0625 cadr(xy))) (dir == "output" list(car(xy) - 0.0625 cadr(xy))) (t xy))
    schCreatePin(cv m name dir nil o "R0")))
procedure(vdNc(cv xy orient) schCreateInst(cv vdM("basic" "noConn") nil xy orient))
procedure(vdSchEnd(cv cell)
  let((c)
    c = schCheck(cv)
    dbSave(cv) dbClose(cv)
    vdOut("schematic %s schCheck %L\n" cell c)))
'''


def fnum(v):
    v = round(v, 6)
    t = "%.6f" % v
    t = t.rstrip("0").rstrip(".")
    return t if t not in ("-0", "") else "0"


def pt(p):
    return "list(%s %s)" % (fnum(p[0]), fnum(p[1]))


def pts(ps):
    return "list(" + " ".join(pt(p) for p in ps) + ")"


def sym_skill(name, d):
    W, H = d["box"]
    L = ['let((cv) cv = vdSymBegin("%s")' % name]
    for s in d["shapes"]:
        if s[0] == "line":
            L.append("  vdLine(cv %s)" % pts(s[1]))
        elif s[0] == "ellipse":
            x0, y0, x1, y1 = s[1]
            L.append("  vdEll(cv %s)" % pts([(x0, y0), (x1, y1)]))
    block = "texts_in" in d
    for (p, dr, (x, y), sd) in d["pins"]:
        if block:
            L.append('  vdSymPin(cv "%s" "%s" %s nil nil)' % (p, dr, pt((x, y))))
        else:
            lxy, just = {"L": ((x + 0.05, y + 0.03125), "lowerLeft"), "R": ((x - 0.05, y + 0.03125), "lowerRight"),
                         "T": ((x + 0.0375, y - 0.0625), "centerLeft"), "B": ((x + 0.0375, y + 0.0625), "centerLeft")}[sd]
            L.append('  vdSymPin(cv "%s" "%s" %s %s "%s")' % (p, dr, pt((x, y)), pt(lxy), just))
    for (xy, txt, just) in d.get("texts_in", []):
        L.append('  vdTxt(cv list("pin" "annotate") %s "%s" "%s" 0.05)' % (pt(xy), txt, just))
    for (xy, txt, just) in d.get("extra_text", []):
        if txt in ("0", "1"):
            L.append('  vdTxt(cv list("device" "drawing") %s "%s" "%s" 0.0625)' % (pt(xy), txt, just))
    bb = d.get("bb", (-0.25, -0.25, W + 0.25, H + 0.25))
    if block:
        nxy, nj = (W / 2, H / 2), "centerCenter"
    elif d.get("cellpos") == "tr":
        nxy, nj = (bb[2] - 0.05, bb[3] - 0.05), "upperRight"
    else:
        nxy, nj = (bb[2] - 0.05, bb[1] + 0.05), "lowerRight"
    L.append('  vdSymEnd(cv "%s" %s %s "%s" %s))' % (name, pts([(bb[0], bb[1]), (bb[2], bb[3])]), pt(nxy), nj, fnum(H + 0.0625 if block else bb[3] - 0.1875)))
    return "\n".join(L)


def sch_skill(lay):
    L = ['let((cv w) cv = vdSchBegin("%s")' % lay.cell]
    for r in lay.rows:
        for it in r["items"]:
            s = lay.syms[it.master]
            if it.master in ("nmos1v", "pmos1v"):
                L.append('  vdMos(cv "%s" "%s" %s "%s" "%s" "%s")' % (it.master, it.name, pt((it.x, it.y)), it.orient,
                                                                    it.params["w"], it.params["l"]))
            elif it.params:
                ps = " ".join('vdParam(i "%s" "%s")' % (k, v) for k, v in it.params.items())
                L.append('  let((i) i = vdInst(cv "%s" "%s" "%s" %s "%s") %s)' % (s.lib, it.master, it.name, pt((it.x, it.y)), it.orient, ps))
            else:
                L.append('  vdInst(cv "%s" "%s" "%s" %s "%s")' % (s.lib, it.master, it.name, pt((it.x, it.y)), it.orient))
    lab = {}
    for (net, xy) in lay.labels:
        lab.setdefault(net, []).append(xy)
    for net, ps in lay.wires:
        L.append("  w = vdW(cv %s)" % pts(ps))
        # nhan ten net: tren doan ngang chua diem nhan
        for xy in list(lab.get(net, [])):
            for a, b in zip(ps, ps[1:]):
                if abs(a[1] - b[1]) < 1e-6 and abs(a[1] - xy[1]) < 1e-6 and min(a[0], b[0]) - 1e-6 <= xy[0] <= max(a[0], b[0]) + 1e-6:
                    L.append('  vdLab(cv w %s "%s")' % (pt((xy[0], xy[1] + 0.03125)), net))
                    lab[net].remove(xy)
                    break
    for (xy, sd) in lay.noconn:
        L.append("  vdNc(cv %s \"%s\")" % (pt(xy), "R90" if sd in ("L", "R") else "R0"))
    if getattr(lay, "gndsym", None):
        L.append('  vdInst(cv "analogLib" "gnd" "G0" %s "R0")' % pt(lay.gndsym))
    for (name, d, xy) in lay.pinsites:
        L.append('  vdPin(cv "%s" "%s" %s)' % (name, d, pt(xy)))
    L.append('  vdSchEnd(cv "%s"))' % lay.cell)
    return "\n".join(L)


def main(out):
    syms = cells.mk_syms()
    SD = symdef.all_symbols()
    lays = cells.all_layouts(syms)
    parts = [HEAD]
    parts.append(";; ===== 1. chep cell TV3, TV2")
    for c in TV3:
        parts.append('vdCopy("TV3_NEW" "%s")' % c)
    for c in TV2:
        parts.append('vdCopy("TV2_NEW" "%s")' % c)
    for c in ("TSPC_DFF_R_OPT", "TSPC_DFF_S_OPT"):   # ban toi uu cua TV2 (eb113b4): LFSR, CFSR, LT-RTPG tu 12/12/2026
        parts.append('vdCopy("TV2_E" "%s")' % c)
    parts.append(";; ===== 2. symbol cua TV4 (va ban sao cell TV1)")
    for n, d in SD.items():
        parts.append(sym_skill(n, d))
    parts.append(";; ===== 3. schematic")
    order = ["INV_CLK", "TV1_INV_QB", "TV1_NOR", "TV1_TG", "DFF_TSPC_TMP", "DFF_MS_TMP", "AND2_T", "MUX2_N",
             "MS_DFF_SetReset", "DFF_MS", "TSPC_LFSR_8bit", "TSPC_LFSR_8bit_CMOS", "TSPC_CFSR_8bit", "MS_LFSR_8bit", "LT_RTPG_8bit"]
    for n in order:
        lay = lays[n]
        lay.build()
        errs = lay.check()
        if errs:
            raise SystemExit("%s: %s" % (n, errs[:3]))
        parts.append(sch_skill(lay))
    if os.environ.get("ONLY_TB") == "ADE":
        # 11/12/2026: chi ve them cell va testbench cho ADE L (khong ve lai cell cu)
        new = ["TSPC_CFSR_8bit_CMOS", "TSPC_CFSR_8bit_FB", "TSPC_CFSR_8bit_OPT", "MS_LFSR_8bit_ck"]
        parts = [HEAD, 'vdCopy("TV3_CELLS37" "CFSR_FB_CMOS")']
        for n in new:
            parts.append(sym_skill(n, SD[n]))
        for n in new:
            lay = lays[n]; lay.build(); errs = lay.check()
            if errs:
                raise SystemExit("%s: %s" % (n, errs[:3]))
            parts.append(sch_skill(lay))
    elif os.environ.get("ONLY_TB") == "V34":
        # 12/12/2026: TSPC_CFSR_8bit doi sang V34 (CFSR_FB_O16 cua TV3) + TSPC_DFF_R_OPT cua TV2; ban cu giu ten TSPC_CFSR_8bit_OPT3
        parts = [HEAD, 'vdCopy("TV2_E" "TSPC_DFF_R_OPT")'] + ['vdCopy("TV3_L4" "%s")' % c for c in
                 ("DPL_XOR_O16", "INV_O16", "XOR2_5T_O16", "NAND3_O16", "OAI21_O16", "XOR2_C2TG_NOINV_O16", "CFSR_FB_O16")]
        parts.append(sym_skill("TSPC_CFSR_8bit_OPT3", SD["TSPC_CFSR_8bit_OPT3"]))
        for n in ("TSPC_CFSR_8bit", "TSPC_CFSR_8bit_OPT3"):
            lay = lays[n]; lay.build(); errs = lay.check()
            if errs:
                raise SystemExit("%s: %s" % (n, errs[:3]))
            parts.append(sch_skill(lay))
    elif os.environ.get("ONLY_TB"):
        parts = [HEAD]
    tbl = dict(cells.tb_layouts(syms))
    tbl.update(cells.tb_do_layouts(syms))
    if os.environ.get("ONLY_TB") == "DO":
        tbl = cells.tb_do_layouts(syms)
    if os.environ.get("ONLY_TB") == "DOC":
        tbl = {"tb_DO_TRE_CFSR": cells.tb_do_layouts(syms)["tb_DO_TRE_CFSR"]}
    if os.environ.get("ONLY_TB") == "ADE":
        tbl = dict(cells.tb_layouts(syms))
    if os.environ.get("ONLY_TB") == "V34":
        tbl = {"tb_cmp_CFSR_OPT3": cells.tb_layouts(syms)["tb_cmp_CFSR_OPT3"]}
    for n, lay in tbl.items():
        lay.build()
        errs = lay.check()
        if errs:
            raise SystemExit("%s: %s" % (n, errs[:3]))
        parts.append('vdR = errset(progn(\n%s\n) t)\nunless(vdR vdOut("LOI %s %%L\\n" errset.errset))' % (sch_skill(lay), n))
    tbs = " ".join('"%s"' % n for n in tbl)
    parts.append('foreach(c list(%s)\n  let((cv) cv = dbOpenCellViewByType("tv4" c "schematic" "schematic" "a")\n'
                 '    fprintf(vdLog "resave %%s schCheck %%L\\n" c schCheck(cv)) dbSave(cv) dbClose(cv)))' % tbs)
    parts.append('close(vdLog)\nprintln("ve_dep xong")')
    open(out, "w").write("\n".join(parts) + "\n")
    print("ghi", out)


if __name__ == "__main__":
    main(sys.argv[1] if len(sys.argv) > 1 else "ve_dep.il")
