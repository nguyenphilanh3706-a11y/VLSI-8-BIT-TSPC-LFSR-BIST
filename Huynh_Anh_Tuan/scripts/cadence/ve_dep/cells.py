"""cells.py - dac ta schematic cua tung cell TV4 ve lai (thu tu hang, instance, ket noi lay tu netlist Spectre)."""
import re, os
from router import Inst, Layout, Sym, snap
import symdef

HAT = os.environ.get("HAT", os.path.abspath(os.path.join(os.path.dirname(__file__), "..", "..", "..")))


def parse_scs(path):
    cells, cur = {}, None
    for raw in open(path):
        s = re.sub(r"//.*$", "", raw).strip()
        if not s or s.startswith(("simulator", "include", "global")):
            continue
        if s.startswith("subckt "):
            t = s.split()
            cur = dict(name=t[1], pins=t[2:], inst=[])
            continue
        if s.startswith("ends"):
            cells[cur["name"]] = cur
            cur = None
            continue
        m = re.match(r"(\S+)\s*\(([^)]*)\)\s*(\S+)\s*(.*)$", s)
        if m and cur is not None:
            n, nodes, master, params = m.groups()
            kv = dict(x.split("=", 1) for x in params.split()) if params else {}
            cur["inst"].append((n, nodes.split(), master, kv))
    return cells


NET = {}
for f in ["cells/INV_CLK/INV_CLK.scs", "cells/AND2_T/AND2_T.scs", "cells/MUX2_N/MUX2_N.scs",
          "cells/DFF_MS_TMP/DFF_MS_TMP.scs", "cells/DFF_TSPC_TMP/DFF_TSPC_TMP.scs",
          "depend/tv1/cells/MS_DFF_SetReset/MS_DFF_SetReset.scs", "cells/DFF_MS/DFF_MS.scs",
          "depend/tv2/cells/TSPC_DFF_R/TSPC_DFF_R.scs", "depend/tv2/cells/TSPC_DFF_S/TSPC_DFF_S.scs",
          "depend/tv2/cells/TSPC_DFF_R_OPT/TSPC_DFF_R_OPT.scs", "depend/tv2/cells/TSPC_DFF_S_OPT/TSPC_DFF_S_OPT.scs", "depend/tv3/blocks/CFSR_FB_O16.scs",
          "depend/tv3/cells/INV_X1/INV_X1.scs", "depend/tv3/cells/NAND2_X1/NAND2_X1.scs", "depend/tv3/cells/NOR2_X1/NOR2_X1.scs",
          "depend/tv3/cells/XOR2_X1/XOR2_X1.scs",
          "depend/tv3/blocks/XORTAP8.scs", "depend/tv3/blocks/CFSR_FB_OPT3.scs",
          "depend/tv3/blocks/CFSR_FB.scs", "depend/tv3/blocks/CFSR_FB_OPT.scs",
          "blocks/LFSR_8bit.scs", "blocks/LT_RTPG_8bit.scs"]:
    NET.update(parse_scs(os.path.join(HAT, f)))

# --- cell phu cho testbench ADE L (11/12/2026), dung chung netlist voi cell goc:
import copy as _copy
# MS_LFSR_8bit_ck: giong MS_LFSR_8bit, inverter tao CLKB lay nguon VDDCK (do cong suat mang clock MS cong bang voi TSPC)
_c = _copy.deepcopy(NET["MS_LFSR_8bit"]); _c["name"] = "MS_LFSR_8bit_ck"; _c["pins"] = _c["pins"][:-2] + ["VDD", "VDDCK", "GND"]
_c["inst"] = [(n, ["CLK", "CLKB", "VDDCK", "GND"] if n == "ICKB" else nd, m, kv) for (n, nd, m, kv) in _c["inst"]]
NET["MS_LFSR_8bit_ck"] = _c
# TSPC_CFSR_8bit_<V>: thanh ghi TSPC_CFSR_8bit_OPT3 (8 TSPC_DFF_R, ban CFSR toi 11/12) voi khoi hoi tiep khac cua TV3 (so sanh khoi hoi tiep)
CMP_FB = {"CMOS": "CFSR_FB_CMOS", "FB": "CFSR_FB", "OPT": "CFSR_FB_OPT"}
for _v, _fb in CMP_FB.items():
    _c = _copy.deepcopy(NET["TSPC_CFSR_8bit_OPT3"]); _c["name"] = "TSPC_CFSR_8bit_" + _v
    _c["inst"] = [(n, nd, _fb if n == "IFB" else m, kv) for (n, nd, m, kv) in _c["inst"]]
    NET[_c["name"]] = _c

