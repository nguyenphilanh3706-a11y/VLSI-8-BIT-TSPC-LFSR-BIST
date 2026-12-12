; Do t_pcq cho Monte Carlo ADE XL: canh CLK len (0,6 V) toi lan Q cat 0,6 V gan nhat sau no, lay lon nhat
procedure(tv2McX(w dir)
  let((c xv l)
    c = cross(w 0.6 1 dir t "time")
    when(c && !numberp(c)
      xv = drGetWaveformXVec(c)
      for(i 0 drVectorLength(xv) - 1 l = cons(drGetElem(xv i) l)))
    when(numberp(c) l = list(c))
    sort(l 'lessp)))
procedure(tv2McPcq(clk q dir)
  let((tc worst t0)
    tc = tv2McX(clk "rising") worst = -1.0
    foreach(tq tv2McX(q dir)
      t0 = nil
      foreach(ti tc when(ti < tq t0 = ti))
      when(t0 && tq - t0 > worst worst = tq - t0))
    worst))
