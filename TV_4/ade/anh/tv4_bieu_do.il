;; tv4_bieu_do.il - ve so lieu quet (f_max, PVT, suon clock) tu CSV (ade/so_lieu) thanh do thi ViVA de chup anh minh chung
tv4aSo = "/home/buet/pjck_tv4/gh10/ade/so_lieu/"
procedure(tv4aDoc(file)   ;; -> danh sach dong, moi dong la list chuoi
  let((p l rows)
    p = infile(strcat(tv4aSo file)) gets(l p)
    while(gets(l p) rows = cons(parseString(l ",\n") rows))
    close(p) reverse(rows)))
procedure(tv4aCot(r n) nth(case(n ("nhan" 0) ("cell" 1) ("corner" 2) ("T" 3) ("VDD" 4) ("temp" 5) ("trf" 6) ("kq" 7) ("dung" 8) ("tre" 10) ("P" 11)) r))
;; nhom cac dong theo ham khoa, moi nhom -> song (x, y) sap theo x
procedure(tv4aSong(rows kfn xc yc)
  let((tb ks out pts xv yv)
    tb = makeTable("g" nil) ks = nil
    foreach(r rows
      when(atof(tv4aCot(r "tre")) > -1.0
        let((k) k = funcall(kfn r) unless(tb[k] ks = append1(ks k)) tb[k] = cons(list(atof(tv4aCot(r xc)) atof(tv4aCot(r yc))) tb[k]))))
    foreach(k ks
      pts = sort(tb[k] lambda((a b) car(a) < car(b)))
      xv = drCreateVec('double length(pts)) yv = drCreateVec('double length(pts))
      foreach(p pts drAddElem(xv car(p)) drAddElem(yv cadr(p)))
      out = append1(out list(k drCreateWaveform(xv yv))))
    out))
procedure(tv4aVe(songs xlab ylab title @key (strip nil))
  let((w s)
    foreach(x awvGetWindowList() errset(hiCloseWindow(x)))
    w = awvCreatePlotWindow()
    when(strip awvSetDisplayMode(w "strip"))
    tv4aWs = mapcar('cadr songs)
    s = sprintf(nil "plot(%s ?expr list(%s))"
          buildString(mapcar(lambda((i) sprintf(nil "nth(%d tv4aWs)" i)) tv4aRange(length(songs))) " ")
          buildString(mapcar(lambda((x) sprintf(nil "\"%s\"" car(x))) songs) " "))
    evalstring(s)
    errset(awvSetXAxisLabel(w xlab)) errset(awvSetYAxisLabel(w ylab)) errset(awvDisplayTitle(w title))
    hiRaiseWindow(w) w))
procedure(tv4aRange(n) let((l) for(i 0 n - 1 l = append1(l i)) l))
procedure(tv4aChon(rows f) setof(r rows funcall(f r)))
