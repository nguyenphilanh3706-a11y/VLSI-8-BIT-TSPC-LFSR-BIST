#!/usr/bin/env python
# Generates SKILL script to create TSPC_BIST_Lib / TSPC_BIST_Lib / layout (28T Mirror Full Adder)
# Pitch-matched to team standard-cell height (2.76 um rail-to-rail, 0.54 um gate pitch)
# Enforces Metal1 minimum area >= 0.072 um^2 (height >= 0.48 um at width 0.15 um)

W_CELL = 14.58  # 27 * 0.54 um

rects = []
labels = []
pins = []

def r5(v):
    return round(round(v / 0.005) * 0.005, 4)

def add_rect(layer, purpose, x0, y0, x1, y1):
    rects.append((layer, purpose, r5(min(x0,x1)), r5(min(y0,y1)), r5(max(x0,x1)), r5(max(y0,y1))))

def enforce_m1_len(yb, yt):
    # Keep within (0.37 .. 2.39) so >= 0.13 um clear of GND rail (0.24) and VDD rail (2.52)
    if yt - yb >= 0.48:
        return yb, yt
    mid = (yb + yt) / 2.0
    nb = mid - 0.24
    nt = mid + 0.24
    if nb < 0.37:
        nb = 0.37
        nt = 0.85
    if nt > 2.39:
        nt = 2.39
        nb = 1.91
    return nb, nt

def add_pin(net, direction, layer, x0, y0, x1, y1):
    x0, y0, x1, y1 = r5(x0), r5(y0), r5(x1), r5(y1)
    pins.append((net, direction, layer, x0, y0, x1, y1))
    labels.append((layer, "label", r5((x0+x1)/2.0), r5((y0+y1)/2.0), net))

# 1. Wells, Implants, Tap Diffusion, Power Rails (exact XOR2_X1 template)
add_rect("Nwell", "drawing", -0.12, 1.38, W_CELL + 0.12, 3.00)
add_rect("Pimp",  "drawing",  0.00, 1.50, W_CELL,        2.42)
add_rect("Pimp",  "drawing", -0.02,-0.14, W_CELL + 0.02, 0.26)
add_rect("Nimp",  "drawing",  0.00, 0.26, W_CELL,        1.00)
add_rect("Nimp",  "drawing", -0.02, 2.42, W_CELL + 0.02, 2.90)

add_rect("Oxide",  "drawing", 0.00, 2.52, W_CELL, 2.88)
add_rect("Oxide",  "drawing", 0.00,-0.12, W_CELL, 0.24)
add_rect("Metal1", "drawing", 0.00, 2.52, W_CELL, 2.82)
add_rect("Metal1", "drawing", 0.00,-0.06, W_CELL, 0.24)

x_tap = 0.27
while x_tap < W_CELL - 0.15:
    add_rect("Cont", "drawing", x_tap - 0.06, 2.70, x_tap + 0.06, 2.82)
    add_rect("Cont", "drawing", x_tap - 0.06,-0.06, x_tap + 0.06, 0.06)
    x_tap = round(x_tap + 0.27, 4)

add_pin("VDD", "inputOutput", "Metal1", 0.00, 2.52, W_CELL, 2.76)
add_pin("GND", "inputOutput", "Metal1", 0.00, 0.00, W_CELL, 0.24)

YP = 2.00
YN = 0.64

