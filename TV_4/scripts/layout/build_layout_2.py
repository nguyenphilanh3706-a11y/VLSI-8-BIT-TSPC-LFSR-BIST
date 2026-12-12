"""build_layout_2.py - layout dai TSPC_CFSR_8bit, LT_RTPG_8bit (04/12/2026) va MS_LFSR_8bit (06/12/2026), cung cach voi build_layout.py:
xep cell thanh mot hang cao 2,76 um (pitch-matching ngang), di day Metal3 doc + Metal4 ngang (rowgen).

  python3 scripts/layout/build_layout_2.py [CFSR] [LT] [MS]   (khong tham so: ca ba dai)
Cell dung nguyen layout cua ban (khong sua):
  TSPC_DFF_R (TV2, depend/tv2/layout/gds/TV2_TSPC.gds), TSPC_DFF_R_OPT (TV2 eb113b4, dai TSPC_CFSR_8bit tu 12/12/2026);
  XOR2_TG6, XNOR2_TG6, NOR3_LP30, AOI21_LP, XOR2_TG6B (khoi hoi tiep CFSR_FB_OPT3, nay chi con ham cfsr()); cell la O16 cua V34 (dai TSPC_CFSR_8bit), XOR2_X1, NAND2_X1, INV_X1 (TV3);
  TV1_NOR, TV1_TG, TV1_INV_QB, TV1_FILL2 (cell con layout MS_DFF_SetReset cua TV1, depend/tv1/layout/gds/TV1_cells.gds).
Chan chi co Metal1 trong cell TV3: Via1 + dem Metal2 o muc hang (tv3access.py), giong cach noi chan D/RST cua cell TV2.
Ket qua: layout/gds/<khoi>.gds, layout/cdl/<khoi>.cdl, them vao layout/dien_tich.json.
"""
import os, sys, json
HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import gdstk
import rowgen, cellgen, pinaccess, tv3access
from build_layout import ROOT, TV3G, TV2G, TV2C, GDS, CDL, ACC, drop

TV1G = os.path.join(ROOT, "depend", "tv1", "layout", "gds", "TV1_cells.gds")
TV1C = os.path.join(ROOT, "depend", "tv1", "layout", "cdl", "TV1_cells.cdl")
TV3 = ["XOR2_TG6", "XNOR2_TG6", "NOR3_LP30", "AOI21_LP", "XOR2_TG6B", "XOR2_X1", "NAND2_X1", "INV_X1",
       "DPL_XOR_O16", "INV_O16", "XOR2_5T_O16", "NAND3_O16", "OAI21_O16", "XOR2_C2TG_NOINV_O16"]   # O16: khoi hoi tiep V34 (TV3 b37e1ef)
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
    # cell O16 (V34): chan da co Metal2 trong cell -> Via2 dat thang tren Metal2 do; chan chi co Metal1 xem O16_PAD, M1PINS
    "DPL_XOR_O16": {"An": (0.675, 1.68), "B": (0.27, 0.64), "Y": (1.62, 2.0), "A": (1.08, 1.25)},
    "XOR2_5T_O16": {"An": (1.08, 1.30), "Bn": (2.43, 2.32), "Y": (1.35, 0.50), "A": (2.16, 1.40)},
    "XOR2_C2TG_NOINV_O16": {"B": (2.43, 2.32), "Y": (1.35, 0.64)},
    "INV_O16": {}, "NAND3_O16": {}, "OAI21_O16": {},
}
# chan O16 chi co dem Metal1 ngan, Metal2 cua net khac sat ben: Via1 + dem Metal2 ve tay (toa do trong cell)
O16_PAD = {
    "DPL_XOR_O16": [("Via1", 1.01, 1.18, 1.15, 1.32), ("M2", 0.95, 1.09, 1.21, 1.41)],
    "XOR2_5T_O16": [("Via1", 2.09, 1.32, 2.23, 1.46), ("M2", 2.085, 1.20, 2.235, 1.74)],   # M2 >= 0,08 um2
}
# chan chi co Metal1: vi tri tren soc Metal1 (high/low) de tach Metal3 khoi chan ra o cot ben canh
M1PINS = {"TV1_TG": {"gp": "high", "gn": "low"},
          "TV1_NOR": {"A": "low", "B": "high", "OUT": "high"}, "TV1_INV_QB": {"Q": "low"},
          "NOR3_LP30": {"A": "high", "B": "high", "C": "high"}, "AOI21_LP": {"A1": "high", "A2": "high", "B": "high"},
          "NAND2_X1": {"A": "low", "B": "low"}, "INV_X1": {"A": "low", "Y": "high"},
          "INV_O16": {"A": "low", "Y": "high"}, "NAND3_O16": {"A": "low", "B": "low", "C": "low", "Y": "high"},
          "OAI21_O16": {"Y": "high", "B": "low", "A2": "low", "A1": "low"}, "XOR2_C2TG_NOINV_O16": {"An": "high", "A": "low"},
          "DPL_XOR_O16": {"Bn": "low"},
          "TSPC_DFF_R": {"QB": "high"}}


