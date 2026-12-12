import re
"""router.py - xep instance thanh hang va di day schematic (kieu so do mach in sach): ray VDD/GND ngang,
kenh day ngang giua cac hang, moi chan di ra bang doan ngan roi doc xuong kenh. Kiem tra hinh hoc truoc khi xuat SKILL:
khong co dau day cua net nay cham vao day/chan cua net khac, moi net lien thong.
"""
import math, collections

EPS = 1e-6
GRID = 0.0625
STEP = 0.125     # buoc doc/ngang giua cac day


def snap(v, g=GRID):
    return round(round(v / g) * g, 6)


class Sym:
    """symbol: pins {ten: (x, y, canh)} (canh L R T B), bbox (x0, y0, x1, y1) cua than (de tranh day doc di xuyen)"""
    def __init__(self, pins, bbox, body=None):
        self.pins = pins
        self.bbox = bbox
        self.body = body or bbox


class Inst:
    def __init__(self, name, master, conn, orient="R0", params=None, lib=None):
        self.name, self.master, self.conn, self.orient = name, master, conn, orient
        self.params = params or {}
        self.lib = lib
        self.x = self.y = 0.0

    def tf(self, x, y):
        if self.orient == "MX":
            y = -y
        elif self.orient == "MY":
            x = -x
        return (snap(self.x + x), snap(self.y + y))


def side_tf(side, orient):
    if orient == "MX":
        return {"T": "B", "B": "T"}.get(side, side)
    if orient == "MY":
        return {"L": "R", "R": "L"}.get(side, side)
    return side


