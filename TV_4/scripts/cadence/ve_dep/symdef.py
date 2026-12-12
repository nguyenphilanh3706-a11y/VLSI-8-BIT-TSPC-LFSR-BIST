"""symdef.py - dinh nghia symbol cua TV4 theo dung kieu TV3 (khung 0..W, chan cach than 0,25, luoi 0,125):
cong logic ve dung ky hieu (AND, NAND, NOR, INV, MUX, cong truyen), khoi va flip-flop ve hinh chu nhat.
Moi symbol: dict(shapes=[...], pins=[(ten, huong, (x, y), canh)], box=(W, H), title)
shape: ("line", [(x, y), ...]) | ("ellipse", (x0, y0, x1, y1)) | ("text", (x, y), chuoi, can_le, cao)
"""
import math

G = 0.0625


def arc_pts(cx, cy, r, a0, a1, n=24):
    return [(cx + r * math.cos(math.radians(a0 + (a1 - a0) * i / n)),
             cy + r * math.sin(math.radians(a0 + (a1 - a0) * i / n))) for i in range(n + 1)]


def or_body(x0, y0, h, xe):
    """than cong OR: lung lom o x0, mui o (xe, giua). Tra ve (cac duong, x cua lung tai y)"""
    ym = y0 + h / 2.0
    back = [(x0 + 0.125 * math.sin(math.pi * i / 16), y0 + h * i / 16) for i in range(17)]
    top = [(x0 + (xe - x0) * t, y0 + h - (h / 2.0) * t ** 2.2) for t in [i / 20 for i in range(21)]]
    bot = [(x, 2 * ym - y) for (x, y) in top]
    backx = lambda y: x0 + 0.125 * math.sin(math.pi * (y - y0) / h)
    return [("line", back), ("line", top), ("line", bot)], backx


def stub(pts):
    return ("line", pts)


def gate_and(name, pins_in, out, inv, extra_box=None):
    """AND/NAND 2 ngo vao, khung 1.0 x 0.75 (giong NAND2_X1 cua TV3)"""
    sh = [("line", [(0.44375, 0.0), (0.0, 0.0), (0.0, 0.75), (0.44375, 0.75)])]
    sh.append(("line", arc_pts(0.44375, 0.375, 0.375, 90, -90)))
    if inv:
        sh += [("ellipse", (0.81875, 0.3125, 0.9375, 0.4375)), ("line", [(0.9375, 0.375), (1.0, 0.375)])]
    else:
        sh += [("line", [(0.81875, 0.375), (1.0, 0.375)])]
    return sh


def sym_inv(name, a="A", y="Y"):
    sh = [("line", [(0.0, 0.0), (0.0, 0.5), (0.75, 0.25), (0.0, 0.0)]),
          ("ellipse", (0.75, 0.1875, 0.875, 0.3125)), ("line", [(0.875, 0.25), (1.0, 0.25)]),
          stub([(1.0, 0.25), (1.25, 0.25)]), stub([(0.0, 0.25), (-0.25, 0.25)]),
          stub([(0.25, 0.41667), (0.25, 0.75)]), stub([(0.25, 0.08333), (0.25, -0.25)])]
    pins = [(a, "input", (-0.25, 0.25), "L"), (y, "output", (1.25, 0.25), "R"),
            ("VDD", "inputOutput", (0.25, 0.75), "T"), ("GND", "inputOutput", (0.25, -0.25), "B")]
    return dict(shapes=sh, pins=pins, box=(1.0, 0.5), title=name, cellpos="br")


def sym_and2(name, a="A", b="B", y="Y"):
    sh = gate_and(name, None, None, False)
    sh += [stub([(0.0, 0.5), (-0.25, 0.5)]), stub([(0.0, 0.25), (-0.25, 0.25)]), stub([(1.0, 0.375), (1.25, 0.375)]),
           stub([(0.25, 0.75), (0.25, 1.0)]), stub([(0.25, 0.0), (0.25, -0.25)])]
    pins = [(a, "input", (-0.25, 0.5), "L"), (b, "input", (-0.25, 0.25), "L"), (y, "output", (1.25, 0.375), "R"),
            ("VDD", "inputOutput", (0.25, 1.0), "T"), ("GND", "inputOutput", (0.25, -0.25), "B")]
    return dict(shapes=sh, pins=pins, box=(1.0, 0.75), title=name, cellpos="br")