def load():
    cells, wid, acc, extra = {}, {}, {}, {}
    for c in gdstk.read_gds(TV2G).cells:
        cells[c.name] = c
        wid[c.name] = round([p for p in c.polygons if (p.layer, p.datatype) == (99, 0)][0].bounding_box()[1][0], 3)
    ro = gdstk.read_gds(os.path.join(os.path.dirname(TV2G), "TSPC_DFF_R_OPT.gds"))   # TV2 eb113b4: TSPC_DFF_R_OPT, rong 8,91 um
    for c in ro.cells:
        cells[c.name] = c
    wid["TSPC_DFF_R_OPT"] = round([p for p in cells["TSPC_DFF_R_OPT"].polygons if (p.layer, p.datatype) == (99, 0)][0].bounding_box()[1][0], 3)
    for n in TV3:
        lib = gdstk.read_gds(os.path.join(TV3G, n + ".gds"))
        cells[n] = lib.top_level()[0]
        for c in lib.cells:          # cell con (via cua Encounter...) cung phai ghi ra
            cells.setdefault(c.name, c)
        wid[n] = round(cells[n].bounding_box()[1][0] - 0.12, 3)
    for c in gdstk.read_gds(TV1G).cells:   # cell la cua TV1 (khung 2,76 um), ten doi thanh TV1_*
        cells[c.name] = c
        wid[c.name] = round([p for p in c.polygons if (p.layer, p.datatype) == (99, 0)][0].bounding_box()[1][0], 3)
        acc.setdefault(c.name, {}); extra.setdefault(c.name, [])
    # TG cua TV1: 4 chan tren 3 cot cach 0,27 um (a, gp/gn chung cot giua, b) -> dem Metal2 cua a, b khong dat duoc
    # canh gp/gn (METAL2.SP.1 >= 0,14). Noi a, b bang cau Metal1 ra ngoai cell 0,29 um (sang cell FILL2 hai ben).
    yb = 1.32
    acc["TV1_TG"].update({"a": (-0.29, yb), "b": (1.37, yb)})
    extra["TV1_TG"] += [("M1", -0.42, yb - 0.075, 0.33, yb + 0.075), ("Via1", -0.36, yb - 0.07, -0.22, yb + 0.07),
                        ("M2", -0.42, yb - 0.16, -0.16, yb + 0.16),
                        ("M1", 0.75, yb - 0.075, 1.50, yb + 0.075), ("Via1", 1.30, yb - 0.07, 1.44, yb + 0.07),
                        ("M2", 1.24, yb - 0.16, 1.50, yb + 0.16)]
    for n in ("INV_CLK",):                  # cell cua TV4 (layout/gds), diem noi nhu build_layout.py
        cells[n] = gdstk.read_gds(os.path.join(GDS, n + ".gds")).top_level()[0]
        wid[n] = 1.62; acc[n] = dict(ACC[n]); extra[n] = []
    for n, a in ACC2.items():
        acc[n] = dict(a); extra[n] = list(drop(n)) if n == "TSPC_DFF_R" else list(O16_PAD.get(n, []))
    for n, pins in M1PINS.items():
        for p, pref in pins.items():
            r = tv3access.find(cells[n], p, pref)
            if r is None:
                raise SystemExit("khong tim duoc diem noi chan %s/%s" % (n, p))
            (x, y), shapes = r
            acc[n][p] = (x, y)
            if n.endswith("_O16") or n == "TSPC_DFF_R":   # soc Metal1 rong 0,12 < Via1: them dem Metal1 doc 0,15 x 0,26 (VIA1.E.1, E.2)
                fc = cells[n].copy(n + "_m1"); fc.flatten()
                wmax = max([b[1][0] - b[0][0] for b in pinaccess.bbs(fc, 7) if pinaccess.inside((x, y), b)] or [0])
                if wmax < 0.15:
                    # dem lech 0,015 um ve phia trong neu Metal1 khac net qua gan (METAL1.SP >= 0,12): Via1 doi theo
                    mine = [b for b in pinaccess.bbs(fc, 7) if pinaccess.inside((x, y), b)][0]
                    others = [b for b in pinaccess.bbs(fc, 7) if not pinaccess.ov(b, mine) and b != mine]
                    for dx in (0, 0.015, -0.015):
                        pad = ((x + dx - 0.075, y - 0.13), (x + dx + 0.075, y + 0.13))
                        if min([tv3access._gap(pad, b) for b in others] or [9]) >= 0.12:
                            break
                    x = round(x + dx, 3); acc[n][p] = (x, y)
                    # nhanh Metal1 cung net sat duoi/tren dem (khe < 0,12 um tao notch): keo dem cham vao nhanh do
                    lo, hi = -0.13, 0.13
                    for b in pinaccess.bbs(fc, 7):
                        if b != mine and pinaccess.ov(b, mine) and b[0][0] < x + 0.075 and b[1][0] > x - 0.075:
                            if y + lo - 0.12 < b[1][1] < y + lo:
                                lo = round(b[1][1] - y, 3)
                            if y + hi < b[0][1] < y + hi + 0.12:
                                hi = round(b[0][1] - y, 3)
                    shapes = [("Via1", -0.07, -0.07, 0.07, 0.07), ("M2", -0.13, -0.16, 0.13, 0.16),
                              ("M1", -0.075, lo, 0.075, hi)]
            extra[n] += [(l, x + a, y + b, x + c, y + d) for (l, a, b, c, d) in shapes]
    # soc Metal1 OUT cua NOR (TV1) chi rong 0,12 um < Via1 0,14: them dem Metal1 0,15 x 0,15 quanh Via1 (VIA1.E.1)
    # (Via1 dat o y 1,99 tren o tiep xuc Metal1 [1,88; 2,12] cua soc; dem Metal1 rong 0,26 cho VIA1.E.2)
    x, y = acc["TV1_NOR"]["OUT"]
    shp = [s for s in extra["TV1_NOR"] if not (abs(s[1] + s[3] - 2 * x) < 1e-6 and abs(s[2] + s[4] - 2 * y) < 1e-6)]
    y = 1.99
    acc["TV1_NOR"]["OUT"] = (x, y)
    extra["TV1_NOR"] = shp + [("Via1", x - 0.07, y - 0.07, x + 0.07, y + 0.07), ("M2", x - 0.13, y - 0.16, x + 0.13, y + 0.16),
                              ("M1", x - 0.13, y - 0.075, x + 0.13, y + 0.075)]
    # gp cua TG cung cot voi gn (x 0,54): dua diem noi gp sang x 0,83 bang Metal2 (cot cua b, b da noi ra ngoai bang
    # cau Metal1) de Metal3 cua gp va gn khong chung cot, moi net clock chi can mot ray Metal4.
    x, y = acc["TV1_TG"]["gp"]
    acc["TV1_TG"]["gp"] = (round(x + 0.30, 3), y)
    extra["TV1_TG"].append(("M2", x - 0.13, y - 0.075, x + 0.43, y + 0.075))
    # TSPC_DFF_R_OPT: chan, Metal2, Via1 giong TSPC_DFF_R (chi khac khuech tan, ray rong 8,91 um) -> dung chung diem noi
    # dem Metal1 chan Y cua NAND3_O16 cach thanh Metal1 ngang cung net 0,04 um (METAL1.SP.1.1): lap khe
    extra["NAND3_O16"].append(("M1", 1.80, 1.75, 1.95, 1.81))
    acc["TSPC_DFF_R_OPT"] = dict(acc["TSPC_DFF_R"]); extra["TSPC_DFF_R_OPT"] = list(extra["TSPC_DFF_R"])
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
        if cell.startswith("TV1_FILL"):      # cell lap day: khong co transistor, khong vao CDL
            return
        if cell not in self.used:
            self.used.append(cell)
        R = self.row
        for p, n in nets.items():
            if n == "GND":
                R.tie_gnd((iname, p))
            elif n is not None and p in acc:
                R.connect(n, (iname, p))
                side = HINT.get(cell, {}).get(p)
                if side and not (p == "Y" and iname in getattr(self, "ovr", {})):
                    y = R.pins[(iname, p)][1]
                    R.pref = getattr(R, "pref", {})
                    R.pref[n] = ("below", y) if side == "out" else ("above", y)
        self.cdl.append((iname, cell, nets))