# ----------------------------------------------------------------------------- symbol cho router
SYMS = {}
PINS_TXT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "pins.txt")


def load_probe():
    cur = None
    for l in open(PINS_TXT):
        t = l.split()
        if l.startswith("SYM"):
            lib, cell = t[1], t[2]
            nums = [float(v) for v in re.findall(r"-?[\d.]+", l.split(cell, 1)[1])]
            cur = dict(lib=lib, cell=cell, bbox=(nums[0], nums[1], nums[2], nums[3]), pins={})
            SYMS.setdefault("@" + lib + "/" + cell, cur)
        elif l.strip().startswith("PIN"):
            nums = [float(v) for v in re.findall(r"-?[\d.]+", l.split(t[2], 1)[1])]
            cur["pins"][t[1]] = (nums[0], nums[1])


def side_of(x, y, bbox):
    x0, y0, x1, y1 = bbox
    d = {"L": abs(x - x0), "R": abs(x - x1), "B": abs(y - y0), "T": abs(y - y1)}
    return min(d, key=d.get)


def mk_syms():
    load_probe()
    out = {}
    for k, s in SYMS.items():
        lib, cell = s["lib"], s["cell"]
        if cell in ("nmos1v", "pmos1v"):
            pins = {}
            for p, (x, y) in s["pins"].items():
                pins[p] = (x, y, {"G": "L", "B": "R"}.get(p, "T" if y > 0 else "B"))
            out[cell] = Sym(pins, (-0.0625, -0.25, 0.75, 0.25), body=(-0.0625, -0.1875, 0.3125, 0.1875))
            out[cell].lib = "gpdk090"
        elif lib == "analogLib":
            pins = {p: (x, y, "T" if y > -0.1 else "B") for p, (x, y) in s["pins"].items()}
            out[cell] = Sym(pins, s["bbox"], body=(-0.25, -0.375, 0.25, 0.0))
            out[cell].lib = "analogLib"
        elif lib in ("TV3_NEW", "TV2_NEW", "TV2_E", "TV3_L4"):
            xs = [v[0] for v in s["pins"].values()]
            ys = [v[1] for v in s["pins"].values()]
            body = (min(xs) + 0.25, min(ys) + 0.25, max(xs) - 0.25, max(ys) - 0.25)
            pins = {p: (x, y, side_of(x, y, (min(xs), min(ys), max(xs), max(ys)))) for p, (x, y) in s["pins"].items()}
            out[cell] = Sym(pins, (min(xs) - 0.03, min(ys) - 0.03, max(xs) + 0.03, max(ys) + 0.03), body=body)
            out[cell].lib = "tv4"
    for name, d in symdef.all_symbols().items():
        W, H = d["box"]
        pins = {p: (x, y, sd) for (p, dr, (x, y), sd) in d["pins"]}
        bb = d.get("bb", (-0.25, -0.25, W + 0.25, H + 0.25))
        out[name] = Sym(pins, (bb[0] - 0.03, bb[1] - 0.03, bb[2] + 0.03, bb[3] + 0.03), body=(0.0, 0.0, W, H))
        out[name].lib = "tv4"
    return out


def nm(v):
    m = re.match(r"([\d.]+)u$", v)
    return "%gn" % (float(m.group(1)) * 1000) if m else v


def mos(n, nodes, master, kv, orient="R0"):
    d, g, s, b = nodes
    typ = "nmos1v" if "nmos" in master else "pmos1v"
    return Inst(n, typ, {"D": d, "G": g, "S": s, "B": b}, orient,
                params={"w": nm(kv.get("w", "")), "l": nm(kv.get("l", "100n"))})


def sub(n, nodes, master, syms, rename=None):
    pins = NET[master]["pins"] if master in NET else None
    m = (rename or {}).get(master, master)
    if pins is None:
        raise KeyError(master)
    return Inst(n, m, dict(zip(pins, nodes)))