def add_pmos_strip(k_gates, w_list, sd_contacts):
    k0 = k_gates[0]
    for idx, k in enumerate(k_gates):
        xg = 0.54 * k
        w  = w_list[idx]
        add_rect("Oxide", "drawing", xg - 0.15, YP - w/2.0, xg + 0.15, YP + w/2.0)
    for j in range(len(k_gates) + 1):
        xsd = 0.54 * (k0 + j) - 0.27
        if j == 0:
            w_sd = max(0.24, w_list[0])
        elif j == len(k_gates):
            w_sd = max(0.24, w_list[-1])
        else:
            w_sd = max(0.24, min(w_list[j-1], w_list[j]))
            if sd_contacts.get(j) is None:
                w_sd = min(w_list[j-1], w_list[j])
        add_rect("Oxide", "drawing", xsd - 0.12, YP - w_sd/2.0, xsd + 0.12, YP + w_sd/2.0)
        net = sd_contacts.get(j)
        if net is not None:
            add_rect("Cont", "drawing", xsd - 0.06, YP - 0.06, xsd + 0.06, YP + 0.06)
            if net == "VDD":
                add_rect("Metal1", "drawing", xsd - 0.075, YP - 0.12, xsd + 0.075, 2.76)
            else:
                yb, yt = enforce_m1_len(YP - 0.12, YP + 0.12)
                add_rect("Metal1", "drawing", xsd - 0.075, yb, xsd + 0.075, yt)

def add_nmos_strip(k_gates, w_list, sd_contacts):
    k0 = k_gates[0]
    for idx, k in enumerate(k_gates):
        xg = 0.54 * k
        w  = w_list[idx]
        add_rect("Oxide", "drawing", xg - 0.15, YN - w/2.0, xg + 0.15, YN + w/2.0)
    for j in range(len(k_gates) + 1):
        xsd = 0.54 * (k0 + j) - 0.27
        net = sd_contacts.get(j)
        if net is None and 0 < j < len(k_gates):
            w_sd = min(w_list[j-1], w_list[j])
        else:
            w_sd = max(0.24, w_list[min(j, len(k_gates)-1)])
        add_rect("Oxide", "drawing", xsd - 0.12, YN - w_sd/2.0, xsd + 0.12, YN + w_sd/2.0)
        if net is not None:
            add_rect("Cont", "drawing", xsd - 0.06, YN - 0.06, xsd + 0.06, YN + 0.06)
            if net == "GND":
                add_rect("Metal1", "drawing", xsd - 0.075, 0.00, xsd + 0.075, YN + 0.12)
            else:
                yb, yt = enforce_m1_len(YN - 0.12, YN + 0.12)
                add_rect("Metal1", "drawing", xsd - 0.075, yb, xsd + 0.075, yt)

GATE_M2_Y = {
    "CIN":   0.79,
    "B":     1.08,
    "A":     1.37,
    "Sumb":  1.66,
    "Coutb": 1.95,
}

def add_gate(k, has_p, wp, has_n, wn, gnet):
    xg = 0.54 * k
    y_bot = (YN - max(0.24, wn)/2.0 - 0.14) if has_n else 1.20
    y_top = (YP + max(0.24, wp)/2.0 + 0.14) if has_p else 1.44
    if has_n:
        y_bot = min(y_bot, YN - wn/2.0 - 0.18)
    if has_p:
        y_top = max(y_top, YP + wp/2.0 + 0.18)
    add_rect("Poly", "drawing", xg - 0.05, y_bot, xg + 0.05, y_top)
    add_rect("Poly", "drawing", xg - 0.10, 1.20, xg + 0.10, 1.44)
    add_rect("Cont", "drawing", xg - 0.06, 1.26, xg + 0.06, 1.38)
    yt_via = GATE_M2_Y[gnet]
    m1_b, m1_t = enforce_m1_len(min(1.20, yt_via - 0.13), max(1.44, yt_via + 0.13))
    add_rect("Metal1", "drawing", xg - 0.075, m1_b, xg + 0.075, m1_t)
    add_rect("Via1",   "drawing", xg - 0.07,  yt_via - 0.07, xg + 0.07, yt_via + 0.07)

def add_via1_m1(x, y_from, y_via):
    yb, yt = enforce_m1_len(min(y_from, y_via) - 0.13, max(y_from, y_via) + 0.13)
    add_rect("Metal1", "drawing", x - 0.075, yb, x + 0.075, yt)
    add_rect("Via1",   "drawing", x - 0.07,  y_via - 0.07, x + 0.07, y_via + 0.07)

