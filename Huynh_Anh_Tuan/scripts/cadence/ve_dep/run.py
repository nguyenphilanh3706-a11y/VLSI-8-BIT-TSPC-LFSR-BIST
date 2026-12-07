import os as _os, sys as _sys
if _os.environ.get("PYTHONHASHSEED") != "0":   # thu tu set/dict on dinh -> ket qua giong nhau moi lan chay
    _os.environ["PYTHONHASHSEED"] = "0"
    _os.execv(_sys.executable, [_sys.executable] + _sys.argv)

import sys, traceback
sys.path.insert(0, '.')
import cells, symdef, preview
import os
os.makedirs("prev", exist_ok=True)
syms = cells.mk_syms()
SD = symdef.all_symbols()
for n, d in SD.items():
    preview.render_symbol(n, d, "prev/sym_%s.png" % n)
L = cells.all_layouts(syms)
L.update(cells.tb_layouts(syms))
want = sys.argv[1:] or list(L)
for n in want:
    lay = L[n]
    try:
        lay.build()
        errs = lay.check()
        print(n, "loi:", len(errs)); [print("   ", e) for e in errs[:8]]
        preview.render_layout(lay, "prev/sch_%s.png" % n, SD)
    except Exception as e:
        print(n, "EXC", e); traceback.print_exc()