def orient_mos(insts, prow_nets_other):
    """chon R0/MX: pMOS: S o tren khi R0; nMOS: D o tren khi R0"""
    for it in insts:
        d, s = it.conn["D"], it.conn["S"]
        if it.master == "pmos1v":
            top_r0, bot_r0 = s, d
            rail = "VDD"
        else:
            top_r0, bot_r0 = d, s
            rail = "GND"
        if it.master == "pmos1v":
            want_top = rail if rail in (d, s) else None
            if want_top is None:
                # net noi sang hang n o duoi -> quay xuong duoi
                want_bot = d if d in prow_nets_other else (s if s in prow_nets_other else None)
                it.orient = "MX" if want_bot == top_r0 else "R0"
            else:
                it.orient = "R0" if top_r0 == want_top else "MX"
        else:
            want_bot = rail if rail in (d, s) else None
            if want_bot is None:
                want_top = d if d in prow_nets_other else (s if s in prow_nets_other else None)
                it.orient = "MX" if want_top == bot_r0 else "R0"
            else:
                it.orient = "R0" if bot_r0 == want_bot else "MX"


def cell_mos(name, syms, porder=None, norder=None, extra_rows=None, offset=None):
    if offset is None:
        lay = cell_mos(name, syms, porder, norder, extra_rows, offset=0.0)
        try:
            lay.build()
            if not lay.check():
                return cell_mos(name, syms, porder, norder, extra_rows, offset=0.0)
        except Exception:
            pass
        return cell_mos(name, syms, porder, norder, extra_rows, offset=0.75)
    c = NET[name]
    P, N, O = [], [], []
    for (n, nodes, master, kv) in c["inst"]:
        if "pmos" in master:
            P.append(mos(n, nodes, master, kv))
        elif "nmos" in master:
            N.append(mos(n, nodes, master, kv))
        else:
            O.append(sub(n, nodes, master, syms))
    if porder:
        P.sort(key=lambda i: porder.index(i.name))
    if norder:
        N.sort(key=lambda i: norder.index(i.name))
    pn = {x for i in P for x in (i.conn["D"], i.conn["S"], i.conn["G"])}
    nn = {x for i in N for x in (i.conn["D"], i.conn["S"], i.conn["G"])}
    orient_mos(P, nn)
    orient_mos(N, pn)
    pitch = 1.5
    xs_p = [pitch * k for k in range(len(P))]
    xs_n = [pitch * k + offset for k in range(len(N))]
    rows = [dict(items=P, side_chan="below", bulk="up", x=xs_p),
            dict(items=N, side_chan="above", bulk="down", x=xs_n)]
    bands = [("rail", "VDD"), ("chan", 0), ("row", 0), ("chan", 1), ("row", 1), ("chan", 2), ("rail", "GND")]
    if O:
        rows.append(dict(items=O, side_chan="below"))
        bands += [("rail", "VDD"), ("chan", 3), ("row", 2), ("chan", 4), ("rail", "GND")]
    ports = port_list(c)
    return Layout(name, syms, bands, rows, ports, row_align="origin")


def port_list(c):
    out = []
    for p in c["pins"]:
        if p in ("VDD", "GND", "VDDCK") or (c["name"] == "TV1_TG" and p in ("a", "b")):
            out.append((p, "inputOutput"))
        else:
            out.append((p, "output" if p in OUTS.get(c["name"], ()) else "input"))
    return out


OUTS = {"INV_CLK": ("Y",), "AND2_T": ("Y",), "MUX2_N": ("Y",), "DFF_MS_TMP": ("Q",), "DFF_TSPC_TMP": ("Q",),
        "TV1_NOR": ("OUT",), "TV1_INV_QB": ("Q_bar",), "MS_DFF_SetReset": ("Q", "Q_bar"), "DFF_MS": ("Q",),
        "TV1_TG": (), "LT_RTPG_8bit": tuple("V%d" % k for k in range(8))}
for nm_ in ("TSPC_LFSR_8bit", "TSPC_LFSR_8bit_CMOS", "TSPC_CFSR_8bit", "MS_LFSR_8bit", "MS_LFSR_8bit_ck",
            "TSPC_CFSR_8bit_CMOS", "TSPC_CFSR_8bit_FB", "TSPC_CFSR_8bit_OPT", "TSPC_CFSR_8bit_OPT3"):
    OUTS[nm_] = tuple("Q%d" % k for k in range(8))


