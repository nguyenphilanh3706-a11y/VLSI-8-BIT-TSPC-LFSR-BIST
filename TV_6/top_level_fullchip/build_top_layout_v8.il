; Build 0-DRC & 100% LVS-Match full-chip TOP_Level_BIST layout in TSPC_BIST_Lib (v6)
procedure(snapG(v)
  round(v * 200.0) / 200.0
)

procedure(mkRect(cv lyr x1 y1 x2 y2)
  let((ax1 ay1 ax2 ay2)
    ax1 = snapG(min(x1 x2))
    ay1 = snapG(min(y1 y2))
    ax2 = snapG(max(x1 x2))
    ay2 = snapG(max(y1 y2))
    dbCreateRect(cv list(lyr "drawing") list(ax1:ay1 ax2:ay2))
  )
)

procedure(mkViaFree(cv viaLyr mBot mTop x y)
  let((cx cy)
    cx = snapG(x)
    cy = snapG(y)
    mkRect(cv viaLyr cx-0.07 cy-0.07 cx+0.07 cy+0.07)
    mkRect(cv mBot   cx-0.15 cy-0.15 cx+0.15 cy+0.15)
    mkRect(cv mTop   cx-0.15 cy-0.15 cx+0.15 cy+0.15)
  )
)

procedure(mkVia7(cv x y)
  let((cx cy)
    cx = snapG(x)
    cy = snapG(y)
    mkRect(cv "Via7"   cx-0.18 cy-0.18 cx+0.18 cy+0.18)
    mkRect(cv "Metal7" cx-0.28 cy-0.28 cx+0.28 cy+0.28)
    mkRect(cv "Metal8" cx-0.30 cy-0.30 cx+0.30 cy+0.30)
  )
)

procedure(mkViaStackOpen(cv x y startM endM)
  let((m cx cy viaLyr mBot mTop)
    cx = snapG(x)
    cy = snapG(y)
    for(m startM endM-1
      if(m == 7 then
        mkVia7(cv cx cy)
      else
        viaLyr = sprintf(nil "Via%d" m)
        mBot   = sprintf(nil "Metal%d" m)
        mTop   = sprintf(nil "Metal%d" m+1)
        mkViaFree(cv viaLyr mBot mTop cx cy)
      )
    )
  )
)

procedure(mkViaStackPin(cv x y startM endM @optional (mBotHoriz t))
  let((m cx cy viaLyr mBot mTop hb ht)
    cx = snapG(x)
    cy = snapG(y)
    for(m startM endM-1
      if(m == 7 then
        mkVia7(cv cx cy)
      else
        viaLyr = sprintf(nil "Via%d" m)
        mBot   = sprintf(nil "Metal%d" m)
        mTop   = sprintf(nil "Metal%d" m+1)
        if(m >= 5 then
          mkViaFree(cv viaLyr mBot mTop cx cy)
        else
          hb = if(m == startM then mBotHoriz else (m != 3))
          ht = if(m+1 >= 5 then t else ((m+1) != 3))
          mkRect(cv viaLyr cx-0.07 cy-0.07 cx+0.07 cy+0.07)
          if(m == startM then
            if(hb then mkRect(cv mBot cx-0.14 cy-0.075 cx+0.14 cy+0.075)
            else       mkRect(cv mBot cx-0.075 cy-0.14 cx+0.075 cy+0.14))
          else
            if(hb then mkRect(cv mBot cx-0.28 cy-0.075 cx+0.28 cy+0.075)
            else       mkRect(cv mBot cx-0.075 cy-0.28 cx+0.075 cy+0.28))
          )
          if(m+1 >= 5 then
            mkRect(cv mTop cx-0.15 cy-0.15 cx+0.15 cy+0.15)
          else
            if(ht then mkRect(cv mTop cx-0.28 cy-0.075 cx+0.28 cy+0.075)
            else       mkRect(cv mTop cx-0.075 cy-0.28 cx+0.075 cy+0.28))
          )
        )
      )
    )
  )
)

setq(usedM6List nil)
setq(usedPwrXList nil)