# chan sat nhau 0,27 um trong cell TV3: Metal3 cua chan "out" phai di ve phia ray nguon gan nhat,
# chan "in" di vao giua (rowgen.pref) de hai doan Metal3 khong chong len nhau
HINT = {"INV_X1": {"A": "out", "Y": "in"}, "NAND2_X1": {"B": "out", "Y": "in"},
        # O16 (V34): cap chan cach 0,27 um -> mot chan di xuong, mot chan di len
        "INV_O16": {"A": "out", "Y": "in"}, "NAND3_O16": {"A": "out", "Y": "in"}, "OAI21_O16": {"B": "out", "Y": "in"},
        "DPL_XOR_O16": {"B": "out", "Bn": "out"}, "XOR2_5T_O16": {"An": "in", "Y": "out", "A": "out", "Bn": "in"},
        "XOR2_C2TG_NOINV_O16": {"An": "in", "Y": "out", "B": "in", "A": "out"}}

PINS = {"TSPC_DFF_R": "D CLK RST Q QB", "TSPC_DFF_R_OPT": "D CLK RST Q QB", "XOR2_TG6": "A B Y", "XNOR2_TG6": "A B Y", "XOR2_TG6B": "A B Y",
        "NOR3_LP30": "A B C Y", "AOI21_LP": "A1 A2 B Y", "XOR2_X1": "A B Y", "NAND2_X1": "A B Y", "INV_X1": "A Y",
        "DPL_XOR_O16": "A An B Bn Y", "INV_O16": "A Y", "XOR2_5T_O16": "A An Bn Y", "NAND3_O16": "A B C Y",
        "OAI21_O16": "A1 A2 B Y", "XOR2_C2TG_NOINV_O16": "A An B Y"}


