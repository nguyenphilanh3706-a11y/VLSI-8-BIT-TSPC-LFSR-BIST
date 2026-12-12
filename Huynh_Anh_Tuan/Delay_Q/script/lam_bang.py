# lam_bang.py - tao bang_tre.txt (bang tung bit + tom tat t_pcq/t_ccq) tu tre.csv cua do_tre_ade.il. Chay trong thu muc chua tre.csv.
import csv,collections
R=list(csv.DictReader(open('tre.csv')))
f=lambda x:float(x)
o=[]
o.append("DO TRE THEO CHUAN NHOM - TV4 (Huynh Anh Tuan) - cap nhat 12/12/2026")
o.append("VDD = 1.2 V, xung CLK tr = tf = 50 ps, tai C_L = 10 fF moi ngo ra, moc 50 % (0.6 V), 27 C, T = 2 ns, 40 canh clock")
o.append("Testbench schematic tb_DO_TRE_LFSR, tb_DO_TRE_CFSR, tb_DO_TRE_LT (thu vien tv4), corner NN / SS / FF")
o.append("LH: CLK len -> ra len ; HL: CLK len -> ra xuong ; tb = trung binh, max, min tren moi canh (ps)")
def sec(title,tb,lp,path,cor):
    o.append(""); o.append(title)
    o.append("Bit | LH tb   max   min | HL tb   max   min | t_pd=(LH+HL)/2")
    for r in R:
        if r['tb']==tb and r['lp']==str(lp) and r['duong']==path and r['corner']==cor:
            o.append("%-3s | %5.1f %5.1f %5.1f | %5.1f %5.1f %5.1f | %6.1f"%((path[-1]+r['bit']),f(r['LH_tb']),f(r['LH_max']),f(r['LH_min']),f(r['HL_tb']),f(r['HL_max']),f(r['HL_min']),(f(r['LH_tb'])+f(r['HL_tb']))/2))
S={}
for r in R:
    k=(r['tb'],r['lp'],r['duong'],r['corner'])
    a=S.setdefault(k,[0,1e9])
    a[0]=max(a[0],f(r['LH_max']),f(r['HL_max'])); a[1]=min(a[1],f(r['LH_min']),f(r['HL_min']))
for cor in ("NN","SS","FF"):
    sec("BANG %s-1. LFSR 8 bit (TSPC_LFSR_8bit): CLK -> Q"%cor,"tb_DO_TRE_LFSR",0,"CLK->Q",cor)
    sec("BANG %s-2. CFSR 8 bit (TSPC_CFSR_8bit = V34 + TSPC_DFF_R_OPT): CLK -> Q"%cor,"tb_DO_TRE_CFSR",0,"CLK->Q",cor)
    sec("BANG %s-3. LT-RTPG LP = 1: CLK -> V"%cor,"tb_DO_TRE_LT",1,"CLK->V",cor)
    sec("BANG %s-4. LT-RTPG LP = 0: CLK -> V (gom ca LFSR)"%cor,"tb_DO_TRE_LT",0,"CLK->V",cor)
    sec("BANG %s-5. LT-RTPG LP = 0: Q -> V (qua MUX)"%cor,"tb_DO_TRE_LT",0,"Q->V",cor)
o.append(""); o.append("TOM TAT: t_pcq = max, t_ccq = min (ps)")
o.append("Duong                          |   NN max/min  |   SS max/min  |   FF max/min")
for nm,k in [("LFSR CLK->Q",("tb_DO_TRE_LFSR","0","CLK->Q")),("CFSR CLK->Q",("tb_DO_TRE_CFSR","0","CLK->Q")),("LT LP=1 CLK->V",("tb_DO_TRE_LT","1","CLK->V")),("LT LP=0 CLK->V",("tb_DO_TRE_LT","0","CLK->V")),("LT LP=0 Q->V (MUX)",("tb_DO_TRE_LT","0","Q->V"))]:
    o.append("%-30s | "%nm+" | ".join("%6.1f / %5.1f"%tuple(S[k+(c,)]) for c in ("NN","SS","FF")))
open('bang_tre.txt','w').write("\n".join(o)+"\n")
print("\n".join(o[-7:]))
