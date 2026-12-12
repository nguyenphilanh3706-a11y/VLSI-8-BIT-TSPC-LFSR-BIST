#!/usr/bin/env python3
"""gen_exp.py - sinh bang gia tri mong doi ade/exp/*.exp cho cac cot Outputs cua ADE L (TV4) tu golden model MATLAB.
Gia tri doc tu golden_model/out/*.csv (chay golden_model/lfsr_golden_tv4.m truoc).
    python3 ade/gen_exp.py
Ket qua: ade/exp/lfsr.exp, cfsr.exp, lt_lp0.exp, lt_lp1.exp (301 vector, k = 0..300).
Dinh dang: T, MARGIN (lay mau tai (k+1)T - MARGIN), STRICT 1, OUT <ngo ra>, V k do_tre bit ; mo ta.
"""
import os, sys
HERE = os.path.dirname(os.path.abspath(__file__))
GOLD = os.path.join(os.path.dirname(HERE), "golden_model", "out")
OUT = os.path.join(HERE, "exp")
N = 301
QN = ["Q%d" % i for i in range(8)]
VN = ["V%d" % i for i in range(8)]


def read_hex(fname, col):
    p = os.path.join(GOLD, fname)
    if not os.path.isfile(p):
        sys.exit("Thieu %s - chay golden_model/lfsr_golden_tv4.m trong MATLAB truoc." % p)
    rows = [l.strip().split(",") for l in open(p) if l.strip()][1:]
    return [int(r[col], 16) for r in rows]


def extend(seq, period, n):
    return [seq[k % period] for k in range(n)]


def bits(x):
    return "".join(str((x >> i) & 1) for i in range(8))     # thu tu bit 0..7


def write_exp(name, tb, outs, vecs, note, tclk=2e-9):
    with open(os.path.join(OUT, name + ".exp"), "w") as f:
        f.write("# %s: gia tri mong doi (sinh tu golden model MATLAB, golden_model/out). %s\n" % (tb, note))
        f.write("T %.6g\nMARGIN %.6g\nSTRICT 1\nOUT %s\n" % (tclk, 0.05 * tclk, " ".join(outs)))
        for k, (w, d) in enumerate(vecs):
            f.write("V %d %d %s ; %s\n" % (k, 0 if k == 0 else 1, w, d))


if __name__ == "__main__":
    os.makedirs(OUT, exist_ok=True)
    lfsr = extend(read_hex("golden_lfsr_300.csv", 1), 255, N)
    cfsr = extend(read_hex("golden_cfsr_256.csv", 1), 256, N)     # CFSR tu 0x00
    lt = extend(read_hex("golden_lt_rtpg_k2.csv", 2), 255, N)      # V khi LP = 1, k = 2
    write_exp("lfsr", "tb_TSPC_LFSR", QN, [(bits(s), "k=%d Q=%02X" % (k, s)) for k, s in enumerate(lfsr)], "LFSR, 301 vector")
    write_exp("cfsr", "tb_TSPC_CFSR", QN, [(bits(s), "k=%d Q=%02X" % (k, s)) for k, s in enumerate(cfsr)], "CFSR, 301 vector")
    for lp, out in ((0, lfsr), (1, lt)):
        vecs = [(bits(q) + bits(v), "k=%d Q=%02X V=%02X" % (k, q, v)) for k, (q, v) in enumerate(zip(lfsr, out))]
        write_exp("lt_lp%d" % lp, "tb_LT_RTPG_LP%d" % lp, QN + VN, vecs, "LT-RTPG k=2, LP=%d" % lp)
    print("Da ghi", OUT)