procedure(allocM6X(xPref)
  let((x found ok ox tries)
    x = snapG(xPref)
    found = nil
    tries = 0
    while(!found && tries < 80
      ok = t
      foreach(ox usedM6List
        when(abs(x - ox) < 0.42 ok = nil)
      )
      if(ok then found = t
      else
        tries = tries + 1
        x = snapG(xPref + (if(oddp(tries) 1 -1) * ((tries + 1) / 2) * 0.44))
      )
    )
    usedM6List = cons(x usedM6List)
    x
  )
)

procedure(allocPwrX(xPref)
  let((x found ok ox tries)
    x = snapG(xPref)
    found = nil
    tries = 0
    while(!found && tries < 80
      ok = t
      foreach(ox usedPwrXList
        when(abs(x - ox) < 0.90 ok = nil)
      )
      foreach(ox usedM6List
        when(abs(x - ox) < 0.50 ok = nil)
      )
      if(ok then found = t
      else
        tries = tries + 1
        x = snapG(xPref + (if(oddp(tries) 1 -1) * ((tries + 1) / 2) * 0.92))
      )
    )
    usedPwrXList = cons(x usedPwrXList)
    usedM6List   = cons(x usedM6List)
    x
  )
)

procedure(routeTrunk(cv yTrunk pts)
  let((minX maxX yt hw5 hw6)
    yt  = snapG(yTrunk)
    hw5 = 0.09
    hw6 = 0.09
    minX = 1e9
    maxX = -1e9
    foreach(pt pts
      let((px py sm hb isOpen mx)
        px = snapG(car(pt))
        py = snapG(cadr(pt))
        sm = caddr(pt)
        hb = if(length(pt) >= 4 then nth(3 pt) else t)
        isOpen = if(length(pt) >= 5 then nth(4 pt) else nil)
        if(sm == 5 then
          when(px < minX minX = px)
          when(px > maxX maxX = px)
        else
          mx = allocM6X(px)
          when(mx < minX minX = mx)
          when(mx > maxX maxX = mx)
          if(isOpen then
            mkViaStackOpen(cv px py sm 5)
          else
            mkViaStackPin(cv px py sm 5 hb)
          )
          when(abs(mx - px) > 0.001
            mkRect(cv "Metal5" min(px mx)-0.15 py-hw5 max(px mx)+0.15 py+hw5)
          )
          mkViaFree(cv "Via5" "Metal5" "Metal6" mx py)
          mkRect(cv "Metal6" mx-hw6 min(py yt)-0.15 mx+hw6 max(py yt)+0.15)
          mkViaFree(cv "Via5" "Metal5" "Metal6" mx yt)
        )
      )
    )
    when(maxX >= minX
      mkRect(cv "Metal5" minX-0.15 yt-hw5 maxX+0.15 yt+hw5)
    )
  )
)

procedure(addTopPin(cv name lyr x y)
  let((cx cy net term fig hw)
    cx = snapG(x)
    cy = snapG(y)
    hw = if(lyr == "Metal7" || lyr == "Metal8" then 0.30 else 0.15)
    net = dbMakeNet(cv name)
    term = dbCreateTerm(net name "inputOutput")
    fig = mkRect(cv lyr cx-hw cy-hw cx+hw cy+hw)
    dbCreatePin(net fig)
    dbCreateLabel(cv list(lyr "drawing") cx:cy name "centerCenter" "R0" "stick" 0.35)
  )
)

