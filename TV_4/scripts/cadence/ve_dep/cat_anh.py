"""cat_anh.py - cat anh xuat tu Virtuoso vua noi dung (giu nen den). Dung: python3 cat_anh.py <thu_muc_vao> <thu_muc_ra>"""
import os, sys
import numpy as np
from PIL import Image
src, dst = sys.argv[1], sys.argv[2]
os.makedirs(dst, exist_ok=True)
for f in sorted(os.listdir(src)):
    if not f.endswith(".png"):
        continue
    im = Image.open(os.path.join(src, f)).convert("RGB"); a = np.asarray(im)
    ys, xs = np.where(a.sum(2) > 0); p = 40
    im.crop((max(xs.min() - p, 0), max(ys.min() - p, 0), min(xs.max() + p, a.shape[1]), min(ys.max() + p, a.shape[0]))).save(os.path.join(dst, f))
