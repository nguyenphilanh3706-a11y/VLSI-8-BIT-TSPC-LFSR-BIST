#!/usr/bin/env python
# Generates SKILL script to create TSPC_BIST_Lib / CUT_RCA_4bit / layout (v2 - 0 DRC, LVS Match, PEX)

W_FA    = 14.58
X_FAULT = 4 * W_FA          # 58.32 um
W_FAULT = 10 * 0.54         # 5.40 um
W_TOTAL = X_FAULT + W_FAULT # 63.72 um

YP = 2.00
YN_FLT = 0.665 # shifts NM0 bottom poly endcap to 0.360 (>= 0.12 um clear of GND tap Oxide 0.24)

rects  = []
labels = []
pins   = []

def r5(v):
    return round(round(v / 0.005) * 0.005, 4)

def add_rect(layer, purpose, x0, y0, x1, y1):
    rects.append((layer, purpose, r5(min(x0,x1)), r5(min(y0,y1)), r5(max(x0,x1)), r5(max(y0,y1))))

def enforce_m1_len(yb, yt):
    if yt - yb >= 0.48:
        return yb, yt
    mid = (yb + yt) / 2.0
    nb, nt = mid - 0.24, mid + 0.24
    if nb < 0.37:
        nb, nt = 0.37, 0.85
    if nt > 2.39:
        nb, nt = 1.91, 2.39
    return nb, nt

def add_pin(net, direction, layer, x0, y0, x1, y1):
    x0, y0, x1, y1 = r5(x0), r5(y0), r5(x1), r5(y1)
    pins.append((net, direction, layer, x0, y0, x1, y1))
    labels.append((layer, "label", r5((x0+x1)/2.0), r5((y0+y1)/2.0), net))

# 1. Fault-Injection Slice Wells, Implants, Taps, and Continuous Top-Level Rails
add_rect("Nwell", "drawing", X_FAULT - 0.12, 1.38, W_TOTAL + 0.12, 3.00)
add_rect("Pimp",  "drawing", X_FAULT,        1.50, W_TOTAL,        2.42)
add_rect("Pimp",  "drawing", X_FAULT - 0.02,-0.14, W_TOTAL + 0.02, 0.26)
add_rect("Nimp",  "drawing", X_FAULT,        0.26, W_TOTAL,        1.00)
add_rect("Nimp",  "drawing", X_FAULT - 0.02, 2.42, W_TOTAL + 0.02, 2.90)

add_rect("Oxide",  "drawing", X_FAULT, 2.52, W_TOTAL, 2.88)
add_rect("Oxide",  "drawing", X_FAULT,-0.12, W_TOTAL, 0.24)
add_rect("Metal1", "drawing", 0.00,    2.52, W_TOTAL, 2.82)
add_rect("Metal1", "drawing", 0.00,   -0.06, W_TOTAL, 0.24)

x_tap = round(X_FAULT + 0.27, 4)
while x_tap < W_TOTAL - 0.15:
    add_rect("Cont", "drawing", x_tap - 0.06, 2.70, x_tap + 0.06, 2.82)
    add_rect("Cont", "drawing", x_tap - 0.06,-0.06, x_tap + 0.06, 0.06)
    x_tap = round(x_tap + 0.27, 4)

# 2. Internal Carry Ripple Straps: c1 (I0->I1), c2 (I1->I2), c3 (I2->I3)
for i in range(3):
    x_cout = i * W_FA + 13.23
    x_cin  = (i + 1) * W_FA + 0.15
    add_rect("Via1",   "drawing", x_cout - 0.07, 0.79 - 0.07,  x_cout + 0.07, 0.79 + 0.07)
    add_rect("Metal2", "drawing", x_cout - 0.13, 0.79 - 0.075, x_cin + 0.30,  0.79 + 0.075)

