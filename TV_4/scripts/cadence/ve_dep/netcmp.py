"""netcmp.py - so ket noi netlist xuat tu schematic Virtuoso voi netlist Spectre goc (bat bien theo ten net noi bo/ten instance)"""
import re, sys, os, glob, collections, hashlib


def parse(path, top=None):
    txt = open(path).read()
    txt = re.sub(r"\\\n", " ", txt)
    subs, cur, toplines = {}, None, []
    for raw in txt.split("\n"):
        s = re.sub(r"//.*$", "", raw).strip()
        if not s or s.startswith(("simulator", "include", "global", "parameters")):
            continue
        if s.startswith("subckt "):
            t = s.split()
            cur = dict(name=t[1], pins=t[2:], inst=[])
            continue
        if s.startswith("ends"):
            subs[cur["name"]] = cur
            cur = None
            continue
        m = re.match(r"(\S+)\s*\(([^)]*)\)\s*(\S+)\s*(.*)$", s)
        if m:
            n, nodes, master, params = m.groups()
            kv = {}
            for k, v in re.findall(r"(\w+)=\(?([^\s)]+)\)?", params):
                kv[k] = v
            (cur["inst"] if cur is not None else toplines).append((n, nodes.split(), master, kv))
    if top:
        subs[top] = dict(name=top, pins=None, inst=toplines)
    return subs


def val(v):
    m = re.match(r"([\d.eE+-]+)([unpfm]?)$", v)
    if not m:
        return v
    x = float(m.group(1)) * {"": 1, "u": 1e-6, "n": 1e-9, "p": 1e-12, "f": 1e-15, "m": 1e-3}[m.group(2)]
    return "%.4g" % x


def canon(sub, lib):
    """WL hash cua do thi: thiet bi (loai + w/l) - net; chan cell giu ten"""
    pins = set(sub["pins"] or [])
    devs = []
    for (n, nodes, master, kv) in sub["inst"]:
        if master in ("gpdk090_nmos1v", "gpdk090_pmos1v", "nmos1v", "pmos1v"):
            typ = ("nmos" if "nmos" in master else "pmos", val(kv.get("w", "?")), val(kv.get("l", "?")))
            d, g, s, b = nodes
            devs.append((typ, [("DS", d), ("G", g), ("DS", s), ("B", b)]))
        else:
            if master not in lib:
                raise KeyError("thieu dinh nghia %s" % master)
            pn = lib[master]["pins"]
            devs.append((("sub", master), list(zip(pn, nodes))))
    nets = set(x for _, tl in devs for _, x in tl)
    col = {x: ("PORT", x) if x in pins or x in ("VDD", "GND") else ("NET",) for x in nets}
    dcol = [str(t) for t, _ in devs]
    for it in range(6):
        nd = []
        for (t, tl), c in zip(devs, dcol):
            nd.append(hashlib.md5((c + "|" + "|".join(sorted(k + ":" + str(col[x]) for k, x in tl))).encode()).hexdigest())
        ncol = {}
        nbr = collections.defaultdict(list)
        for (t, tl), c in zip(devs, nd):
            for k, x in tl:
                nbr[x].append(k + ":" + c)
        for x in nets:
            ncol[x] = hashlib.md5((str(col[x]) + "|" + "|".join(sorted(nbr[x]))).encode()).hexdigest()
        col, dcol = ncol, nd
    return sorted(dcol), {x: col[x] for x in nets if x in pins or x in ("VDD", "GND")}


def main(vdir, refdir):
    ref = {}
    for f in glob.glob(os.path.join(refdir, "**/*.scs"), recursive=True):
        if "/tb" in f or "rcx" in f or "/layout/" in f or "cells_asad" in f:
            continue
        try:
            ref.update(parse(f))
        except Exception as e:
            pass
    ok = True
    for f in sorted(glob.glob(os.path.join(vdir, "*.scs"))):
        top = os.path.basename(f)[:-4]
        v = parse(f, top=top)
        v[top]["pins"] = ref[top]["pins"]
        for name, sub in v.items():
            if name not in ref:
                print("  ?? %s khong co trong netlist goc" % name)
                continue
            a = canon(sub, v)
            b = canon(ref[name], ref)
            same = a[0] == b[0] and a[1] == b[1]
            if not same:
                ok = False
            print("%-22s %-22s %s (%d thiet bi)" % (top, name, "KHOP" if same else "KHAC", len(sub["inst"])))
    print("TAT CA KHOP" if ok else "CO CHO KHAC")


if __name__ == "__main__":
    main(sys.argv[1], sys.argv[2])