def add_m2_bus(y, x_list):
    x0 = min(x_list) - 0.13
    x1 = max(x_list) + 0.13
    add_rect("Metal2", "drawing", x0, y - 0.075, x1, y + 0.075)

# --- Section 1: Carry-bar (Coutb) ---
add_pmos_strip([1, 2], [0.24, 0.24], {0: "VDD", 1: None, 2: "Coutb"})
add_gate(1, True,  0.24, False, 0.0, "A")
add_gate(2, True,  0.24, False, 0.0, "B")

add_nmos_strip([4, 5], [0.12, 0.12], {0: "GND", 1: None, 2: "Coutb"})
add_gate(4, False, 0.0, True, 0.12, "B")
add_gate(5, False, 0.0, True, 0.12, "A")

add_pmos_strip([7, 8, 9], [0.24, 0.24, 0.24], {0: "Coutb", 1: "net18", 2: "VDD", 3: "net18"})
add_nmos_strip([7, 8, 9], [0.12, 0.12, 0.12], {0: "Coutb", 1: "net16", 2: "GND", 3: "net16"})
add_gate(7, True, 0.24, True, 0.12, "CIN")
add_gate(8, True, 0.24, True, 0.12, "A")
add_gate(9, True, 0.24, True, 0.12, "B")

add_via1_m1(1.35, YP, 1.95)
add_via1_m1(2.97, YN, 1.95)
add_rect("Metal1", "drawing", 3.51 - 0.075, YN - 0.12, 3.51 + 0.075, YP + 0.12)
add_via1_m1(3.51, YP, 1.95)

add_via1_m1(4.05, YP, 2.24)
add_via1_m1(5.13, YP, 2.24)
add_m2_bus(2.24, [4.05, 5.13])

add_via1_m1(4.05, YN, 0.50)
add_via1_m1(5.13, YN, 0.50)
add_m2_bus(0.50, [4.05, 5.13])

# --- Section 2: Sum-bar (Sumb) ---
add_pmos_strip([11, 12, 13], [0.36, 0.36, 0.36], {0: "VDD", 1: None, 2: None, 3: "Sumb"})
add_gate(11, True, 0.36, False, 0.0, "A")
add_gate(12, True, 0.36, False, 0.0, "B")
add_gate(13, True, 0.36, False, 0.0, "CIN")

add_nmos_strip([15, 16, 17], [0.17, 0.17, 0.17], {0: "GND", 1: None, 2: None, 3: "Sumb"})
add_gate(15, False, 0.0, True, 0.17, "CIN")
add_gate(16, False, 0.0, True, 0.17, "B")
add_gate(17, False, 0.0, True, 0.17, "A")

add_pmos_strip([19, 20, 21, 22], [0.24, 0.24, 0.24, 0.24], {0: "Sumb", 1: "net033", 2: "VDD", 3: "net033", 4: "VDD"})
add_nmos_strip([19, 20, 21, 22], [0.12, 0.12, 0.12, 0.12], {0: "Sumb", 1: "net23",  2: "GND", 3: "net23",  4: "GND"})
add_gate(19, True, 0.24, True, 0.12, "Coutb")
add_gate(20, True, 0.24, True, 0.12, "A")
add_gate(21, True, 0.24, True, 0.12, "B")
add_gate(22, True, 0.24, True, 0.12, "CIN")

add_via1_m1(7.29, YP, 1.66)
add_via1_m1(9.45, YN, 1.66)
add_rect("Metal1", "drawing", 9.99 - 0.075, YN - 0.12, 9.99 + 0.075, YP + 0.12)
add_via1_m1(9.99, 1.66, 1.66)

add_via1_m1(10.53, YP, 2.24)
add_via1_m1(11.61, YP, 2.24)
add_m2_bus(2.24, [10.53, 11.61])

add_via1_m1(10.53, YN, 0.50)
add_via1_m1(11.61, YN, 0.50)
add_m2_bus(0.50, [10.53, 11.61])