def cell_gate(name, syms, order=None, rows_spec=None, cols=None):
    """cell cap cong: mot (hoac nhieu) hang instance, moi hang co ray VDD tren, GND duoi"""
    c = NET[name]
    insts = {n: sub(n, nodes, master, syms) for (n, nodes, master, kv) in c["inst"]}
    if rows_spec is None:
        rows_spec = [order or [n for (n, *_r) in c["inst"]]]
    rows, bands = [], []
    for ri, names in enumerate(rows_spec):
        rows.append(dict(items=[insts[n] for n in names], side_chan="below"))
        if cols:
            rows[-1]["x"] = [cols[ri][k] for k in range(len(names))]
        bands += [("rail", "VDD"), ("chan", 2 * ri), ("row", ri), ("chan", 2 * ri + 1), ("rail", "GND")]
    return Layout(name, syms, bands, rows, port_list(c))


def all_layouts(syms):
    L = {}
    L["INV_CLK"] = cell_mos("INV_CLK", syms)
    L["TV1_INV_QB"] = cell_mos("TV1_INV_QB", syms)
    L["TV1_NOR"] = cell_mos("TV1_NOR", syms, porder=["PM0", "PM1"], norder=["NM0", "NM1"])
    L["TV1_TG"] = cell_mos("TV1_TG", syms)
    L["DFF_TSPC_TMP"] = cell_mos("DFF_TSPC_TMP", syms)
    L["DFF_MS_TMP"] = cell_mos("DFF_MS_TMP", syms)
    L["AND2_T"] = cell_gate("AND2_T", syms)
    L["MUX2_N"] = cell_gate("MUX2_N", syms)
    L["MS_DFF_SetReset"] = cell_gate("MS_DFF_SetReset", syms, rows_spec=[["I2", "I0", "I1", "I3"], ["I8", "I10", "I11", "I9", "I16"]])
    L["DFF_MS"] = cell_gate("DFF_MS", syms)
    for nm_ in ("TSPC_LFSR_8bit", "TSPC_LFSR_8bit_CMOS", "TSPC_CFSR_8bit"):
        L[nm_] = cell_gate(nm_, syms, rows_spec=[["IF%d" % k for k in range(4)], ["IF%d" % k for k in range(4, 8)] + ["IFB"]])
    for nm_ in ("TSPC_CFSR_8bit_CMOS", "TSPC_CFSR_8bit_FB", "TSPC_CFSR_8bit_OPT", "TSPC_CFSR_8bit_OPT3"):
        L[nm_] = cell_gate(nm_, syms, rows_spec=[["IF%d" % k for k in range(4)], ["IF%d" % k for k in range(4, 8)] + ["IFB"]])
    L["MS_LFSR_8bit_ck"] = cell_gate("MS_LFSR_8bit_ck", syms, rows_spec=[["ICKB"] + ["IF%d" % k for k in range(4)], ["IF%d" % k for k in range(4, 8)] + ["IFB"]])
    L["MS_LFSR_8bit"] = cell_gate("MS_LFSR_8bit", syms, rows_spec=[["ICKB"] + ["IF%d" % k for k in range(4)], ["IF%d" % k for k in range(4, 8)] + ["IFB"]])
    P = 3.75
    L["LT_RTPG_8bit"] = cell_gate("LT_RTPG_8bit", syms, cols=[[-P + 0.5] + [P * k for k in range(8)]] + [[P * k for k in range(8)]] * 3, rows_spec=[
        ["ILPB"] + ["IA%d" % k for k in range(8)], ["IX%d" % k for k in range(8)],
        ["IT%d" % k for k in range(8)], ["IM%d" % k for k in range(8)]])
    return L


# ----------------------------------------------------------------------------- testbench
SRC = [("VVDD", "vdc", "VDD", [("vdc", "vdd")]), ("VVDDCK", "vdc", "VDDCK", [("vdc", "vdd")]),
       ("VVDDL", "vdc", "VDDL", [("vdc", "vdd")]), ("VGND", "vdc", "GND", [("vdc", "0")]),
       ("VCK", "vpulse", "ck0", [("v1", "0"), ("v2", "vdd"), ("td", "tclk"), ("tr", "trf"), ("tf", "trf"), ("pw", "tclk/2-trf"), ("per", "tclk")]),
       ("VRST", "vpulse", "RST", [("v1", "vdd"), ("v2", "0"), ("td", "tclk/2"), ("tr", "20p"), ("tf", "20p"), ("pw", "1"), ("per", "2")])]