HDR = {}   # cell -> thu tu chan trong .SUBCKT cua file CDL (TV3: "A B GND VDD Y"; TV2: "D CLK RST Q QB VDD GND")


def cdl_line(iname, cell, nets):
    nn = dict(((p, n.split("|")[0] if n else n) for p, n in nets.items()), VDD="VDD", GND="GND")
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


FF16 = os.environ.get("FF16", "TSPC_DFF_R_OPT")   # flip-flop cua dai V34


def cfsr16(s, order):
    """Dai TSPC_CFSR_8bit voi khoi hoi tiep V34 = CFSR_FB_OPT16 (TV3, b37e1ef): dung ca Q va QB cua 8 flip-flop."""
    fb = {"DPL": ("DPL_XOR_O16", {"A": "Q5", "An": "Q5n", "B": "Q6", "Bn": "Q6n", "Y": "t56"}),
          "INV": ("INV_O16", {"A": "t56", "Y": "t56n"}),
          "X5T": ("XOR2_5T_O16", {"A": "t56", "An": "t56n", "Bn": "Q0n", "Y": "t056n"}),
          "N1": ("NAND3_O16", {"A": "Q5n", "B": "Q1n", "C": "Q2n", "Y": "m012"}),
          "N2": ("NAND3_O16", {"A": "Q6n", "B": "Q3n", "C": "Q4n", "Y": "m346"}),
          "OAI": ("OAI21_O16", {"A1": "m012", "A2": "m346", "B": "t056n", "Y": "U"}),
          "XFB": ("XOR2_C2TG_NOINV_O16", {"A": "Q7", "An": "Q7n", "B": "U", "Y": "D0"})}
    for o in order:
        if o[0] == "F":
            k = int(o[1])
            s.put("F%d" % k, FF16, {"D": "D0" if k == 0 else "Q%d" % (k - 1), "CLK": "CLK", "RST": "RST",
                                            "Q": "Q%d" % k, "QB": "Q%dn" % k})
        else:
            s.put(o, *fb[o])
    return ["CLK", "RST"] + ["Q%d" % i for i in range(8)]


