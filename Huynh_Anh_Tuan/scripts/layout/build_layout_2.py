"""build_layout_2.py - layout dai TSPC_CFSR_8bit va LT_RTPG_8bit (04/12/2026), cung cach voi build_layout.py:
xep cell thanh mot hang cao 2,76 um (pitch-matching ngang), di day Metal3 doc + Metal4 ngang (rowgen).

  python3 scripts/layout/build_layout_2.py [CFSR] [LT]
Cell dung nguyen layout cua ban (khong sua):
  TSPC_DFF_R (TV2, depend/tv2/layout/gds/TV2_TSPC.gds);
  XOR2_TG6, XNOR2_TG6, NOR3_LP30, AOI21_LP, XOR2_TG6B (khoi hoi tiep CFSR_FB_OPT3), XOR2_X1, NAND2_X1, INV_X1 (TV3).
Chan chi co Metal1 trong cell TV3: Via1 + dem Metal2 o muc hang (tv3access.py), giong cach noi chan D/RST cua cell TV2.
Ket qua: layout/gds/<khoi>.gds, layout/cdl/<khoi>.cdl, them vao layout/dien_tich.json.
"""
import os, sys, json
HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import gdstk
import rowgen, cellgen, pinaccess, tv3access
from build_layout import ROOT, TV3G, TV2G, TV2C, GDS, CDL, ACC, drop

TV3 = ["XOR2_TG6", "XNOR2_TG6", "NOR3_LP30", "AOI21_LP", "XOR2_TG6B", "XOR2_X1", "NAND2_X1", "INV_X1"]
# diem dat Via2 chon tay cho chan da co Metal2 trong cell TV3 (toa do trong cell)
ACC2 = {
    "XOR2_TG6": ACC["XOR2_TG6"],
    "XOR2_TG6B": {"A": (0.54, 1.95), "Y": (1.62, 1.37), "B": (2.43, 1.08)},
    "XNOR2_TG6": {"Y": (1.35, 1.95), "A": (2.16, 1.37), "B": (0.27, 1.08)},   # Metal3 noi bo cua Y o x 0,81
    "XOR2_X1": ACC["XOR2_X1"],
    "NOR3_LP30": {"Y": (0.27, 0.79)},
    "AOI21_LP": {"Y": (0.27, 0.79)},
    "NAND2_X1": {"Y": (1.35, 1.66)},
    "INV_X1": {},
    "TSPC_DFF_R": ACC["TSPC_DFF_R"],
}
# chan chi co Metal1: vi tri tren soc Metal1 (high/low) de tach Metal3 khoi chan ra o cot ben canh
M1PINS = {"NOR3_LP30": {"A": "high", "B": "high", "C": "high"}, "AOI21_LP": {"A1": "high", "A2": "high", "B": "high"},
          "NAND2_X1": {"A": "low", "B": "low"}, "INV_X1": {"A": "low", "Y": "high"}}


def load():
    cells, wid, acc, extra = {}, {}, {}, {}
    for c in gdstk.read_gds(TV2G).cells:
        cells[c.name] = c
        wid[c.name] = round([p for p in c.polygons if (p.layer, p.datatype) == (99, 0)][0].bounding_box()[1][0], 3)
    for n in TV3:
        lib = gdstk.read_gds(os.path.join(TV3G, n + ".gds"))
        cells[n] = lib.top_level()[0]
        for c in lib.cells:          # cell con (via cua Encounter...) cung phai ghi ra
            cells.setdefault(c.name, c)
        wid[n] = round(cells[n].bounding_box()[1][0] - 0.12, 3)
    for n, a in ACC2.items():
        acc[n] = dict(a); extra[n] = list(drop(n)) if n == "TSPC_DFF_R" else []
    for n, pins in M1PINS.items():
        for p, pref in pins.items():
            r = tv3access.find(cells[n], p, pref)
            if r is None:
                raise SystemExit("khong tim duoc diem noi chan %s/%s" % (n, p))
            (x, y), shapes = r
            acc[n][p] = (x, y)
            extra[n] += [(l, x + a, y + b, x + c, y + d) for (l, a, b, c, d) in shapes]
    return cells, wid, acc, extra


# 10 ray Metal4 trai deu tren ca chieu cao cell (0,075 .. 2,685 um, rong 0,15, cach 0,14), ke ca phia tren ray nguon
# Metal1: khoi hoi tiep CFSR va LT-RTPG can toi 9-10 net song song, 8 ray giua cua dai LFSR khong du.
# rowgen chay che do "smart": chon ray tranh Metal3 cham nhau (chan cach 0,27 um), uu tien phia theo HINT.
TRACKS = [round(0.075 + 0.29 * k, 3) for k in range(10)]