def tb_layout(tbname, dut, syms, direct=False, clk2=False):
    """testbench giong testbench netlist kieu cu (scripts/gen_tb.py): nguon VDD/VDDCK/VDDL rieng, CLK qua 2 INV_CLK
    (direct: CLK lay thang tu vpulse de quet suon trf), moi ngo ra 1 INV_X1 (LT: moi V 4 INV_X1).
    clk2: (LT sau layout) them nhanh INV_CLK rieng ckb -> CLKT cho dai LT_RTPG_8bit."""
    srcs = list(SRC)
    if direct:
        srcs = [x for x in srcs if x[0] != "VVDDCK"]
        srcs = [("VCK", "vpulse", "CLK", x[3]) if x[0] == "VCK" else x for x in srcs]
    if dut == "LT":
        srcs.append(("VLP", "vdc", "LP", [("vdc", "lp*vdd")]))
    row0 = [Inst(n, cell, {"PLUS": plus, "MINUS": "gnd!"}, params=dict(p)) for (n, cell, plus, p) in srcs]
    ck1 = Inst("XCK1", "INV_CLK", {"A": "ck0", "Y": "ckb", "VDD": "VDDCK", "GND": "GND"})
    ck2 = Inst("XCK2", "INV_CLK", {"A": "ckb", "Y": "CLK", "VDD": "VDDCK", "GND": "GND"})
    qs = {"Q%d" % k: "Q%d" % k for k in range(8)}
    pw = dict(VDD="VDD", GND="GND")
    if dut == "MS_LFSR_8bit_ck":
        pw["VDDCK"] = "VDDCK"
    du = Inst("XDUT", "TSPC_LFSR_8bit" if dut == "LT" else dut, dict(CLK="CLK", RST="RST", **pw, **qs))
    row1 = ([] if direct else [ck1, ck2]) + [du]
    ckt = "CLK"
    if clk2:
        row1.insert(2, Inst("XCK3", "INV_CLK", {"A": "ckb", "Y": "CLKT", "VDD": "VDDCK", "GND": "GND"}))
        ckt = "CLKT"
    rows = [dict(items=row0, side_chan="below", noalign=True), dict(items=row1, side_chan="below")]
    bands = [("chan", 0), ("row", 0), ("rail", "gnd!"), ("chan", 1), ("row", 1), ("chan", 2)]
    if dut == "LT":
        vs = {"V%d" % k: "V%d" % k for k in range(8)}
        lt = Inst("XLT", "LT_RTPG_8bit", dict(CLK=ckt, RST="RST", LP="LP", VDD="VDD", GND="GND", **qs, **vs))
        row1.append(lt)
        for j in range(4):
            rows.append(dict(items=[Inst("XL_V%d_%d" % (k, j), "INV_X1", {"A": "V%d" % k, "Y": None if False else "nc_V%d_%d" % (k, j), "VDD": "VDDL", "GND": "GND"})
                                    for k in reversed(range(8))], side_chan="above", x=[3.0 * k + 4.0 for k in range(8)]))
            bands += [("row", 2 + j), ("chan", 3 + j)]
    else:
        rows.append(dict(items=[Inst("XL_Q%d_0" % k, "INV_X1", {"A": "Q%d" % k, "Y": "nc_Q%d" % k, "VDD": "VDDL", "GND": "GND"})
                                for k in reversed(range(8))], side_chan="above", x=[3.0 * k + 4.0 for k in range(8)]))
        bands += [("row", 2), ("chan", 3)]
    return Layout(tbname, syms, bands, rows, [])


SRC_DO = [("VVDD", "vdc", "VDD", [("vdc", "1.2")]), ("VGND", "vdc", "GND", [("vdc", "0")]),
          ("VCK", "vpulse", "CLK", [("v1", "0"), ("v2", "1.2"), ("td", "tclk"), ("tr", "trf"), ("tf", "trf"), ("pw", "tclk/2-trf"), ("per", "tclk")]),
          ("VRST", "vpulse", "RST", [("v1", "1.2"), ("v2", "0"), ("td", "tclk/2"), ("tr", "trf"), ("tf", "trf"), ("pw", "1"), ("per", "2")])]


