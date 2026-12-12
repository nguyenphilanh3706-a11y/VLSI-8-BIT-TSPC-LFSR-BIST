;; dt_anh.il - chup anh minh chung do tre chuan nhom (TV4, 12/12/2026)
;; Mo phien ADE (schematic tb_DO_TRE_*, NN, 27 C), Outputs la cac bieu thuc Calculator delay() trong out/dotre2/outs.il,
;; chay, roi xep cua so ADE / ViVA de chup. Can tv4_ade.il (tv4aAde) va tv4_anh.il (tv4aAdeWin, tv4aShot3) da load.
unless(boundp('dtS) dtS = nil)
procedure(dtOutsOf(key)   ;; doc cac dong (ten bieu_thuc t) sau dong ";; key" trong outs.il
  let((p ln on l r)
    p = infile("/mnt/hgfs/cadence-work/out/dotre2/outs.il") on = nil l = nil
    while(gets(ln p)
      if(substring(ln 1 2) == ";;"
        then on = (ln == sprintf(nil ";; %s\n" key))
        else when(on r = car(errset(linereadstring(ln))) when(car(r) l = cons(car(r) l)))))
    close(p)
    reverse(l)))
procedure(dtShot1(cell lp save)
  envSetVal("asimenv.startup" "projectDir" 'string "/home/buet/sim_ade_tv4/gui")
  dtS = tv4aAde(cell "NN" list(list("tclk" "2n") list("trf" "50p") list("lp" sprintf(nil "%d" lp)))
                dtOutsOf(sprintf(nil "%s LP%d" cell lp)) ?stop "82.4n" ?save save)
  sevRun(dtS)
  dtS)
procedure(dtDon()   ;; dong cua so spectre.out (log mo phong) de khong che cua so can chup
  foreach(x hiGetWindowList() when(index(hiGetWindowName(x) "spectre.out") || index(hiGetWindowName(x) "/psf/") errset(hiCloseWindow(x)))))
procedure(dtShot2(cell)   ;; cua so ADE moi nhat cua testbench cell, phong to
  let((w) dtDon()
    foreach(x hiGetWindowList()
      when(index(hiGetWindowName(x) "Analog Design Environment") && index(hiGetWindowName(x) strcat(cell " schematic")) w = x))
    hiResizeWindow(w list(0:28 1440:900)) hiRaiseWindow(w) w))
procedure(dtDonViva()   ;; dong spectre.out va moi cua so ViVA cu (goi rieng, truoc dtViva)
  dtDon()
  foreach(x hiGetWindowList()
    when(index(hiGetWindowName(x) "Visualization & Analysis") || index(hiGetWindowName(x) "Waveform Window") errset(hiCloseWindow(x))))
  t)
procedure(dtViva(cell sigs t0 t1)   ;; cua so ViVA moi, che do strip, ket qua phien ADE vua chay
  openResults(sprintf(nil "/home/buet/sim_ade_tv4/gui/%s/spectre/schematic/psf" cell)) selectResult('tran)
  dtW = awvCreatePlotWindow()
  awvSetDisplayMode(dtW "strip")
  evalstring(sprintf(nil "plot(%s)" buildString(mapcar(lambda((n) sprintf(nil "v(\"/%s\")" n)) sigs) " ")))
  awvSetXLimit(dtW list(float(t0) float(t1)))
  hiResizeWindow(dtW list(0:28 1440:900)) hiRaiseWindow(dtW) dtW)
procedure(dtZoom(t0 t1)   ;; phong to cung cua so ViVA
  awvSetXLimit(dtW list(float(t0) float(t1))) hiRaiseWindow(dtW) dtW)
procedure(dtBang(file)
  let((w) w = view(file)
    errset(hiResizeWindow(w list(0:28 1440:900))) errset(hiRaiseWindow(w)) w))