class Strip:
    def __init__(self, name, cells, wid, acc, extra):
        self.row = rowgen.Row(name, TRACKS); self.row.smart = True; self.row.obst = []
        self.c, self.w, self.a, self.e = cells, wid, acc, extra
        self.used = []; self.cdl = []

    def acc_of(self, iname, cell):
        a, e = dict(self.a[cell]), list(self.e[cell])
        for pin, (dx, shapes) in getattr(self, "ovr", {}).get(iname, {}).items():
            x, y = a[pin]
            a[pin] = (round(x + dx, 3), y)
            e += [(l, x + a0, y + b0, x + c0, y + d0) for (l, a0, b0, c0, d0) in shapes]
        return a, e

    def put(self, iname, cell, nets):
        """nets: {chan: net}; thu tu chan CDL lay theo netlist cua cell"""
        if cell == "XNOR2_TG6":   # Metal3 noi bo cua cell (thuoc net Y): vat can cho Metal3 cua net khac
            x = self.row.x
            for (a, b, c, d) in [(0.735, 0.66, 0.885, 2.025), (0.735, 1.875, 1.48, 2.025)]:
                self.row.obst.append((x + a, b, x + c, d, nets["Y"]))
        acc, ext = self.acc_of(iname, cell)
        self.row.place(iname, self.c[cell], self.w[cell], acc, ext)
        if cell not in self.used:
            self.used.append(cell)
        R = self.row
        for p, n in nets.items():
            if n is not None and p in acc:
                R.connect(n, (iname, p))
                side = HINT.get(cell, {}).get(p)
                if side and not (p == "Y" and iname in getattr(self, "ovr", {})):
                    y = R.pins[(iname, p)][1]
                    R.pref = getattr(R, "pref", {})
                    R.pref[n] = ("below", y) if side == "out" else ("above", y)
        self.cdl.append((iname, cell, nets))


# chan sat nhau 0,27 um trong cell TV3: Metal3 cua chan "out" phai di ve phia ray nguon gan nhat,
# chan "in" di vao giua (rowgen.pref) de hai doan Metal3 khong chong len nhau
HINT = {"INV_X1": {"A": "out", "Y": "in"}, "NAND2_X1": {"B": "out", "Y": "in"}}

PINS = {"TSPC_DFF_R": "D CLK RST Q QB", "XOR2_TG6": "A B Y", "XNOR2_TG6": "A B Y", "XOR2_TG6B": "A B Y",
        "NOR3_LP30": "A B C Y", "AOI21_LP": "A1 A2 B Y", "XOR2_X1": "A B Y", "NAND2_X1": "A B Y", "INV_X1": "A Y"}


HDR = {}   # cell -> thu tu chan trong .SUBCKT cua file CDL (TV3: "A B GND VDD Y"; TV2: "D CLK RST Q QB VDD GND")


def cdl_line(iname, cell, nets):
    nn = dict(nets, VDD="VDD", GND="GND")
    return "X%s %s %s" % (iname, " ".join(nn.get(p) or ("nc_%s_%s" % (iname, p)) for p in HDR[cell]), cell)


def ff(s, k, d, q):
    s.put("F%d" % k, "TSPC_DFF_R", {"D": d, "CLK": "CLK", "RST": "RST", "Q": q, "QB": None})


def cfsr(s, order):
    """order: danh sach ten cell theo thu tu dat; 'F0'..'F7' la flip-flop."""
    fb = {"X0": ("XOR2_TG6", {"A": "Q0", "B": "Q5", "Y": "t05"}),
          "X1": ("XNOR2_TG6", {"A": "Q6", "B": "Q7", "Y": "t67n"}),
          "N0": ("NOR3_LP30", {"A": "Q0", "B": "Q1", "C": "Q2", "Y": "n012"}),
          "N1": ("NOR3_LP30", {"A": "Q3", "B": "Q4", "C": "Q6", "Y": "n346"}),
          "AO": ("AOI21_LP", {"A1": "n012", "A2": "n346", "B": "t05", "Y": "wn"}),
          "XB": ("XOR2_TG6B", {"A": "t67n", "B": "wn", "Y": "D0"})}
    for o in order:
        if o[0] == "F":
            k = int(o[1]); ff(s, k, "D0" if k == 0 else "Q%d" % (k - 1), "Q%d" % k)
        else:
            s.put(o, *fb[o])
    return ["CLK", "RST"] + ["Q%d" % i for i in range(8)]