def tb_do_layout(tbname, lt, syms, dut="TSPC_LFSR_8bit"):
    """testbench do tre theo chuan nhom: CLK vao thang (tr = tf = trf = 50 ps), moi ngo ra tai 10 fF"""
    srcs = list(SRC_DO)
    if lt:
        srcs.append(("VLP", "vdc", "LP", [("vdc", "lp*1.2")]))
    row0 = [Inst(n, cell, {"PLUS": plus, "MINUS": "gnd!"}, params=dict(p)) for (n, cell, plus, p) in srcs]
    qs = {"Q%d" % k: "Q%d" % k for k in range(8)}
    row1 = [Inst("XDUT", dut, dict(CLK="CLK", RST="RST", VDD="VDD", GND="GND", **qs))]
    out = "Q"
    if lt:
        vs = {"V%d" % k: "V%d" % k for k in range(8)}
        row1.append(Inst("XLT", "LT_RTPG_8bit", dict(CLK="CLK", RST="RST", LP="LP", VDD="VDD", GND="GND", **qs, **vs)))
        out = "V"
    caps = [Inst("C%s%d" % (out, k), "cap", {"PLUS": "%s%d" % (out, k), "MINUS": "GND"}, params={"c": "10f"})
            for k in reversed(range(8))]
    rows = [dict(items=row0, side_chan="below", noalign=True), dict(items=row1, side_chan="below"),
            dict(items=caps, side_chan="above", x=[2.0 * k + 4.0 for k in range(8)])]
    bands = [("chan", 0), ("row", 0), ("rail", "gnd!"), ("chan", 1), ("row", 1), ("chan", 2), ("row", 2), ("chan", 3)]
    return Layout(tbname, syms, bands, rows, [])


def tb_do_layouts(syms):
    return {"tb_DO_TRE_LFSR": tb_do_layout("tb_DO_TRE_LFSR", False, syms),
            "tb_DO_TRE_LT": tb_do_layout("tb_DO_TRE_LT", True, syms),
            # them 12/12/2026: TSPC_CFSR_8bit (V34 + TSPC_DFF_R_OPT) theo chuan do tre nhom
            "tb_DO_TRE_CFSR": tb_do_layout("tb_DO_TRE_CFSR", False, syms, dut="TSPC_CFSR_8bit")}


def tb_layouts(syms):
    d = {"tb_TSPC_LFSR_8bit": tb_layout("tb_TSPC_LFSR_8bit", "TSPC_LFSR_8bit", syms),
         "tb_TSPC_CFSR_8bit": tb_layout("tb_TSPC_CFSR_8bit", "TSPC_CFSR_8bit", syms),
         "tb_LT_RTPG_8bit": tb_layout("tb_LT_RTPG_8bit", "LT", syms),
         # them 11/12/2026 cho ADE L (thay testbench netlist kieu cu)
         "tb_MS_LFSR_8bit": tb_layout("tb_MS_LFSR_8bit", "MS_LFSR_8bit", syms),
         "tb_MS_LFSR_ck": tb_layout("tb_MS_LFSR_ck", "MS_LFSR_8bit_ck", syms),
         "tb_TSPC_LFSR_8bit_CMOS": tb_layout("tb_TSPC_LFSR_8bit_CMOS", "TSPC_LFSR_8bit_CMOS", syms),
         "tb_TSPC_LFSR_slew": tb_layout("tb_TSPC_LFSR_slew", "TSPC_LFSR_8bit", syms, direct=True),
         "tb_MS_LFSR_slew": tb_layout("tb_MS_LFSR_slew", "MS_LFSR_8bit", syms, direct=True),
         "tb_LT_RTPG_clk2": tb_layout("tb_LT_RTPG_clk2", "LT", syms, clk2=True)}
    for v in CMP_FB:
        d["tb_cmp_CFSR_" + v] = tb_layout("tb_cmp_CFSR_" + v, "TSPC_CFSR_8bit_" + v, syms)
    d["tb_cmp_CFSR_OPT3"] = tb_layout("tb_cmp_CFSR_OPT3", "TSPC_CFSR_8bit_OPT3", syms)
    return d