def sym_nor2(name, a="A", b="B", y="Y"):
    body, backx = or_body(0.0625, 0.0, 0.75, 0.8125)
    sh = body + [("ellipse", (0.8125, 0.3125, 0.9375, 0.4375)), ("line", [(0.9375, 0.375), (1.0, 0.375)]),
                 stub([(backx(0.5), 0.5), (-0.25, 0.5)]), stub([(backx(0.25), 0.25), (-0.25, 0.25)]),
                 stub([(1.0, 0.375), (1.25, 0.375)]),
                 stub([(0.25, 0.70), (0.25, 1.0)]), stub([(0.25, 0.05), (0.25, -0.25)])]
    pins = [(a, "input", (-0.25, 0.5), "L"), (b, "input", (-0.25, 0.25), "L"), (y, "output", (1.25, 0.375), "R"),
            ("VDD", "inputOutput", (0.25, 1.0), "T"), ("GND", "inputOutput", (0.25, -0.25), "B")]
    return dict(shapes=sh, pins=pins, box=(1.0, 0.75), title=name, cellpos="br")


def sym_tg(name):
    """cong truyen (transmission gate): hai tam giac nguoc chieu, gn o tren, gp (co vong tron dao) o duoi"""
    sh = [("line", [(0.125, 0.125), (0.125, 0.625), (0.875, 0.375), (0.125, 0.125)]),
          ("line", [(0.875, 0.125), (0.875, 0.625), (0.125, 0.375), (0.875, 0.125)]),
          stub([(0.125, 0.375), (-0.25, 0.375)]), stub([(0.875, 0.375), (1.25, 0.375)]),
          stub([(0.5, 0.5), (0.5, 1.0)]),
          ("ellipse", (0.4375, 0.125, 0.5625, 0.25)), stub([(0.5, 0.125), (0.5, -0.25)]),
          stub([(0.25, 0.75), (0.25, 1.0)]), stub([(0.25, 0.0), (0.25, -0.25)])]
    pins = [("b", "inputOutput", (-0.25, 0.375), "L"), ("a", "inputOutput", (1.25, 0.375), "R"),
            ("gn", "input", (0.5, 1.0), "T"), ("gp", "input", (0.5, -0.25), "B"),
            ("VDD", "inputOutput", (0.25, 1.0), "T"), ("GND", "inputOutput", (0.25, -0.25), "B")]
    return dict(shapes=sh, pins=pins, box=(1.0, 0.75), title=name, cellpos="br", nobox=True,
                extra_text=[((0.53, 0.82), "gn", "centerLeft"), ((0.56, -0.12), "gp", "centerLeft")])


def sym_mux(name):
    """MUX2 (Y = S ? B : A): hinh thang, A ("0") va B ("1") ben trai, S va SB o duoi"""
    sh = [("line", [(0.125, -0.125), (0.125, 0.875), (0.875, 0.625), (0.875, 0.125), (0.125, -0.125)]),
          stub([(0.125, 0.625), (-0.25, 0.625)]), stub([(0.125, 0.125), (-0.25, 0.125)]),
          stub([(0.875, 0.375), (1.25, 0.375)]),
          stub([(0.25, 0.83333), (0.25, 1.125)]),
          stub([(0.5, 0.0), (0.5, -0.375)]), stub([(0.75, 0.08333), (0.75, -0.375)]),
          stub([(0.25, -0.08333), (0.25, -0.375)])]
    pins = [("A", "input", (-0.25, 0.625), "L"), ("B", "input", (-0.25, 0.125), "L"),
            ("S", "input", (0.5, -0.375), "B"), ("SB", "input", (0.75, -0.375), "B"),
            ("Y", "output", (1.25, 0.375), "R"),
            ("VDD", "inputOutput", (0.25, 1.125), "T"), ("GND", "inputOutput", (0.25, -0.375), "B")]
    return dict(shapes=sh, pins=pins, box=(1.0, 0.75), title=name, cellpos="tr",
                extra_text=[((0.2, 0.625), "0", "centerLeft"), ((0.2, 0.125), "1", "centerLeft")],
                bb=(-0.25, -0.375, 1.25, 1.125))


