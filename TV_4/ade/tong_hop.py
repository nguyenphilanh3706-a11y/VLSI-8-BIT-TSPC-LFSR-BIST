#!/usr/bin/env python3
"""tong_hop.py - gom so lieu ADE L / OCEAN (ade/so_lieu/*.csv) thanh bang Markdown (ade/so_lieu/TONG_HOP.md).
   python3 ade/tong_hop.py [thu_muc_csv]
Diem hong (Spectre khong chay, tre = -1e12) duoc liet ke rieng de chay lai."""
import csv, os, sys, collections
D = sys.argv[1] if len(sys.argv) > 1 else os.path.join(os.path.dirname(os.path.abspath(__file__)), "so_lieu")
rows, bad = [], []
for f in sorted(os.listdir(D)):
    if not f.endswith(".csv") or f.startswith("thu"):
        continue
    for r in csv.DictReader(open(os.path.join(D, f))):
        if r["nhan"] == "nhan":
            continue
        r["file"] = f
        (bad if float(r["tre_max_ps"]) < -1 else rows).append(r)
# diem chay lai sau cung de len diem cu
key = lambda r: (r["file"], r["nhan"], r["corner"], r["T_ps"], r["VDD"], r["temp_C"], r["trf_ps"])
last = collections.OrderedDict((key(r), r) for r in rows)
rows = list(last.values())
bad = [b for b in bad if key(b) not in last]
out = []
def f1(x): return x.replace(".", ",")
def table(title, sel, cols):
    out.append("\n### " + title + "\n")
    out.append("| " + " | ".join(c[0] for c in cols) + " |")
    out.append("|" + "---|" * len(cols))
    for r in sel:
        out.append("| " + " | ".join(f1(str(c[1](r))) for c in cols) + " |")
C500 = [("Mạch", lambda r: r["nhan"]), ("Corner", lambda r: r["corner"]), ("Kết quả", lambda r: "%s %s/%s" % (r["ket_qua"], r["dung"], r["tong"])),
        ("Trễ max (ps)", lambda r: r["tre_max_ps"]), ("P_DUT (µW)", lambda r: r["P_DUT_uW"]), ("P_clk (µW)", lambda r: r["P_clk_uW"]),
        ("P_tải (µW)", lambda r: r["P_tai_uW"]), ("E_DUT (pJ)", lambda r: r["E_DUT_pJ"])]
for f, t in (("a_500MHz_truoc_layout.csv", "Trước layout, 500 MHz"), ("a2_so_sanh_cfsr.csv", "So sánh khối hồi tiếp CFSR (thanh ghi TSPC), 500 MHz"),
             ("b_500MHz_sau_layout.csv", "Sau layout (av_extracted), 500 MHz")):
    sel = sorted([r for r in rows if r["file"] == f], key=lambda r: (r["nhan"], "NSF".index(r["corner"][0])))
    if sel:
        table(t, sel, C500)
# f_max
fm = collections.OrderedDict()
for r in rows:
    if r["file"].startswith(("c_", "d_")):
        fm.setdefault((r["nhan"], r["corner"]), []).append(r)
out.append("\n### f_max (quét chu kỳ, 301 vector; f_max = chu kỳ nhỏ nhất mà mọi chu kỳ lớn hơn đều PASS)\n")
out.append("| Mạch | Corner | Chu kỳ (ps) | f_max (MHz) | Các điểm (ps: đúng/301) |")
out.append("|---|---|---|---|---|")
for (lab, c), rs in fm.items():
    rs = sorted(rs, key=lambda r: -float(r["T_ps"]))
    best = None
    for r in rs:
        if r["ket_qua"] == "PASS":
            best = r
        else:
            break
    pts = ", ".join("%g:%s" % (float(r["T_ps"]), r["dung"]) for r in rs)
    out.append("| %s | %s | %s | %s | %s |" % (lab, c, f1("%g" % float(best["T_ps"])) if best else "?",
               f1("%.0f" % (1e6 / float(best["T_ps"]))) if best else "?", pts))
CP = [("Mạch", lambda r: r["nhan"]), ("Corner", lambda r: r["corner"]), ("VDD (V)", lambda r: r["VDD"]), ("T (°C)", lambda r: r["temp_C"]),
      ("Kết quả", lambda r: "%s %s/%s" % (r["ket_qua"], r["dung"], r["tong"])), ("Trễ max (ps)", lambda r: r["tre_max_ps"]),
      ("P_DUT (µW)", lambda r: r["P_DUT_uW"]), ("P_clk (µW)", lambda r: r["P_clk_uW"])]
sel = [r for r in rows if r["file"].startswith("e_")]
if sel:
    table("PVT, 500 MHz", sel, CP)
CS = [("Mạch", lambda r: r["nhan"]), ("Sườn clock trf (ps)", lambda r: r["trf_ps"]), ("Kết quả", lambda r: "%s %s/%s" % (r["ket_qua"], r["dung"], r["tong"])),
      ("Trễ max (ps)", lambda r: r["tre_max_ps"]), ("P_DUT (µW)", lambda r: r["P_DUT_uW"])]
sel = [r for r in rows if r["file"].startswith("f_")]
if sel:
    table("Độ dốc sườn clock (CLK nối thẳng nguồn), NN, 500 MHz", sel, CS)
if bad:
    out.append("\n### Điểm hỏng cần chạy lại\n")
    for b in bad:
        out.append("- %s %s %s T=%s VDD=%s %s°C trf=%s" % (b["file"], b["nhan"], b["corner"], b["T_ps"], b["VDD"], b["temp_C"], b["trf_ps"]))
open(os.path.join(D, "TONG_HOP.md"), "w").write("# Tổng hợp số liệu ADE L (TV4)\n" + "\n".join(out) + "\n")
print("\n".join(out))