# 3a) PM0 (S2, FAULT_SA1_b, VDD, VDD): 4 parallel fingers x 0.25 um = 1.00 um at k = 1..4
for k in [1, 2, 3, 4]:
    xg = X_FAULT + 0.54 * k
    add_rect("Oxide", "drawing", xg - 0.15, YP - 0.125, xg + 0.15, YP + 0.125)
    add_rect("Poly",  "drawing", xg - 0.05, 1.20,       xg + 0.05, YP + 0.125 + 0.18)
    add_rect("Poly",  "drawing", xg - 0.10, 1.20,       xg + 0.10, 1.44)
    add_rect("Cont",  "drawing", xg - 0.06, 1.26,       xg + 0.06, 1.38)
    yb, yt = enforce_m1_len(1.20, 1.66 + 0.13)
    add_rect("Metal1","drawing", xg - 0.075, yb,        xg + 0.075, yt)
    add_rect("Via1",  "drawing", xg - 0.07,  1.66-0.07, xg + 0.07,  1.66+0.07)

for j in range(5):
    xsd = X_FAULT + 0.54 * (1 + j) - 0.27
    add_rect("Oxide", "drawing", xsd - 0.12, YP - 0.125, xsd + 0.12, YP + 0.125)
    add_rect("Cont",  "drawing", xsd - 0.06, YP - 0.06,  xsd + 0.06, YP + 0.06)
    if j % 2 == 0:
        add_rect("Metal1", "drawing", xsd - 0.075, YP - 0.12, xsd + 0.075, 2.76)
    else:
        yb, yt = enforce_m1_len(YP - 0.12, 2.24 + 0.13)
        add_rect("Metal1", "drawing", xsd - 0.075, yb, xsd + 0.075, yt)
        add_rect("Via1",   "drawing", xsd - 0.07, 2.24 - 0.07, xsd + 0.07, 2.24 + 0.07)

add_rect("Metal2", "drawing", X_FAULT + 0.54*1 - 0.13, 1.66 - 0.075, X_FAULT + 0.54*4 + 0.13, 1.66 + 0.075)
add_rect("Metal2", "drawing", X_FAULT + 0.81 - 0.13, 2.24 - 0.075, X_FAULT + 1.89 + 0.13, 2.24 + 0.075)
x_v2_s2_r = X_FAULT + 1.35
add_rect("Via2",   "drawing", x_v2_s2_r - 0.07, 2.24 - 0.07, x_v2_s2_r + 0.07, 2.24 + 0.07)

x_s2 = 2 * W_FA + 14.31
add_rect("Metal1", "drawing", x_s2 - 0.075, 1.85, x_s2 + 0.075, 2.37)
add_rect("Via1",   "drawing", x_s2 - 0.07,  2.24 - 0.07, x_s2 + 0.07, 2.24 + 0.07)
add_rect("Metal2", "drawing", x_s2 - 0.42,  2.24 - 0.075, x_s2 + 0.13, 2.24 + 0.075)
x_v2_s2_l = x_s2 - 0.25
add_rect("Via2",   "drawing", x_v2_s2_l - 0.07, 2.24 - 0.07, x_v2_s2_l + 0.07, 2.24 + 0.07)
add_rect("Metal3", "drawing", x_v2_s2_l - 0.13, 2.24 - 0.075, x_v2_s2_r + 0.13, 2.24 + 0.075)

# 3b) NM0 (c2, FAULT_SA0, GND, GND): 4 parallel fingers x 0.25 um = 1.00 um at k = 6..9
for k in [6, 7, 8, 9]:
    xg = X_FAULT + 0.54 * k
    add_rect("Oxide", "drawing", xg - 0.15, YN_FLT - 0.125, xg + 0.15, YN_FLT + 0.125)
    add_rect("Poly",  "drawing", xg - 0.05, YN_FLT - 0.125 - 0.18, xg + 0.05, 1.44)
    add_rect("Poly",  "drawing", xg - 0.10, 1.20,           xg + 0.10, 1.44)
    add_rect("Cont",  "drawing", xg - 0.06, 1.26,           xg + 0.06, 1.38)
    yb, yt = enforce_m1_len(1.08 - 0.13, 1.44)
    add_rect("Metal1","drawing", xg - 0.075, yb,            xg + 0.075, yt)
    add_rect("Via1",  "drawing", xg - 0.07,  1.08-0.07,     xg + 0.07,  1.08+0.07)