def sym_block(name, left, right, top=("VDD",), bottom=("GND",), W=None, clk=(), clkb=(), bottom_sig=()):
    """khoi / flip-flop: hinh chu nhat. left/right: danh sach ten chan (tren xuong). clk: chan ve tam giac clock.
    bottom_sig: chan tin hieu o canh duoi (SET/RST)."""
    n = max(len(left), len(right), 2)
    H = 0.25 * (n + 1)
    if W is None:
        W = 1.25 if (bottom_sig or n > 3) else 1.0
    sh = [("line", [(0.0, 0.0), (W, 0.0), (W, H), (0.0, H), (0.0, 0.0)])]
    pins = []
    texts = []
    for i, p in enumerate(left):
        y = H - 0.25 * (i + 1)
        sh.append(stub([(0.0, y), (-0.25, y)]))
        pins.append((p[0], p[1], (-0.25, y), "L"))
        if p[0] in clk or p[0] in clkb:
            sh.append(("line", [(0.0, y + 0.0625), (0.125, y), (0.0, y - 0.0625)]))
            texts.append(((0.17, y), p[0], "centerLeft"))
        else:
            texts.append(((0.08, y), p[0], "centerLeft"))
        if p[0] in clkb:   # vong tron dao truoc tam giac clock
            sh[-2] = stub([(-0.125, y), (-0.25, y)])
            sh.append(("ellipse", (-0.125, y - 0.0625, 0.0, y + 0.0625)))
    for i, p in enumerate(right):
        y = H - 0.25 * (i + 1)
        sh.append(stub([(W, y), (W + 0.25, y)]))
        pins.append((p[0], p[1], (W + 0.25, y), "R"))
        texts.append(((W - 0.08, y), p[0], "centerRight"))
    xs = [0.25]
    for kt, p in enumerate(top):
        xt = 0.25 + 0.75 * kt
        sh.append(stub([(xt, H), (xt, H + 0.25)]))
        pins.append((p, "inputOutput", (xt, H + 0.25), "T"))
        texts.append(((xt, H - 0.07), p, "upperCenter"))
    bx = [0.25] + [0.25 + 0.25 * (k + 1) for k in range(len(bottom_sig))]
    for p, x in zip(list(bottom) + [q[0] for q in bottom_sig], bx):
        sh.append(stub([(x, 0.0), (x, -0.25)]))
        d = "inputOutput" if p in bottom else [q[1] for q in bottom_sig if q[0] == p][0]
        pins.append((p, d, (x, -0.25), "B"))
        texts.append(((x, 0.07), p, "lowerCenter"))
    return dict(shapes=sh, pins=pins, box=(W, H), title=name, cellpos="center", texts_in=texts)


def all_symbols():
    S = {}
    S["INV_CLK"] = sym_inv("INV_CLK")
    S["TV1_INV_QB"] = sym_inv("TV1_INV_QB", "Q", "Q_bar")
    S["AND2_T"] = sym_and2("AND2_T")
    S["TV1_NOR"] = sym_nor2("TV1_NOR", "A", "B", "OUT")
    S["TV1_TG"] = sym_tg("TV1_TG")
    S["MUX2_N"] = sym_mux("MUX2_N")
    i, o = "input", "output"
    S["MS_DFF_SetReset"] = sym_block("MS_DFF_SetReset", [("D", i), ("CLK", i), ("CLKB", i)], [("Q", o), ("Q_bar", o)],
                                     clk=("CLK",), clkb=("CLKB",), bottom_sig=[("SET", i), ("RESET", i)], W=2.0)
    for nm in ("DFF_MS", "DFF_MS_TMP"):
        S[nm] = sym_block(nm, [("D", i), ("CLK", i), ("CLKB", i)], [("Q", o)],
                          clk=("CLK",), clkb=("CLKB",), bottom_sig=[("SET", i), ("RST", i)], W=2.0)
    S["DFF_TSPC_TMP"] = sym_block("DFF_TSPC_TMP", [("D", i), ("CLK", i)], [("Q", o)], clk=("CLK",),
                                  bottom_sig=[("SET", i), ("RST", i)], W=2.0)
    q = [("Q%d" % k, o) for k in range(8)]
    for nm in ("TSPC_LFSR_8bit", "TSPC_LFSR_8bit_CMOS", "TSPC_CFSR_8bit", "MS_LFSR_8bit",
               "TSPC_CFSR_8bit_CMOS", "TSPC_CFSR_8bit_FB", "TSPC_CFSR_8bit_OPT", "TSPC_CFSR_8bit_OPT3"):
        S[nm] = sym_block(nm, [("CLK", i), ("RST", i)], q, clk=("CLK",), W=2.0)
    S["MS_LFSR_8bit_ck"] = sym_block("MS_LFSR_8bit_ck", [("CLK", i), ("RST", i)], q, top=("VDD", "VDDCK"), clk=("CLK",), W=2.0)
    S["LT_RTPG_8bit"] = sym_block("LT_RTPG_8bit", [("Q%d" % k, i) for k in range(8)] + [("CLK", i), ("RST", i), ("LP", i)],
                                  [("V%d" % k, o) for k in range(8)], clk=("CLK",), W=2.0)
    return S