def ms(s, order):
    """Dai MS_LFSR_8bit voi flip-flop that cua TV1 (MS_DFF_SetReset 26T: 4 TG + 4 NOR + INV_QB, cell la khung 2,76 um),
    dat phang tung cell la trong hang nhu dai TSPC. order: vi tri khoi XOR ('X' = sau FF7)."""
    s.put("CK", "INV_CLK", {"A": "CLK", "Y": "CLKB"})
    nf = [0]
    def fill():
        nf[0] += 1; s.put("P%d" % nf[0], "TV1_FILL2", {})
    def tg(i, a, b, gn, gp):
        fill(); s.put(i, "TV1_TG", {"a": a, "b": b, "gn": gn, "gp": gp}); fill()
    xors = lambda: (s.put("X0", "XOR2_TG6", {"A": "Q0", "B": "Q5", "Y": "t05"}),
                    s.put("X1", "XOR2_TG6", {"A": "Q6", "B": "Q7", "Y": "t67"}),
                    s.put("X2", "XOR2_X1", {"A": "t05", "B": "t67", "Y": "D0"}))
    for o in order:
        if o == "X":
            xors(); continue
        k = int(o)
        d = "D0" if k == 0 else "Q%d" % (k - 1)
        st, rs = ("RST", "GND") if k == 0 else ("GND", "RST")
        m1, m2, m3, s1, s2, q = ["%s_%d" % (n, k) for n in ("m1", "m2", "m3", "s1", "s2")] + ["Q%d" % k]
        tg("F%dT2" % k, m1, d, "CLKB", "CLK")
        s.put("F%dN0" % k, "TV1_NOR", {"A": m1, "B": st, "OUT": m2})
        tg("F%dT3" % k, m3, m1, "CLK", "CLKB")
        s.put("F%dN1" % k, "TV1_NOR", {"A": m2, "B": rs, "OUT": m3})
        tg("F%dT8" % k, s1, m2, "CLK", "CLKB")
        s.put("F%dN10" % k, "TV1_NOR", {"A": s1, "B": rs, "OUT": q})
        tg("F%dT9" % k, s2, s1, "CLKB", "CLK")
        s.put("F%dN11" % k, "TV1_NOR", {"A": q, "B": st, "OUT": s2})
        s.put("F%dI" % k, "TV1_INV_QB", {"Q": q, "Q_bar": None})
    return ["CLK", "RST"] + ["Q%d" % i for i in range(8)]