class Layout:
    """bands: danh sach tu tren xuong: ("rail", ten_net) | ("chan", id) | ("row", idx).
    rows[idx] = dict(items=[Inst...], side_chan="below"|"above", gaps=None)"""

    def __init__(self, cellname, syms, bands, rows, ports, gap_min=0.5, pitch=None, row_align="bottom",
                 label_internal=True):
        self.cell, self.syms, self.bands, self.rows, self.ports = cellname, syms, bands, rows, ports
        self.gap_min, self.pitch, self.row_align = gap_min, pitch, row_align
        self.label_internal = label_internal
        self.rails = [b[1] for b in bands if b[0] == "rail"]
        self.wires = []      # (net, [pts])
        self.labels = []     # (net, (x, y))
        self.noconn = []     # (x, y)
        self.pinsites = []   # (ten, huong, (x, y))
        self.vregs = []      # (x, y0, y1, net)

    # ------------------------------------------------------------------ helpers
    def sym(self, inst):
        return self.syms[inst.master]

    def pin_abs(self, inst, p):
        x, y, side = self.sym(inst).pins[p]
        return inst.tf(x, y), side_tf(side, inst.orient)

    def inst_box(self, inst):
        x0, y0, x1, y1 = self.sym(inst).body
        a, b = inst.tf(x0, y0), inst.tf(x1, y1)
        return (min(a[0], b[0]), min(a[1], b[1]), max(a[0], b[0]), max(a[1], b[1]))

    def full_box(self, inst):
        x0, y0, x1, y1 = self.sym(inst).bbox
        a, b = inst.tf(x0, y0), inst.tf(x1, y1)
        return (min(a[0], b[0]), min(a[1], b[1]), max(a[0], b[0]), max(a[1], b[1]))

    # ------------------------------------------------------------------ placement (x) and exits
    def place_x(self):
        """dat x cua tung instance trong moi hang: khe giua 2 instance du cho cac doan chan ra"""
        for r in self.rows:
            items = r["items"]
            x = 0.0
            for k, it in enumerate(items):
                s = self.sym(it)
                bx0, bx1 = s.bbox[0], s.bbox[2]
                if it.orient == "MY":
                    bx0, bx1 = -bx1, -bx0
                if "x" in r and r["x"][k] is not None:
                    it.x = snap(r["x"][k])
                else:
                    if k > 0:
                        prev = items[k - 1]
                        nr = self.n_side(prev, "R")
                        nl = self.n_side(it, "L")
                        gap = max(self.gap_min, STEP * 2 * (nr + nl + 2))
                        x = self.full_box(prev)[2] + gap
                    it.x = snap(x - bx0, STEP)
            # canh y: chan phai cua instance truoc va chan trai cua instance sau cung net -> cung do cao
            for k, it in enumerate(items):
                it.dy = 0.0
                it.y = 0.0
            for k in range(1, len(items)):
                a, b = items[k - 1], items[k]
                if r.get("noalign"):
                    break
                best = None
                for pa, na in a.conn.items():
                    if na is None or self.is_rail(na):
                        continue
                    (xa, ya), sa = self.pin_abs(a, pa)
                    if sa != "R":
                        continue
                    for pb, nb in b.conn.items():
                        if nb == na:
                            (xb, yb), sb = self.pin_abs(b, pb)
                            if sb == "L":
                                best = (ya, yb)
                                break
                    if best:
                        break
                if best:
                    b.dy = snap(best[0] - (best[1] - b.dy))
                    b.y = b.dy

    def n_side(self, inst, side):
        n = 0
        for p, net in inst.conn.items():
            if net is None:
                continue
            (pt, sd) = self.pin_abs(inst, p)
            if sd == side and not self.is_rail(net):
                n += 1
        return n

    def is_rail(self, net):
        return net in self.rails

    # ------------------------------------------------------------------ main
    def build(self):
        self.place_x()
        self.net_pins = collections.defaultdict(list)   # net -> [(inst, pin)]
        for r in self.rows:
            for it in r["items"]:
                for p, net in it.conn.items():
                    if net is not None:
                        self.net_pins[net].append((it, p))
        portnets = {p[0] for p in self.ports}
        # 1) noi thang Q -> D giua 2 instance ke nhau (cung y, chan phai -> chan trai)
        self.direct = {}    # net -> (p1, p2)
        self.direct_ref = {}
        for r in self.rows:
            items = r["items"]
            for a, b in zip(items, items[1:]):
                for pa, na in a.conn.items():
                    if na is None or self.is_rail(na):
                        continue
                    pta, sa = self.pin_abs(a, pa)
                    if sa != "R":
                        continue
                    for pb, nb in b.conn.items():
                        if nb != na:
                            continue
                        ptb, sb = self.pin_abs(b, pb)
                        if sb == "L" and abs(ptb[1] - pta[1]) < EPS and na not in self.direct:
                            self.direct[na] = (pta, ptb, r)
                            self.direct_ref[na] = ((a, pa), (b, pb))
        # 2) diem ra cua moi chan: (net, row, kind, data)
        self.exits = []
        for ri, r in enumerate(self.rows):
            for it in r["items"]:
                for p, net in it.conn.items():
                    if net is None:
                        continue
                    pt, side = self.pin_abs(it, p)
                    if net in self.direct and pt in self.direct[net][:2]:
                        continue
                    self.exits.append(dict(net=net, row=ri, inst=it, pin=p, pt=pt, side=side))
        # tap cho net noi thang ma con chan khac / la chan cua cell
        for net, (pa, pb, r) in self.direct.items():
            others = [e for e in self.exits if e["net"] == net]
            if others or net in portnets:
                ri = self.rows.index(r)
                self.exits.append(dict(net=net, row=ri, inst=None, pin=None, pt=(snap((pa[0] + pb[0]) / 2, STEP), pa[1]),
                                       side="TAP", seg=(pa, pb), dnet=net))
        # net chi co 1 chan va khong la chan cell -> noConn
        cnt = collections.Counter(e["net"] for e in self.exits)
        for net, (pa, pb, r) in self.direct.items():
            cnt[net] += 2
        self.nc_exits = [e for e in self.exits if cnt[e["net"]] == 1 and e["net"] not in portnets and not self.is_rail(e["net"])]
        self.exits = [e for e in self.exits if e not in self.nc_exits]
        # 3) chon kenh/ray cho moi diem ra
        for e in self.exits:
            self.assign_target(e)
        # 4) y cua cac band (can so ray trong kenh) -> lap: gan ray theo khoang x, tinh chieu cao
        self.solve()

    def band_index(self, kind, key):
        for i, b in enumerate(self.bands):
            if b[0] == kind and b[1] == key:
                return i
        raise KeyError((kind, key))

    def assign_target(self, e):
        ri, net, side = e["row"], e["net"], e["side"]
        bi = self.band_index("row", ri)
        r = self.rows[ri]
        if self.is_rail(net):
            # ray gan nhat cung ten, khong vuot qua hang khac
            up = self.find_rail(bi, -1, net)
            dn = self.find_rail(bi, +1, net)
            pref = {"T": [up, dn], "B": [dn, up]}.get(side, [up, dn] if r.get("bulk", "up") == "up" else [dn, up])
            tgt = [t for t in pref if t is not None]
            if not tgt:
                raise RuntimeError("%s: khong co ray %s cho %s" % (self.cell, net, e))
            e["target"] = ("rail", tgt[0])
            e["dir"] = -1 if tgt[0] < bi else +1
            return
        if side == "T":
            d = -1
        elif side == "B":
            d = +1
        else:
            d = +1 if r.get("side_chan", "below") == "below" else -1
            if e.get("prefer"):
                d = e["prefer"]
        c = bi + d
        if not (0 <= c < len(self.bands)) or self.bands[c][0] != "chan":
            raise RuntimeError("%s: khong co kenh %s hang %d" % (self.cell, "duoi" if d > 0 else "tren", ri))
        e["target"] = ("chan", c)
        e["dir"] = d

    def find_rail(self, bi, d, net):
        i = bi + d
        while 0 <= i < len(self.bands):
            b = self.bands[i]
            if b[0] == "row":
                return None
            if b[0] == "rail" and b[1] == net:
                return i
            i += d
        return None

    # ------------------------------------------------------------------ solve geometry
    def solve(self):
        # x cua doan doc tung diem ra (stagger theo canh, tranh cat nhau)
        self.stub_x()
        portnets = {p[0]: p[1] for p in self.ports}
        allx = []
        for r in self.rows:
            for it in r["items"]:
                b = self.full_box(it)
                allx += [b[0], b[2]]
        allx += [e["vx"] for e in self.exits]
        self.xl = snap(min(allx) - 1.0, STEP)
        self.xr = snap(max(allx) + 1.0, STEP)
        # net -> cac kenh co mat
        self.netchan = collections.defaultdict(dict)    # net -> {band: [x...]}
        for e in self.exits:
            if e["target"][0] == "chan":
                self.netchan[e["net"]].setdefault(e["target"][1], []).append(e["vx"])
        # chan cua cell chua co kenh (chi noi thang 2 chan va la chan cell) da co tap
        for net, d in portnets.items():
            if self.is_rail(net):
                continue
            if not self.netchan.get(net):
                raise RuntimeError("%s: chan %s khong co diem noi" % (self.cell, net))
            ch = self.pick_port_chan(net)
            self.netchan[net][ch].append(self.xl if d == "input" else self.xr)
        # jumper giua cac kenh cua cung net: chon x sau khi co y -> lap 3 lan
        self.jumpers = {}
        for it in range(30):
            self.assign_tracks()
            self.compute_y()
            self.refresh()
            ch2 = self.fix_side_exits()
            changed = self.place_jumpers() or ch2
            if not changed and it > 0:
                break
        self.assign_tracks()
        self.compute_y()
        self.refresh()
        self.emit()

    def pick_port_chan(self, net):
        chans = sorted(self.netchan[net])
        return chans[0]

    def stub_x(self):
        """x cua doan doc cho tung diem ra. Chan tren/duoi: doc ngay tai chan. Chan trai/phai: doan ngang ra khe roi doc."""
        groups = collections.defaultdict(list)
        for e in self.exits:
            if e["side"] in ("T", "B"):
                e["vx"] = e["pt"][0]
            elif e["side"] == "TAP":
                e["vx"] = e["pt"][0]
            else:
                groups[(id(e["inst"]), e["side"], e["dir"])].append(e)
        for (iid, side, d), es in groups.items():
            # di xuong (d=+1): chan cao nhat ra xa nhat; di len: chan thap nhat ra xa nhat
            es.sort(key=lambda e: -e["pt"][1] * d)
            n = len(es)
            for k, e in enumerate(es):
                far = n - k   # chan dau danh sach xa nhat
                off = STEP * 2 * far if True else 0
                e["vx"] = snap(e["pt"][0] - off if side == "L" else e["pt"][0] + off, STEP)
        # tap: dat giua 2 nhom doan ngang cua khe
        for e in self.exits:
            if e["side"] == "TAP":
                pa, pb = e["seg"]
                ra = [x["vx"] for x in self.exits if x["side"] == "R" and abs(x["pt"][0] - pa[0]) < EPS]
                lb = [x["vx"] for x in self.exits if x["side"] == "L" and abs(x["pt"][0] - pb[0]) < EPS]
                lo = max(ra + [pa[0]]) + STEP
                hi = min(lb + [pb[0]]) - STEP
                e["vx"] = snap((lo + hi) / 2, STEP)

    def assign_tracks(self):
        """gan ray ngang trong moi kenh (left-edge). Ray cua net: [min x, max x]"""
        self.tracks = collections.defaultdict(list)    # band -> [(net, a, b, idx)]
        per = collections.defaultdict(list)
        for net, chans in self.netchan.items():
            for c, xs in chans.items():
                xs2 = list(xs) + [j[0] for j in self.jumpers.get(net, []) if c in (j[1], j[2])]
                a, b = min(xs2), max(xs2)
                per[c].append((a, b, net))
        for c, ivs in per.items():
            ivs.sort()
            ends = []
            for a, b, net in ivs:
                for k in range(len(ends)):
                    if ends[k] < a - STEP - EPS:
                        ends[k] = b
                        self.tracks[c].append((net, a, b, k))
                        break
                else:
                    ends.append(b)
                    self.tracks[c].append((net, a, b, len(ends) - 1))

    def compute_y(self):
        """y cua tung band tu tren xuong"""
        y = 0.0
        self.band_y = {}
        prev = None
        for i, b in enumerate(self.bands):
            if b[0] == "rail":
                if prev is not None:
                    y -= 0.25 if prev in ("rail",) else 0.125
                self.band_y[i] = (y, y)
            elif b[0] == "chan":
                n = 1 + max([t[3] for t in self.tracks.get(i, [])] + [-1])
                h = STEP * (n + 1)
                h = max(h, 0.25)
                if prev is not None:
                    y -= 0.0
                self.band_y[i] = (y, y - h)
                y -= h
            else:
                r = self.rows[b[1]]
                items = r["items"]
                # hang: dat sao cho mep tren bbox cao nhat = y - 0.125
                tops, bots = [], []
                for it in items:
                    x0, y0, x1, y1 = self.sym(it).bbox
                    if it.orient == "MX":
                        y0, y1 = -y1, -y0
                    tops.append(y1)
                    bots.append(y0)
                highs = [it.dy + t for it, t in zip(items, tops)]
                lows = [it.dy + b0 for it, b0 in zip(items, bots)]
                base = y - 0.125 - max(highs)
                for it in items:
                    it.y = snap(base + it.dy)
                ytop, ybot = y - 0.125, base + min(lows)
                self.band_y[i] = (ytop, ybot)
                y = ybot - 0.125
            prev = b[0]
        # y cua tung ray trong kenh: ray 0 gan tren nhat
        self.track_y = {}
        for c, ts in self.tracks.items():
            top, bot = self.band_y[c]
            for net, a, b, k in ts:
                self.track_y[(c, net)] = snap(top - STEP * (k + 1))
        for i, b in enumerate(self.bands):
            if b[0] == "rail":
                self.band_y[i] = (snap(self.band_y[i][0]), snap(self.band_y[i][0]))

    def refresh(self):
        for net, ((a, pa), (b, pb)) in self.direct_ref.items():
            p1 = self.pin_abs(a, pa)[0]
            p2 = self.pin_abs(b, pb)[0]
            r = self.direct[net][2]
            self.direct[net] = (p1, p2, r)
        for e in self.exits + self.nc_exits:
            if e["side"] == "TAP":
                p1, p2, r = self.direct[e["dnet"]]
                e["seg"] = (p1, p2)
                e["pt"] = (e["vx"] if "vx" in e else e["pt"][0], p1[1])
            else:
                e["pt"] = self.pin_abs(e["inst"], e["pin"])[0]

    def fix_side_exits(self):
        """doi x doan doc cua chan trai/phai neu trung voi doan doc khac net (chan tren/duoi, tap, chan cua instance)"""
        def span(e):
            y1 = self.ycoord(e["target"], e["net"])
            return min(e["pt"][1], y1), max(e["pt"][1], y1)
        fixed = []
        for e in self.exits:
            if e["side"] in ("T", "B", "TAP"):
                a, b = span(e)
                fixed.append((e["vx"], a, b, e["net"]))
        pins = []
        for r in self.rows:
            for it in r["items"]:
                for p, n in it.conn.items():
                    if n is not None:
                        pins.append((n, self.pin_abs(it, p)[0]))
        changed = False
        placed = []
        for e in self.exits:
            if e["side"] not in ("L", "R"):
                continue
            a, b = span(e)
            sgn = -1 if e["side"] == "L" else 1
            x0 = e["vx"]
            for k in range(0, 40):
                x = snap(x0 + sgn * k * STEP, STEP)
                bad = False
                for (vx, ya, yb, n) in fixed + placed:
                    if n != e["net"] and abs(vx - x) < EPS and not (yb < a - EPS or ya > b + EPS):
                        bad = True
                        break
                    # dau doan doc khac net nam tren doan ngang cua chan nay
                    if n != e["net"] and min(e["pt"][0], x) - EPS <= vx <= max(e["pt"][0], x) + EPS and (abs(ya - e["pt"][1]) < EPS or abs(yb - e["pt"][1]) < EPS):
                        bad = True
                        break
                if not bad:
                    for (n, q) in pins:
                        if n != e["net"] and abs(q[0] - x) < EPS and a - EPS <= q[1] <= b + EPS:
                            bad = True
                            break
                if not bad:
                    break
            if abs(x - e["vx"]) > EPS:
                e["vx"] = x
                changed = True
            placed.append((x, a, b, e["net"]))
        if changed:
            for net in self.netchan:
                pass
            self.rebuild_netchan()
        return changed

    def rebuild_netchan(self):
        portnets = {p[0]: p[1] for p in self.ports}
        self.netchan = collections.defaultdict(dict)
        for e in self.exits:
            if e["target"][0] == "chan":
                self.netchan[e["net"]].setdefault(e["target"][1], []).append(e["vx"])
        for net, d in portnets.items():
            if self.is_rail(net):
                continue
            ch = self.pick_port_chan(net)
            self.netchan[net][ch].append(self.xl if d == "input" else self.xr)

    def ycoord(self, target, net):
        kind, c = target
        if kind == "rail":
            return self.band_y[c][0]
        return self.track_y[(c, net)]

    def place_jumpers(self):
        """noi cac kenh cua cung net bang doan doc; chon x trong vung giao 2 ray, tranh doan doc khac"""
        changed = False
        new = {}
        self.vregs = []
        # dang ky cac doan doc cua diem ra truoc
        for e in self.exits:
            y1 = self.ycoord(e["target"], e["net"]) if (e["target"][0] == "rail" or (e["target"][1], e["net"]) in self.track_y) else e["pt"][1]
            self.vregs.append((e["vx"], min(e["pt"][1], y1), max(e["pt"][1], y1), e["net"]))
        self.hsegs = []
        for e in self.exits:
            if e["side"] in ("L", "R"):
                self.hsegs.append((min(e["pt"][0], e["vx"]), max(e["pt"][0], e["vx"]), e["pt"][1], e["net"]))
        for e in self.nc_exits:
            self.hsegs.append((e["pt"][0] - 0.2, e["pt"][0] + 0.2, e["pt"][1], e["net"]))
        for net, (pa, pb, r) in self.direct.items():
            self.hsegs.append((min(pa[0], pb[0]), max(pa[0], pb[0]), pa[1], net))
        for net in sorted(self.netchan):
            chans = sorted(self.netchan[net])
            js = []
            for c1, c2 in zip(chans, chans[1:]):
                if (c1, net) not in self.track_y or (c2, net) not in self.track_y:
                    continue
                ya, yb = self.track_y[(c2, net)], self.track_y[(c1, net)]
                xs1 = self.netchan[net][c1]
                xs2 = self.netchan[net][c2]
                want = sorted(xs1 + xs2)
                # uu tien x nam trong ca 2 ray
                lo = max(min(xs1), min(xs2))
                hi = min(max(xs1), max(xs2))
                cand = []
                if lo <= hi:
                    cand.append((lo + hi) / 2)
                cand += [hi + STEP, lo - STEP] + want
                x = self.free_x(cand, ya, yb, net)
                js.append((x, c1, c2))
                self.vregs.append((x, ya, yb, net))
            if js:
                new[net] = js
        if new != self.jumpers:
            changed = True
        self.jumpers = new
        return changed

    def free_x(self, cands, ya, yb, net):
        for base in cands:
            for k in range(0, 200):
                for sgn in (1, -1):
                    x = snap(base + sgn * k * STEP, STEP)
                    if self.x_ok(x, ya, yb, net):
                        return x
        raise RuntimeError("%s: khong tim duoc x cho net %s" % (self.cell, net))

    def x_ok(self, x, ya, yb, net):
        for (vx, y0, y1, n) in self.vregs:
            if n != net and abs(vx - x) < EPS and not (y1 < ya - EPS or y0 > yb + EPS):
                return False
        for (a, b, y, n) in getattr(self, "hsegs", []):
            if n != net and a - EPS <= x <= b + EPS and ya - EPS <= y <= yb + EPS:
                return False
        for r in self.rows:
            for it in r["items"]:
                b = self.inst_box(it)
                if b[0] - 0.0625 <= x <= b[2] + 0.0625 and not (b[3] < ya or b[1] > yb):
                    return False
                for p, n in it.conn.items():
                    pt, sd = self.pin_abs(it, p)
                    if n != net and abs(pt[0] - x) < EPS and ya - EPS <= pt[1] <= yb + EPS:
                        return False
        return True

    # ------------------------------------------------------------------ emit wires
    def emit(self):
        W, L = self.wires, self.labels
        W.clear(); L.clear(); self.noconn = []; self.pinsites = []; self.gndsym = None
        # ray nguon
        railsby = collections.defaultdict(list)
        for i, b in enumerate(self.bands):
            if b[0] == "rail":
                y = self.band_y[i][0]
                xe = [e["vx"] for e in self.exits if e["target"] == ("rail", i)]
                W.append((b[1], [(self.xl - 0.5, y), (max(xe) if xe else self.xl, y)]))
                railsby[b[1]].append(y)
        # nhieu ray cung ten: noi bang doan doc ben trai
        for k, (net, ys) in enumerate(sorted(railsby.items())):
            x = snap(self.xl - 0.75 - 0.25 * k, STEP)
            if len(ys) > 1:
                W.append((net, [(x, max(ys)), (x, min(ys))]))
                for y in ys:
                    if x < self.xl - 0.5 - EPS:
                        W.append((net, [(x, y), (self.xl - 0.5, y)]))
            if net in {p[0] for p in self.ports}:
                self.pinsites.append((net, "inputOutput", (x if len(ys) > 1 else self.xl - 0.5, max(ys))))
            if net == "gnd!":
                self.gndsym = (x if len(ys) > 1 else self.xl - 0.5, max(ys))
        # noi thang
        for net, (pa, pb, r) in self.direct.items():
            W.append((net, [pa, pb]))
        # diem ra
        for e in self.exits:
            y1 = self.ycoord(e["target"], e["net"])
            pt = e["pt"]
            if e["side"] in ("L", "R"):
                W.append((e["net"], [pt, (e["vx"], pt[1]), (e["vx"], y1)]))
            else:
                W.append((e["net"], [pt, (e["vx"], y1)]))
        for e in self.nc_exits:
            pt = e["pt"]
            d = {"L": (-0.125, 0), "R": (0.125, 0), "T": (0, 0.125), "B": (0, -0.125)}[e["side"]]
            q = (snap(pt[0] + d[0]), snap(pt[1] + d[1]))
            W.append((e["net"], [pt, q]))
            self.noconn.append((q, e["side"]))
        # ray trong kenh
        for c, ts in self.tracks.items():
            for net, a, b, k in ts:
                y = self.track_y[(c, net)]
                if b - a > EPS:
                    W.append((net, [(a, y), (b, y)]))
        # jumper
        for net, js in self.jumpers.items():
            for x, c1, c2 in js:
                W.append((net, [(x, self.track_y[(c1, net)]), (x, self.track_y[(c2, net)])]))
        # chan cua cell
        for name, d in self.ports:
            if self.is_rail(name):
                continue
            ch = self.pick_port_chan(name)
            y = self.track_y[(ch, name)]
            self.pinsites.append((name, d, (self.xl if d == "input" else self.xr, y)))
        self.merge_wires()
        # nhan ten net noi bo (tren moi ray ngang, dau trai)
        portnets = {p[0] for p in self.ports}
        for c, ts in self.tracks.items():
            for net, a, b, k in ts:
                if b - a > 0.3 and (net not in portnets or True):
                    y = self.track_y[(c, net)]
                    L.append((net, (snap(a + 0.0625), y)))
        # moi net co ten (khong phai netNN) phai co it nhat 1 nhan de giu ten khi netlist
        have = {n for n, _ in L} | portnets
        best = {}
        for net, pts in W:
            if net in have or re.match(r"^(net\d+|nc_.*)$", net) or net.endswith("!"):
                continue
            for p, q in zip(pts, pts[1:]):
                ln = abs(p[0] - q[0]) + abs(p[1] - q[1])
                hz = abs(p[1] - q[1]) < EPS
                key = (hz, ln)
                if net not in best or key > best[net][0]:
                    best[net] = (key, p, q)
        for net, ((hz, ln), p, q) in best.items():
            if hz:
                L.append((net, (snap(min(p[0], q[0]) + 0.0625), p[1])))
            else:
                L.append((net, (p[0], snap(min(p[1], q[1]) + 0.0625))))

    def merge_wires(self):
        """gop cac doan cung net, cung phuong, chong/cham nhau thanh mot doan (tranh day chong len nhau)"""
        segs = collections.defaultdict(list)
        for net, pts in self.wires:
            for p, q in zip(pts, pts[1:]):
                if abs(p[0] - q[0]) < EPS and abs(p[1] - q[1]) < EPS:
                    continue
                if abs(p[0] - q[0]) < EPS:
                    segs[(net, "v", p[0])].append((min(p[1], q[1]), max(p[1], q[1])))
                else:
                    segs[(net, "h", p[1])].append((min(p[0], q[0]), max(p[0], q[0])))
        endpts = collections.defaultdict(set)
        for net, pts in self.wires:
            for p in (pts[0], pts[-1]):
                endpts[net].add((round(p[0], 6), round(p[1], 6)))
            for p in pts[1:-1]:
                endpts[net].add((round(p[0], 6), round(p[1], 6)))
        out = []
        for (net, k, c), ivs in segs.items():
            ivs.sort()
            cur = list(ivs[0])
            merged = []
            for a, b in ivs[1:]:
                if a <= cur[1] + EPS:
                    cur[1] = max(cur[1], b)
                else:
                    merged.append(cur); cur = [a, b]
            merged.append(cur)
            for a, b in merged:
                cuts = sorted({(p[1] if k == "v" else p[0]) for p in endpts[net]
                               if (abs(p[0] - c) < EPS if k == "v" else abs(p[1] - c) < EPS)
                               and a + EPS < (p[1] if k == "v" else p[0]) < b - EPS})
                xs = [a] + cuts + [b]
                for u, v in zip(xs, xs[1:]):
                    out.append((net, ((c, u), (c, v)) if k == "v" else ((u, c), (v, c))))
        # cat dau day treo (khong cham gi): lap toi khi on dinh
        pins = []
        for r in self.rows:
            for it in r["items"]:
                for p, n in it.conn.items():
                    if n is not None:
                        pins.append((n, self.pin_abs(it, p)[0]))
        for name, d, xy in self.pinsites:
            pins.append((name, xy))
        for (q, sd), e in zip(self.noconn, [None] * len(self.noconn)):
            pass
        ncpts = [q for (q, sd) in self.noconn] + ([self.gndsym] if getattr(self, "gndsym", None) else [])
        for _ in range(10):
            changed = False
            new = []
            for i, (net, (p, q)) in enumerate(out):
                att = []
                for j, (m, (a, b)) in enumerate(out):
                    if j == i or m != net:
                        continue
                    for e in (a, b):
                        if self._on(e, p, q):
                            att.append(e)
                    for e in (p, q):
                        if self._on(e, a, b):
                            att.append(e)
                for (m, e) in pins:
                    if m == net and self._on(e, p, q):
                        att.append(e)
                for e in ncpts:
                    if self._on(e, p, q):
                        att.append(e)
                if not att:
                    changed = True
                    continue
                if abs(p[0] - q[0]) < EPS:
                    ys = [e[1] for e in att]
                    np_, nq = (p[0], min(ys)), (p[0], max(ys))
                else:
                    xs = [e[0] for e in att]
                    np_, nq = (min(xs), p[1]), (max(xs), p[1])
                if abs(np_[0] - nq[0]) < EPS and abs(np_[1] - nq[1]) < EPS:
                    changed = True
                    continue
                if (np_, nq) != (tuple(p), tuple(q)) and (np_, nq) != (tuple(q), tuple(p)):
                    changed = True
                new.append((net, (np_, nq)))
            out = new
            if not changed:
                break
        self.wires[:] = [(n, [p, q]) for (n, (p, q)) in out]
        self.fix_crosses()

    def crosses(self):
        """diem cung net co 4 nhanh (Virtuoso canh bao 'solder dot on cross over')"""
        segs = [(n, ps[0], ps[1]) for n, ps in self.wires]
        res = []
        cand = {(n, (round(p[0], 6), round(p[1], 6))) for n, p, q in segs} | {(n, (round(q[0], 6), round(q[1], 6))) for n, p, q in segs}
        for net, e in cand:
            d = 0
            for n, p, q in segs:
                if n != net or not self._on(e, p, q):
                    continue
                if (abs(e[0] - p[0]) < EPS and abs(e[1] - p[1]) < EPS) or (abs(e[0] - q[0]) < EPS and abs(e[1] - q[1]) < EPS):
                    d += 1
                else:
                    d += 2
            if d >= 4:
                res.append((net, e))
        return res

    def fix_crosses(self):
        for _ in range(20):
            cr = self.crosses()
            if not cr:
                return
            net, e = cr[0]
            done = False
            for i, (n, (p, q)) in enumerate(self.wires):
                if n != net or abs(p[0] - q[0]) > EPS:
                    continue
                if not ((abs(p[0] - e[0]) < EPS) and (abs(p[1] - e[1]) < EPS or abs(q[1] - e[1]) < EPS)):
                    continue
                for dx in (0.125, -0.125, 0.25, -0.25, 0.375, -0.375):
                    np_, nq = (p[0] + dx, p[1]), (q[0] + dx, q[1])
                    old = list(self.wires)
                    self.wires[i] = (n, [np_, nq])
                    try:
                        ok = not self.check() and len(self.crosses()) < len(cr)
                    except Exception:
                        ok = False
                    if ok:
                        done = True
                        break
                    self.wires[:] = old
                if done:
                    break
            if not done:
                done = self._jog_cross(net, e, len(cr))
            if not done:
                return

    def _jog_cross(self, net, e, ncr):
        """khong doi duoc nhanh doc: be mot nhanh thanh hinh bac thang nho de 4 nhanh thanh 2 diem chu T"""
        for i, (n, (p, q)) in enumerate(self.wires):
            if n != net:
                continue
            if abs(p[0] - e[0]) < EPS and abs(p[1] - e[1]) < EPS:
                f = q
            elif abs(q[0] - e[0]) < EPS and abs(q[1] - e[1]) < EPS:
                f = p
            else:
                continue
            vert = abs(f[0] - e[0]) < EPS
            L = abs(f[1] - e[1]) if vert else abs(f[0] - e[0])
            if L < 0.25 + EPS:
                continue
            s = 1 if (f[1] > e[1] if vert else f[0] > e[0]) else -1
            for d in (0.125, -0.125, 0.25, -0.25):
                if vert:
                    a = (e[0], e[1] + s * 0.25); b = (e[0] + d, a[1]); c = (e[0] + d, e[1])
                else:
                    a = (e[0] + s * 0.25, e[1]); b = (a[0], e[1] + d); c = (e[0], e[1] + d)
                old = list(self.wires)
                self.wires[i:i + 1] = [(n, [f, a]), (n, [a, b]), (n, [b, c])]
                try:
                    ok = not self.check() and len(self.crosses()) < ncr
                except Exception:
                    ok = False
                if ok:
                    return True
                self.wires[:] = old
        return False

    @staticmethod
    def _on(pt, p, q):
        if abs(p[0] - q[0]) < EPS:
            return abs(pt[0] - p[0]) < EPS and min(p[1], q[1]) - EPS <= pt[1] <= max(p[1], q[1]) + EPS
        return abs(pt[1] - p[1]) < EPS and min(p[0], q[0]) - EPS <= pt[0] <= max(p[0], q[0]) + EPS

    # ------------------------------------------------------------------ kiem tra hinh hoc
    def check(self):
        segs = []
        for net, pts in self.wires:
            for p, q in zip(pts, pts[1:]):
                if abs(p[0] - q[0]) > EPS and abs(p[1] - q[1]) > EPS:
                    raise RuntimeError("%s: doan cheo %s %s" % (self.cell, p, q))
                if abs(p[0] - q[0]) < EPS and abs(p[1] - q[1]) < EPS:
                    continue
                segs.append((net, p, q))
        pts = []   # (net, point) diem noi: chan instance, chan cell
        for r in self.rows:
            for it in r["items"]:
                for p, n in it.conn.items():
                    if n is not None:
                        pts.append((n, self.pin_abs(it, p)[0]))
        for name, d, xy in self.pinsites:
            pts.append((name, xy))

        def on_seg(pt, p, q):
            if abs(p[0] - q[0]) < EPS:
                return abs(pt[0] - p[0]) < EPS and min(p[1], q[1]) - EPS <= pt[1] <= max(p[1], q[1]) + EPS
            return abs(pt[1] - p[1]) < EPS and min(p[0], q[0]) - EPS <= pt[0] <= max(p[0], q[0]) + EPS

        errs = []
        ends = [(n, p) for (n, p, q) in segs] + [(n, q) for (n, p, q) in segs] + pts
        for (n, p, q) in segs:
            for (m, e) in ends:
                if m != n and on_seg(e, p, q):
                    errs.append("cham: %s %s-%s voi %s tai %s" % (n, p, q, m, e))
            for (m, p2, q2) in segs:
                if m != n:
                    # chong len nhau cung phuong
                    if abs(p[0] - q[0]) < EPS and abs(p2[0] - q2[0]) < EPS and abs(p[0] - p2[0]) < EPS:
                        if not (max(p[1], q[1]) < min(p2[1], q2[1]) - EPS or min(p[1], q[1]) > max(p2[1], q2[1]) + EPS):
                            errs.append("chong doc %s/%s x=%s" % (n, m, p[0]))
                    if abs(p[1] - q[1]) < EPS and abs(p2[1] - q2[1]) < EPS and abs(p[1] - p2[1]) < EPS:
                        if not (max(p[0], q[0]) < min(p2[0], q2[0]) - EPS or min(p[0], q[0]) > max(p2[0], q2[0]) + EPS):
                            errs.append("chong ngang %s/%s y=%s" % (n, m, p[1]))
        # lien thong tung net
        for net in set(n for n, _, _ in segs) | set(n for n, _ in pts):
            nodes = [("s", i) for i, s in enumerate(segs) if s[0] == net] + [("p", i) for i, s in enumerate(pts) if s[0] == net]
            par = {k: k for k in nodes}

            def f(a):
                while par[a] != a:
                    par[a] = par[par[a]]
                    a = par[a]
                return a

            def geo(k):
                if k[0] == "s":
                    _, p, q = segs[k[1]]
                    return ("s", p, q)
                return ("p", pts[k[1]][1])
            for i, a in enumerate(nodes):
                for b in nodes[i + 1:]:
                    ga, gb = geo(a), geo(b)
                    hit = False
                    if ga[0] == "s" and gb[0] == "s":
                        hit = any(on_seg(e, ga[1], ga[2]) for e in (gb[1], gb[2])) or any(on_seg(e, gb[1], gb[2]) for e in (ga[1], ga[2]))
                    elif ga[0] == "s":
                        hit = on_seg(gb[1], ga[1], ga[2])
                    elif gb[0] == "s":
                        hit = on_seg(ga[1], gb[1], gb[2])
                    else:
                        hit = abs(ga[1][0] - gb[1][0]) < EPS and abs(ga[1][1] - gb[1][1]) < EPS
                    if hit:
                        par[f(a)] = f(b)
            roots = {f(k) for k in nodes}
            if len(roots) > 1:
                errs.append("net %s roi thanh %d phan" % (net, len(roots)))
        return errs