for j in range(5):
    xsd = X_FAULT + 0.54 * (6 + j) - 0.27
    add_rect("Oxide", "drawing", xsd - 0.12, YN_FLT - 0.125, xsd + 0.12, YN_FLT + 0.125)
    add_rect("Cont",  "drawing", xsd - 0.06, YN_FLT - 0.06,  xsd + 0.06, YN_FLT + 0.06)
    if j % 2 == 0:
        add_rect("Metal1", "drawing", xsd - 0.075, 0.00, xsd + 0.075, YN_FLT + 0.125)
    else:
        yb, yt = enforce_m1_len(0.50 - 0.13, YN_FLT + 0.125)
        add_rect("Metal1", "drawing", xsd - 0.075, yb, xsd + 0.075, yt)
        add_rect("Via1",   "drawing", xsd - 0.07, 0.50 - 0.07, xsd + 0.07, 0.50 + 0.07)

add_rect("Metal2", "drawing", X_FAULT + 0.54*6 - 0.13, 1.08 - 0.075, X_FAULT + 0.54*9 + 0.13, 1.08 + 0.075)
add_rect("Metal2", "drawing", X_FAULT + 3.51 - 0.13, 0.50 - 0.075, X_FAULT + 4.59 + 0.13, 0.50 + 0.075)
x_v2_c2_r = X_FAULT + 4.05
add_rect("Via2",   "drawing", x_v2_c2_r - 0.07, 0.50 - 0.07, x_v2_c2_r + 0.07, 0.50 + 0.07)

x_v2_c2_l = 28.50
add_rect("Via2",   "drawing", x_v2_c2_l - 0.07, 0.79 - 0.07, x_v2_c2_l + 0.07, 0.79 + 0.07)
add_rect("Metal3", "drawing", x_v2_c2_l - 0.13, 0.50 - 0.075, x_v2_c2_r + 0.13, 0.50 + 0.075)
add_rect("Metal3", "drawing", x_v2_c2_l - 0.075, 0.50 - 0.075, x_v2_c2_l + 0.075, 0.79 + 0.13)

# 4. All 18 Top-Level Pins of CUT_RCA_4bit
add_pin("VDD", "inputOutput", "Metal1", 0.00, 2.52, W_TOTAL, 2.76)
add_pin("GND", "inputOutput", "Metal1", 0.00, 0.00, W_TOTAL, 0.24)
add_pin("CIN", "input",       "Metal2", 0.15, 0.79 - 0.075, 0.45, 0.79 + 0.075)

for i in range(4):
    xo = i * W_FA
    add_pin("A%d" % i, "input",  "Metal2", xo + 0.44, 1.37 - 0.075, xo + 0.74, 1.37 + 0.075)
    add_pin("B%d" % i, "input",  "Metal2", xo + 0.98, 1.08 - 0.075, xo + 1.28, 1.08 + 0.075)
    add_pin("S%d" % i, "output", "Metal1", xo + 14.31 - 0.075, 1.15, xo + 14.31 + 0.075, 1.45)

add_pin("Cout",        "output", "Metal1", 3*W_FA + 13.23 - 0.075, 1.15, 3*W_FA + 13.23 + 0.075, 1.45)
add_pin("FAULT_SA1_b", "input",  "Metal2", X_FAULT + 0.54*1, 1.66 - 0.075, X_FAULT + 0.54*2, 1.66 + 0.075)
add_pin("FAULT_SA0",   "input",  "Metal2", X_FAULT + 0.54*6, 1.08 - 0.075, X_FAULT + 0.54*7, 1.08 + 0.075)

out = []
out.append('cv = dbOpenCellViewByType("TSPC_BIST_Lib" "CUT_RCA_4bit" "layout" "maskLayout" "w")')
out.append('unless(cv error("Cannot create CUT_RCA_4bit layout"))')
out.append('faM = dbOpenCellViewByType("TSPC_BIST_Lib" "TSPC_BIST_Lib" "layout" nil "r")')
for i in range(4):
    out.append('dbCreateInst(cv faM "I%d" %.4f:0.0 "R0" 1)' % (i, i * W_FA))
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
out.append('printf("BUILT_RCA_LAYOUT_V2 bBox=%L insts=%d shapes=%d\\n" cv~>bBox length(cv~>instances) length(cv~>shapes))')
out.append('dbClose(cv)')
out.append('exit()')

with open("/tmp/build_rca_lay_v2.il", "w") as f:
    f.write("\n".join(out) + "\n")
print("Generated /tmp/build_rca_lay_v2.il with %d rects, %d pins" % (len(rects), len(pins)))
