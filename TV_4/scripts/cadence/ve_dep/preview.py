"""preview.py - ve thu schematic/symbol bang matplotlib de kiem tra truoc khi dua vao Virtuoso"""
import sys, os, matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt
import matplotlib.patches as mp
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import symdef

BG = "black"
COL = dict(wire="#4aa3ff", dev="#33cc66", pin="#ff3030", txt="#ff6060", lab="#ffd24d")


def draw_symbol_shapes(ax, d, ox=0.0, oy=0.0, orient="R0", lw=1.0):
    def t(x, y):
        if orient == "MX":
            y = -y
        if orient == "MY":
            x = -x
        return ox + x, oy + y
    for s in d["shapes"]:
        if s[0] == "line":
            xs, ys = zip(*[t(*p) for p in s[1]])
            ax.plot(xs, ys, color=COL["dev"], lw=lw)
        elif s[0] == "ellipse":
            x0, y0, x1, y1 = s[1]
            (a, b), (c, e) = t(x0, y0), t(x1, y1)
            ax.add_patch(mp.Ellipse(((a + c) / 2, (b + e) / 2), abs(c - a), abs(e - b), fill=False, color=COL["dev"], lw=lw))
    for (p, dr, (x, y), sd) in d["pins"]:
        X, Y = t(x, y)
        ax.add_patch(mp.Rectangle((X - 0.03, Y - 0.03), 0.06, 0.06, color=COL["pin"]))


def draw_sym_generic(ax, sym, inst, syms_def):
    from router import Inst
    if inst.master in syms_def:
        draw_symbol_shapes(ax, syms_def[inst.master], inst.x, inst.y, inst.orient)
    else:
        b = sym.body
        x0, y0 = inst.tf(b[0], b[1])
        x1, y1 = inst.tf(b[2], b[3])
        ax.add_patch(mp.Rectangle((min(x0, x1), min(y0, y1)), abs(x1 - x0), abs(y1 - y0), fill=False, color=COL["dev"], lw=0.8))
        if inst.master in ("nmos1v", "pmos1v"):
            gx, gy = inst.tf(0.1, 0)
            ax.text(gx, gy, "N" if inst.master == "nmos1v" else "P", color=COL["dev"], fontsize=5, ha="center", va="center")
    cx, cy = inst.tf((sym.body[0] + sym.body[2]) / 2, sym.body[3] + 0.08)
    ax.text(cx, cy, "%s\n%s" % (inst.name, inst.master), color="#bbbbbb", fontsize=4, ha="center", va="bottom")
    for p in sym.pins:
        X, Y = inst.tf(sym.pins[p][0], sym.pins[p][1])
        ax.add_patch(mp.Rectangle((X - 0.025, Y - 0.025), 0.05, 0.05, color=COL["pin"]))


def render_layout(lay, out, syms_def):
    xs, ys = [], []
    for net, pts in lay.wires:
        for x, y in pts:
            xs.append(x); ys.append(y)
    w = max(xs) - min(xs) + 2
    h = max(ys) - min(ys) + 2
    sc = 1.2
    fig, ax = plt.subplots(figsize=(max(6, w * sc), max(3, h * sc)), facecolor=BG)
    ax.set_facecolor(BG)
    for r in lay.rows:
        for it in r["items"]:
            draw_sym_generic(ax, lay.syms[it.master], it, syms_def)
    for net, pts in lay.wires:
        xx, yy = zip(*pts)
        ax.plot(xx, yy, color=COL["wire"], lw=0.9)
    for net, (x, y) in lay.labels:
        ax.text(x, y + 0.02, net, color=COL["lab"], fontsize=4.5, va="bottom")
    for name, d, (x, y) in lay.pinsites:
        ax.plot([x], [y], marker=">" if d != "inputOutput" else "D", color=COL["pin"], ms=5)
        ax.text(x - 0.05 if d != "output" else x + 0.08, y, name, color=COL["txt"], fontsize=5,
                ha="right" if d != "output" else "left", va="center")
    for (x, y), sd in lay.noconn:
        ax.plot([x], [y], marker="x", color=COL["pin"], ms=4)
    ax.set_aspect("equal")
    ax.axis("off")
    fig.savefig(out, dpi=110, bbox_inches="tight", facecolor=BG)
    plt.close(fig)


def render_symbol(name, d, out):
    fig, ax = plt.subplots(figsize=(3, 3), facecolor=BG)
    ax.set_facecolor(BG)
    draw_symbol_shapes(ax, d)
    for (p, dr, (x, y), sd) in d["pins"]:
        ax.text(x, y + 0.05, p, color=COL["txt"], fontsize=6, ha="center")
    for (xy, txt, just) in d.get("texts_in", []) + d.get("extra_text", []):
        ax.text(xy[0], xy[1], txt, color=COL["txt"], fontsize=6, ha="left" if "Left" in just else ("right" if "Right" in just else "center"), va="center")
    ax.set_title(name, color="white", fontsize=8)
    ax.set_aspect("equal")
    ax.axis("off")
    fig.savefig(out, dpi=110, bbox_inches="tight", facecolor=BG)
    plt.close(fig)