# --- Section 3: Output Inverters (Cout @ k=24, Sum @ k=26) ---
add_pmos_strip([24], [0.24], {0: "VDD", 1: "Cout"})
add_nmos_strip([24], [0.12], {0: "GND", 1: "Cout"})
add_gate(24, True, 0.24, True, 0.12, "Coutb")
add_rect("Metal1", "drawing", 13.23 - 0.075, YN - 0.12, 13.23 + 0.075, YP + 0.12)

add_pmos_strip([26], [0.26], {0: "VDD", 1: "Sum"})
add_nmos_strip([26], [0.12], {0: "GND", 1: "Sum"})
add_gate(26, True, 0.26, True, 0.12, "Sumb")
add_rect("Metal1", "drawing", 14.31 - 0.075, YN - 0.12, 14.31 + 0.075, YP + 0.12)

# --- Horizontal Metal2 Global Signal Buses ---
add_m2_bus(1.95, [1.35, 2.97, 3.51, 10.26, 12.96])
add_m2_bus(1.66, [7.29, 9.45, 9.99, 14.04])
add_m2_bus(1.37, [0.54, 2.70, 4.32, 5.94, 9.18, 10.80])
add_m2_bus(1.08, [1.08, 2.16, 4.86, 6.48, 8.64, 11.34])
add_rect("Metal2", "drawing", 0.15, 0.79 - 0.075, 11.88 + 0.13, 0.79 + 0.075)

# --- Signal Pins ---
add_pin("A",    "input",  "Metal2", 0.44, 1.37 - 0.075, 0.74, 1.37 + 0.075)
add_pin("B",    "input",  "Metal2", 0.98, 1.08 - 0.075, 1.28, 1.08 + 0.075)
add_pin("CIN",  "input",  "Metal2", 0.15, 0.79 - 0.075, 0.45, 0.79 + 0.075)
add_pin("Cout", "output", "Metal1", 13.23 - 0.075, 1.15, 13.23 + 0.075, 1.45)
add_pin("Sum",  "output", "Metal1", 14.31 - 0.075, 1.15, 14.31 + 0.075, 1.45)

out = []
out.append('techBindTechFile(ddGetObj("TSPC_BIST_Lib") "gpdk090" "tech.db" t)')
out.append('cv = dbOpenCellViewByType("TSPC_BIST_Lib" "TSPC_BIST_Lib" "layout" "maskLayout" "w")')
out.append('unless(cv error("Cannot create TSPC_BIST_Lib layout"))')
for (lay, purp, x0, y0, x1, y1) in rects:
    out.append('dbCreateRect(cv list("%s" "%s") list(%.4f:%.4f %.4f:%.4f))' % (lay, purp, x0, y0, x1, y1))
for (net, dstr, lay, x0, y0, x1, y1) in pins:
    out.append('netObj = dbMakeNet(cv "%s")' % net)
    out.append('trmObj = dbFindTermByName(cv "%s") || dbCreateTerm(netObj "%s" "%s")' % (net, net, dstr))
    out.append('figObj = dbCreateRect(cv list("%s" "pin") list(%.4f:%.4f %.4f:%.4f))' % (lay, x0, y0, x1, y1))
    out.append('dbCreatePin(netObj figObj)')
for (lay, purp, x, y, txt) in labels:
    out.append('dbCreateLabel(cv list("%s" "%s") %.4f:%.4f "%s" "centerCenter" "R0" "stick" 0.1)' % (lay, purp, x, y, txt))
out.append('dbSave(cv)')
out.append('printf("BUILT_FA_LAYOUT_V2 bBox=%L shapes=%d\\n" cv~>bBox length(cv~>shapes))')
out.append('dbClose(cv)')
out.append('exit()')

with open("/tmp/build_fa_lay_v2.il", "w") as f:
    f.write("\n".join(out) + "\n")
print("Generated /tmp/build_fa_lay_v2.il with %d rects, %d pins" % (len(rects), len(pins)))