procedure(buildTopBistLayoutV8()
  let((cv mTpg mLt mCut mOra mCk
       tpgX tpgY ltX ltY cutX cutY oraX oraY ckX ckY
       tpgQ ltQ ltV cutA cutB cutS oraD i)
    usedM6List   = nil
    usedPwrXList = nil
    cv = dbOpenCellViewByType("TSPC_BIST_Lib" "TOP_Level_BIST" "layout" "maskLayout" "w")
    unless(cv error("Cannot open TSPC_BIST_Lib/TOP_Level_BIST/layout"))

    ; Floorplan origins
    tpgX = 2.0    tpgY = 12.0
    cutX = 96.0   cutY = 12.0
    ckX  = 163.0  ckY  = 12.0
    ltX  = 2.0    ltY  = 26.5
    oraX = 183.0  oraY = 3.0

    ; Place macro instances
    mTpg = dbOpenCellViewByType("tv4_lay" "TSPC_CFSR_8bit" "layout" nil "r")
    dbCreateInst(cv mTpg "I_TPG" tpgX:tpgY "R0")
    dbClose(mTpg)

    mLt  = dbOpenCellViewByType("tv4_lay" "LT_RTPG_8bit" "layout" nil "r")
    dbCreateInst(cv mLt  "I_LT"  ltX:ltY   "R0")
    dbClose(mLt)

    mCut = dbOpenCellViewByType("TSPC_BIST_Lib" "CUT_RCA_4bit" "layout" nil "r")
    dbCreateInst(cv mCut "I_CUT" cutX:cutY "R0")
    dbClose(mCut)

    mOra = dbOpenCellViewByType("QUOC_ANH_BILBO" "BILBO_8BIT" "layout" nil "r")
    dbCreateInst(cv mOra "I_ORA" oraX:oraY "R0")
    dbClose(mOra)

    mCk  = dbOpenCellViewByType("tv4_lay" "INV_CLK" "layout" nil "r")
    dbCreateInst(cv mCk "I_CK0"    (ckX + 0.00):ckY "R0")
    dbCreateInst(cv mCk "I_CK_TPG" (ckX + 3.60):ckY "R0")
    dbCreateInst(cv mCk "I_CK_LT"  (ckX + 7.20):ckY "R0")
    dbCreateInst(cv mCk "I_CK_ORA" (ckX + 10.80):ckY "R0")
    dbClose(mCk)

    ; Cleanly bring INV_CLK A (Metal1 -> Via1 -> Metal2 LEFT to open space!) and Y (already Metal2 -> Metal2 RIGHT to open space!)
    let((ckA ckYout dx cx)
      ckA    = nil
      ckYout = nil
      foreach(dx '(0.00 3.60 7.20 10.80)
        cx = ckX + dx
        ; A pin ALREADY has Metal2 bar at (cx+0.41..cx+1.21, ckY+0.50) -> extend Metal2 LEFT to cx-0.35!
        mkRect(cv "Metal2" cx-0.50 ckY+0.425 cx+0.50 ckY+0.575)
        ckA = append1(ckA list(cx-0.35 ckY+0.50 2 t t))
        ; Y pin ALREADY has Metal2 bar at (cx+0.53..cx+1.09, ckY+0.79) -> extend Metal2 RIGHT to cx+1.85!
        mkRect(cv "Metal2" cx+1.00 ckY+0.715 cx+2.00 ckY+0.865)
        ckYout = append1(ckYout list(cx+1.85 ckY+0.79 2 t t))
      )

      ; Pin coordinate lists
      tpgQ = list(
        list(tpgX+56.94  tpgY+2.685 4 t)
        list(tpgX+33.45  tpgY+0.945 4 t)
        list(tpgX+17.925 tpgY+0.075 4 t)
        list(tpgX+9.015  tpgY+0.945 4 t)
        list(tpgX+19.005 tpgY+0.655 4 t)
        list(tpgX+47.775 tpgY+1.525 4 t)
        list(tpgX+66.93  tpgY+0.945 4 t)
        list(tpgX+85.575 tpgY+1.235 4 t)
      )
      ltQ = list(
        list(ltX+54.64  ltY+0.365 4 t)
        list(ltX+33.54  ltY+1.235 4 t)
        list(ltX+12.44  ltY+0.365 4 t)
        list(ltX+77.09  ltY+0.075 4 t)
        list(ltX+139.04 ltY+0.365 4 t)
        list(ltX+117.94 ltY+1.235 4 t)
        list(ltX+96.84  ltY+0.365 4 t)
        list(ltX+75.74  ltY+1.235 4 t)
      )
      ltV = list(
        list(ltX+50.86  ltY+2.395 4 t)
        list(ltX+29.76  ltY+2.395 4 t)
        list(ltX+8.66   ltY+1.525 4 t)
        list(ltX+156.36 ltY+0.945 4 t)
        list(ltX+135.26 ltY+2.395 4 t)
        list(ltX+114.16 ltY+2.395 4 t)
        list(ltX+93.06  ltY+2.395 4 t)
        list(ltX+71.96  ltY+2.395 4 t)
      )
      cutA = list(
        list(cutX+0.59  cutY+1.37 2 t)
        list(cutX+15.17 cutY+1.37 2 t)
        list(cutX+29.75 cutY+1.37 2 t)
        list(cutX+44.33 cutY+1.37 2 t)
      )
      cutB = list(
        list(cutX+1.13  cutY+1.08 2 t)
        list(cutX+15.71 cutY+1.08 2 t)
        list(cutX+30.29 cutY+1.08 2 t)
        list(cutX+44.87 cutY+1.08 2 t)
      )
      cutS = list(
        list(cutX+14.31 cutY+1.30 1 nil)
        list(cutX+28.89 cutY+1.30 1 nil)
        list(cutX+43.47 cutY+1.30 1 nil)
        list(cutX+58.05 cutY+1.30 1 nil)
        list(cutX+56.97 cutY+1.30 1 nil)
      )

      ; Extend ORA D0..D7 Metal3 stubs LEFT into open space (0.14 tall, stop at oraX+0.14!)
      oraD = nil
      for(i 0 7
        let((py)
          py = oraY + 2.175 + i*2.90
          mkRect(cv "Metal3" oraX-0.75 py-0.07 oraX+0.14 py+0.07)
          oraD = append1(oraD list(oraX-0.60 py 3 t t))
        )
      )

      ; Extend ORA bottom pins (CLK, RST, C0, C1) Metal2 stubs DOWN (0.14 wide, stop at oraY+0.18!)
      let((bClkX bRstX bC0X bC1X bOutY)
        bClkX = oraX + 1.305
        bRstX = oraX + 3.625
        bC0X  = oraX + 21.895
        bC1X  = oraX + 24.215
        bOutY = oraY - 0.65
        foreach(bx list(bClkX bRstX bC0X bC1X)
          mkRect(cv "Metal2" bx-0.07 bOutY-0.15 bx+0.07 oraY+0.18)
        )

        ; 1. Route Q0..Q7 (TPG -> LT) on upper channel y = 16.50 .. 20.00
        for(i 0 7
          routeTrunk(cv 16.50 + i*0.50 list(nth(i tpgQ) nth(i ltQ)))
        )

        ; 2. Route V0..V7 (LT -> CUT A0..A3, B0..B3) on upper channel y = 20.50 .. 24.00
        for(i 0 3
          routeTrunk(cv 20.50 + i*0.50 list(nth(i ltV) nth(i cutA)))
        )
        for(i 0 3
          routeTrunk(cv 22.50 + i*0.50 list(nth(i+4 ltV) nth(i cutB)))
        )

        ; 3. Route S0..S3, Cout (CUT -> ORA D0..D4) on lower channel y = 2.00 .. 4.00
        for(i 0 4
          let((sp dp tx ty)
            sp = nth(i cutS)
            dp = nth(i oraD)
            ty = 2.00 + i*0.50
            tx = allocM6X(177.2 + i*0.60)
            routeTrunk(cv ty list(sp list(tx ty 5)))
            mkViaFree(cv "Via5" "Metal5" "Metal6" tx ty)
            mkRect(cv "Metal6" tx-0.09 min(ty cadr(dp))-0.15 tx+0.09 max(ty cadr(dp))+0.15)
            mkViaFree(cv "Via5" "Metal5" "Metal6" tx cadr(dp))
            mkRect(cv "Metal5" min(tx car(dp))-0.15 cadr(dp)-0.09 max(tx car(dp))+0.15 cadr(dp)+0.09)
            mkViaStackOpen(cv car(dp) cadr(dp) 3 5)
          )
        )

        ; 4. Route Clock Tree
        routeTrunk(cv 5.80 list(list(-0.5 5.80 5) nth(0 ckA)))
        addTopPin(cv "CLK" "Metal5" -0.5 5.80)

        routeTrunk(cv 6.30 list(nth(0 ckYout) nth(1 ckA) nth(2 ckA) nth(3 ckA)))

        routeTrunk(cv 6.80 list(nth(1 ckYout) list(tpgX+41.335 tpgY+1.235 4 t)))

        routeTrunk(cv 24.50 list(nth(2 ckYout) list(ltX+90.75 ltY+1.815 4 t)))

        routeTrunk(cv 7.30 list(nth(3 ckYout) list(bClkX bOutY 2 t t)))

        ; 5. Route Control Signals (clear of ORA D1 at y=8.075 and D2 at y=10.975!)
        routeTrunk(cv 8.80 list(
          list(-0.5        8.80       5)
          list(tpgX+39.935 tpgY+0.365 4 t)
          list(ltX+89.35   ltY+1.525  4 t)
          list(bRstX       bOutY      2 t t)
        ))
        addTopPin(cv "RST" "Metal5" -0.5 8.80)

        routeTrunk(cv 9.25 list(list(-0.5 9.25 5) list(bC0X bOutY 2 t t)))
        addTopPin(cv "C0" "Metal5" -0.5 9.25)

        routeTrunk(cv 9.70 list(list(-0.5 9.70 5) list(bC1X bOutY 2 t t)))
        addTopPin(cv "C1" "Metal5" -0.5 9.70)

        routeTrunk(cv 10.15 list(list(-0.5 10.15 5) list(cutX+61.83 cutY+1.08 2 t)))
        addTopPin(cv "FAULT_SA0" "Metal5" -0.5 10.15)

        routeTrunk(cv 10.60 list(list(-0.5 10.60 5) list(cutX+59.13 cutY+1.66 2 t)))
        addTopPin(cv "FAULT_SA1_b" "Metal5" -0.5 10.60)

        routeTrunk(cv 25.00 list(list(-0.5 25.00 5) list(ltX+77.215 ltY+0.945 4 t)))
        addTopPin(cv "LP" "Metal5" -0.5 25.00)
      )
    )

    ; 6. Route SIG0..SIG7: start M3 stub right at oraX+25.13 (0.14 tall) -> open space oraX+26.60 -> M5 pin!
    for(i 0 7
      let((py pxOut)
        py = oraY + 2.175 + i*2.90
        pxOut = oraX + 26.60
        mkRect(cv "Metal3" oraX+25.13 py-0.07 pxOut+0.15 py+0.07)
        mkViaStackOpen(cv pxOut py 3 5)
        mkRect(cv "Metal5" pxOut-0.15 py-0.09 211.20 py+0.09)
        addTopPin(cv sprintf(nil "SIG%d" i) "Metal5" 211.00 py)
      )
    )

    ; 7. Top-Level Power Ring (Metal7 VDD inner, Metal7 GND outer, width 0.80 um)
    mkRect(cv "Metal7" -2.6  31.6 213.6  32.4)
    mkRect(cv "Metal7" -2.6  -1.2 213.6  -0.4)
    mkRect(cv "Metal7" -2.6  -1.2  -1.8  32.4)
    mkRect(cv "Metal7" 212.8 -1.2 213.6  32.4)
    addTopPin(cv "VDD" "Metal7" 100.0 32.0)

    mkRect(cv "Metal7" -4.6  33.6 215.6  34.4)
    mkRect(cv "Metal7" -4.6  -3.2 215.6  -2.4)
    mkRect(cv "Metal7" -4.6  -3.2  -3.8  34.4)
    mkRect(cv "Metal7" 214.8 -3.2 215.6  34.4)
    addTopPin(cv "GND" "Metal7" 100.0 -2.8)

    ; Connect VDD of all strips via OPEN-SPACE Metal1 vertical stub UP (+0.70 um)
    foreach(pt list(
      list(tpgX+2.0  tpgY)
      list(tpgX+84.0 tpgY)
      list(ltX+2.0   ltY)
      list(ltX+166.0 ltY)
      list(cutX+2.0  cutY)
      list(cutX+60.0 cutY)
      list(ckX+0.81  ckY)
      list(ckX+4.41  ckY)
      list(ckX+8.01  ckY)
      list(ckX+11.61 ckY)
    )
      let((vx by vyOut mx)
        vx = car(pt)
        by = cadr(pt)
        vyOut = by + 3.35
        mx = allocPwrX(vx)
        mkRect(cv "Metal1" vx-0.12 by+2.54 vx+0.12 vyOut+0.15)
        mkViaStackOpen(cv vx vyOut 1 5)
        when(abs(mx - vx) > 0.001
          mkRect(cv "Metal5" min(mx vx)-0.15 vyOut-0.09 max(mx vx)+0.15 vyOut+0.09)
        )
        mkViaFree(cv "Via5" "Metal5" "Metal6" mx vyOut)
        mkViaFree(cv "Via6" "Metal6" "Metal7" mx vyOut)
        mkRect(cv "Metal7" mx-0.15 vyOut-0.15 mx+0.15 32.4)
      )
    )
    ; ORA VDD directly on Metal3 ring -> Metal7 down to VDD bottom ring
    let((vx vy)
      vx = oraX + 12.655
      vy = oraY + 1.00
      mkViaStackOpen(cv vx vy 3 7)
      mkRect(cv "Metal7" vx-0.15 -1.2 vx+0.15 vy+0.15)
    )

    ; Connect GND of all strips via OPEN-SPACE Metal1 vertical stub DOWN (-0.50 um -> y = 11.50, clean clearance from 10.975!)
    foreach(pt list(
      list(tpgX+4.5  tpgY -2.8)
      list(tpgX+81.5 tpgY -2.8)
      list(ltX+4.5   ltY  34.0)
      list(ltX+163.5 ltY  34.0)
      list(cutX+4.5  cutY -2.8)
      list(cutX+57.5 cutY -2.8)
      list(ckX+0.81  ckY  -2.8)
      list(ckX+4.41  ckY  -2.8)
      list(ckX+8.01  ckY  -2.8)
      list(ckX+11.61 ckY  -2.8)
    )
      let((gx by yRing gyOut mx)
        gx = car(pt)
        by = cadr(pt)
        yRing = caddr(pt)
        gyOut = by - 0.50
        mx = allocPwrX(gx)
        mkRect(cv "Metal1" gx-0.12 gyOut-0.15 gx+0.12 by+0.22)
        mkViaStackOpen(cv gx gyOut 1 5)
        when(abs(mx - gx) > 0.001
          mkRect(cv "Metal5" min(mx gx)-0.15 gyOut-0.09 max(mx gx)+0.15 gyOut+0.09)
        )
        mkViaFree(cv "Via5" "Metal5" "Metal6" mx gyOut)
        mkViaFree(cv "Via6" "Metal6" "Metal7" mx gyOut)
        mkVia7(cv mx gyOut)
        mkRect(cv "Metal8" mx-0.30 min(gyOut yRing)-0.30 mx+0.30 max(gyOut yRing)+0.30)
        mkVia7(cv mx yRing)
      )
    )
    ; ORA GND directly on Metal3 ring -> Metal8 up to GND top ring
    let((gx gy)
      gx = oraX + 12.655
      gy = oraY + 24.58
      mkViaStackOpen(cv gx gy 3 8)
      mkRect(cv "Metal8" gx-0.30 gy-0.30 gx+0.30 34.30)
      mkVia7(cv gx 34.0)
    )

    ; 8. Tie CUT.CIN to GND bottom ring via M8
    let((cx cy mx)
      cx = cutX + 0.30
      cy = cutY + 0.79
      mx = allocPwrX(cx - 1.20)
      mkViaStackPin(cv cx cy 2 5 t)
      mkRect(cv "Metal5" min(mx cx)-0.15 cy-0.09 max(mx cx)+0.15 cy+0.09)
      mkViaFree(cv "Via5" "Metal5" "Metal6" mx cy)
      mkViaFree(cv "Via6" "Metal6" "Metal7" mx cy)
      mkVia7(cv mx cy)
      mkRect(cv "Metal8" mx-0.30 -3.10 mx+0.30 cy+0.30)
      mkVia7(cv mx -2.8)
    )

    ; 9. Tie ORA.D5, D6, D7 to GND top ring via M8
    let((mx)
      mx = allocPwrX(oraX - 1.40)
      for(i 5 7
        let((dp)
          dp = nth(i oraD)
          mkViaStackOpen(cv car(dp) cadr(dp) 3 5)
          mkRect(cv "Metal5" min(mx car(dp))-0.15 cadr(dp)-0.09 max(mx car(dp))+0.15 cadr(dp)+0.09)
          mkViaFree(cv "Via5" "Metal5" "Metal6" mx cadr(dp))
          mkViaFree(cv "Via6" "Metal6" "Metal7" mx cadr(dp))
          mkVia7(cv mx cadr(dp))
        )
      )
      mkRect(cv "Metal8" mx-0.30 oraY+16.375 mx+0.30 34.30)
      mkVia7(cv mx 34.0)
    )

    dbSave(cv)
    printf("SUCCESS V8: Built TOP_Level_BIST layout bBox=%L\n" cv~>bBox)
    dbClose(cv)
  )
)
buildTopBistLayoutV8()
