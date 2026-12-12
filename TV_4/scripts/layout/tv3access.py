"""tv3access.py - diem noi tang tren cho chan chi co Metal1 trong cell TV3 (khong sua cell).
Voi chan khong co Metal2: dat Via1 ngay tren soc Metal1 (rong 0,15, nhu Via1 trong cell TV3) + dem Metal2 0,26 x 0,32 tren soc Metal1 cua chan,
o vi tri cach Metal1/Metal2 khac net du khoang cach; rowgen dat Via2 + Metal3 tai cung diem."""
import gdstk, pinaccess as pa

def _gap(a, b):
    dx = max(b[0][0] - a[1][0], a[0][0] - b[1][0], 0)
    dy = max(b[0][1] - a[1][1], a[0][1] - b[1][1], 0)
    return (dx * dx + dy * dy) ** 0.5 if dx and dy else max(dx, dy)

def find(cell, pin, prefer="slack"):
    """prefer: "slack" (xa vat can nhat), "high" / "low" (y cao / thap nhat hop le: de Metal3 cua chan
    ra ben canh, cach 0,27 um, di ve hai phia khac nhau)."""
    c = cell.copy(cell.name + "_flat"); c.flatten()
    lab = [l for l in c.labels if l.text == pin][0]
    m1 = pa.bbs(c, 7); m2 = pa.bbs(c, 9); m3 = pa.bbs(c, 11)
    stripe = [b for b in m1 if pa.inside(lab.origin, b)][0]
    others1 = [b for b in m1 if b != stripe and not pa.ov(b, stripe)]
    x = round((stripe[0][0] + stripe[1][0]) / 2, 3)
    best = None
    y = stripe[0][1] + 0.13          # Via1 cach dau soc Metal1 >= 0,06 (VIA1.E.2)
    while y <= stripe[1][1] - 0.13 + 1e-9:
        p1 = ((x - 0.075, y - 0.07), (x + 0.075, y + 0.07))
        p2 = ((x - 0.13, y - 0.16), (x + 0.13, y + 0.16))
        g1 = min([_gap(p1, b) for b in others1] or [9])
        g2 = min([_gap(p2, b) for b in m2] or [9])
        g3 = min([_gap(((x - 0.075, 0), (x + 0.075, 2.76)), b) for b in m3] or [9])
        if g1 >= 0.12 and g2 >= 0.14 and g3 >= 0.14:
            s = {"high": y, "low": -y}.get(prefer, min(g1 - 0.12, g2 - 0.14))
            if best is None or s > best[0]:
                best = (s, round(y, 3))
        y += 0.01
    if best is None:
        return None
    y = best[1]
    return (x, y), [("Via1", -0.07, -0.07, 0.07, 0.07), ("M2", -0.13, -0.16, 0.13, 0.16)]