FFLT = os.environ.get("FF_LT", "TSPC_DFF_R_OPT")   # T-FF cua LT_RTPG_8bit: TSPC_DFF_R_OPT tu 12/12/2026 (truoc do TSPC_DFF_R)


def lt(s, order):
    """order: thu tu lat bit; moi lat: AND2_T (NAND2 + INV), MUX2_N (3 NAND2), XOR2_X1, FFLT (T-FF)."""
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
        s.put("T%d" % i, FFLT, {"D": "dt%d" % i, "CLK": "CLK", "RST": "RST", "Q": "tq%d" % i, "QB": None})
    return ["Q%d" % i for i in range(8)] + ["CLK", "RST", "LP"] + ["V%d" % i for i in range(8)]


def cell_cdl(used):
    txt = []
    tv3 = {}
    for f in os.listdir(os.path.join(ROOT, "depend", "tv3", "layout", "cdl")):
        tv3.update(_subckts(open(os.path.join(ROOT, "depend", "tv3", "layout", "cdl", f)).read()))
    tv2 = {}
    for n in ("TSPC_DFF_R", "TSPC_DFF_R_OPT"):
        tv2.update(_subckts(open(os.path.join(TV2C, n + ".cdl")).read()))
    tv1 = _subckts(open(TV1C).read())
    tv4 = _subckts(open(os.path.join(CDL, "INV_CLK.cdl")).read())
    for u in used:
        s = tv2.get(u) or tv1.get(u) or tv4.get(u) or tv3[u]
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


CFSR_ORDER = os.environ.get("CFSR_ORDER", "F4 F3 F2 N2 F5 N1 F1 F6 DPL INV X5T F0 OAI F7 XFB").split()   # V34 (11/12/2026): thu tu tim bang mo phong u (D0, Q0 ngan)
CFSR_OLD = "XB F0 F1 AO N0 X0 F2 F3 N1 F4 F5 F6 F7 X1"   # CFSR_FB_OPT3 (04/12/2026), ham cfsr()
MS_ORDER = os.environ.get("MS_ORDER", "0 1 2 3 4 5 6 7 X").split()
# Lat bit i dung Q(i) va Q(i+1); lat 7 dung Q7 va Q0 (quay vong), nen dat thang hang 8 lat luon co mot net Q
# noi tu dau nay sang dau kia cua dai (~150 um). Thu tu 2 1 0 7 6 5 4 3 de net dai do la Q3 (chi noi D cua FF4),
# giu Q0 ngan (Q0 la ngo ra TSPC_DFF_S va vao XOR hoi tiep, tai nang nhat). Thu tu gap vong (0 7 1 6 ...) het ray Metal4.
LT_ORDER = os.environ.get("LT_ORDER", "2 1 0 7 6 5 4 3").split()

if __name__ == "__main__":
    want = sys.argv[1:] or ["CFSR", "LT", "MS"]
    cells, wid, acc, extra = load()
    p = os.path.join(ROOT, "layout", "dien_tich.json")
    info = json.load(open(p))
    if "CFSR" in want:
        info["TSPC_CFSR_8bit"] = build("TSPC_CFSR_8bit", cfsr16, CFSR_ORDER, cells, wid, acc, extra)
    if "MS" in want:
        info["MS_LFSR_8bit"] = build("MS_LFSR_8bit", ms, MS_ORDER, cells, wid, acc, extra)
    if "LT" in want:
        info["LT_RTPG_8bit"] = build("LT_RTPG_8bit", lt, LT_ORDER, cells, wid, acc, extra)
    json.dump(info, open(p, "w"), indent=1)
    print(json.dumps({k: v["area"] for k, v in info.items()}))
