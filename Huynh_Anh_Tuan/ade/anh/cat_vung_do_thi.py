#!/usr/bin/env python3
"""cat_vung_do_thi.py - cat anh ViVA chup toan man hinh (1440 x 875, cua so phong to) chi giu vung do thi
(cot ten tin hieu, dang song, truc), bo thanh tieu de, menu, toolbar, panel Browser.
    python3 ade/anh/cat_vung_do_thi.py <thu_muc_anh_goc> <thu_muc_ra>
viva_*.png: cua so ViVA mo ket qua ADE L (khong co panel Browser); bd_*.png: do thi quet ve tu CSV (co panel Browser)."""
import glob, os, sys
from PIL import Image
VUNG = {"viva_": (8, 186, 1432, 824), "bd_": (8, 186, 1432, 824)}   # tu 12/2026 ViVA khong mo panel Browser nen bd_ cat nhu viva_
src, dst = sys.argv[1], sys.argv[2]
os.makedirs(dst, exist_ok=True)
for tien_to, hop in VUNG.items():
    for f in sorted(glob.glob(os.path.join(src, tien_to + "*.png"))):
        im = Image.open(f).convert("RGB")
        if sum(im.getpixel((100, 400))) > 600:   # cua so ViVA dang mo panel Browser ben trai: cat nhu do thi bd_
            hop = VUNG["bd_"]
        im.crop(hop).save(os.path.join(dst, os.path.basename(f)))
        print(os.path.basename(f))