def lt(s, order):
    """order: thu tu lat bit; moi lat: AND2_T (NAND2 + INV), MUX2_N (3 NAND2), XOR2_X1, TSPC_DFF_R (T-FF)."""
    # INV tao LPB: chan A (LP) va Y (LPB) cach nhau 0,27 um, ca hai la net toan cuc -> dua diem noi chan A
    # sang trai 0,29 um bang dem Metal2 de Metal3 cua hai net khong cham nhau
    s.ovr = {"L": {"A": (-0.29, [("M2", -0.42, -0.16, 0.13, 0.16)])}}
    s.put("L", "INV_X1", {"A": "LP", "Y": "LPB"})
    # NAND2 cua TV3: chan B (x 1,08) va Y (x 1,35) cach 0,27 um. Voi NAND dung truoc INV/XOR, dua diem noi Y
    # sang phai 0,29 um bang dem Metal2 (cung dai Metal2 cua Y trong cell, x 1,35..1,77) de hai Metal3 khong cham.
    jog = {"Y": (0.29, [("M2", 0.0, -0.075, 0.42, 0.075)])}
    for i in order:
        i = int(i)
        j = (i + 1) % 8
        s.ovr["A%da" % i] = jog; s.ovr["M%dc" % i] = jog
        s.put("A%da" % i, "NAND2_X1", {"A": "Q%d" % i, "B": "Q%d" % j, "Y": "an%d" % i})
        s.put("A%db" % i, "INV_X1", {"A": "an%d" % i, "Y": "a%d" % i})
        s.put("M%da" % i, "NAND2_X1", {"A": "Q%d" % i, "B": "LPB", "Y": "na%d" % i})
        s.put("M%db" % i, "NAND2_X1", {"A": "tq%d" % i, "B": "LP", "Y": "nb%d" % i})
        s.put("M%dc" % i, "NAND2_X1", {"A": "na%d" % i, "B": "nb%d" % i, "Y": "V%d" % i})
        s.put("X%d" % i, "XOR2_X1", {"A": "tq%d" % i, "B": "a%d" % i, "Y": "dt%d" % i})
        s.put("T%d" % i, "TSPC_DFF_R", {"D": "dt%d" % i, "CLK": "CLK", "RST": "RST", "Q": "tq%d" % i, "QB": None})
    return ["Q%d" % i for i in range(8)] + ["CLK", "RST", "LP"] + ["V%d" % i for i in range(8)]


def cell_cdl(used):
    txt = []
    tv3 = {}
    for f in os.listdir(os.path.join(ROOT, "depend", "tv3", "layout", "cdl")):
        tv3.update(_subckts(open(os.path.join(ROOT, "depend", "tv3", "layout", "cdl", f)).read()))
    tv2 = {}
    for n in ("TSPC_DFF_R",):
        tv2.update(_subckts(open(os.path.join(TV2C, n + ".cdl")).read()))
    for u in used:
        s = tv2.get(u) or tv3[u]
        HDR[u] = s.splitlines()[0].split()[2:]
        txt.append(s)
    return "\n".join(txt)


def _subckts(t):
    out, cur, name = {}, [], None
    for line in t.splitlines():
        if line.upper().startswith(".SUBCKT"):
            name = line.split()[1]; cur = [line]
        elif name:
            cur.append(line)
            if line.upper().startswith(".ENDS"):
                out[name] = "\n".join(cur) + "\n"; name = None
    return out


def build(name, fn, order, cells, wid, acc, extra):
    s = Strip(name, cells, wid, acc, extra)
    s.ovr = {}
    top = fn(s, order)
    s.row.route(dict((n, None) for n in top))
    lib = gdstk.Library("tv4_lay", unit=1e-6, precision=5e-10)
    seen = set()
    for c in s.row.cell.dependencies(True):
        if c.name not in seen:
            seen.add(c.name); lib.add(c)
    lib.add(s.row.cell)
    lib.write_gds(os.path.join(GDS, name + ".gds"))
    head = ".SUBCKT %s %s VDD GND" % (name, " ".join(top))
    cells_txt = cell_cdl(s.used)
    body = [cdl_line(i, c, n) for (i, c, n) in s.cdl]
    open(os.path.join(CDL, name + ".cdl"), "w").write(cells_txt + "\n" + "\n".join([head] + body + [".ENDS"]) + "\n")
    h = getattr(s.row, "height", cellgen.H)
    return {"width": round(s.row.width, 3), "height": h, "area": round(s.row.width * h, 2),
            "metal4_tracks": s.row.track_of}


CFSR_ORDER = os.environ.get("CFSR_ORDER", "XB F0 F1 AO N0 X0 F2 F3 N1 F4 F5 F6 F7 X1").split()
# Lat bit i dung Q(i) va Q(i+1); lat 7 dung Q7 va Q0 (quay vong), nen dat thang hang 8 lat luon co mot net Q
# noi tu dau nay sang dau kia cua dai (~150 um). Thu tu 2 1 0 7 6 5 4 3 de net dai do la Q3 (chi noi D cua FF4),
# giu Q0 ngan (Q0 la ngo ra TSPC_DFF_S va vao XOR hoi tiep, tai nang nhat). Thu tu gap vong (0 7 1 6 ...) het ray Metal4.
LT_ORDER = os.environ.get("LT_ORDER", "2 1 0 7 6 5 4 3").split()

if __name__ == "__main__":
    want = sys.argv[1:] or ["CFSR", "LT"]
    cells, wid, acc, extra = load()
    p = os.path.join(ROOT, "layout", "dien_tich.json")
    info = json.load(open(p))
    if "CFSR" in want:
        info["TSPC_CFSR_8bit"] = build("TSPC_CFSR_8bit", cfsr, CFSR_ORDER, cells, wid, acc, extra)
    if "LT" in want:
        info["LT_RTPG_8bit"] = build("LT_RTPG_8bit", lt, LT_ORDER, cells, wid, acc, extra)
    json.dump(info, open(p, "w"), indent=1)
    print(json.dumps({k: v["area"] for k, v in info.items()}))
