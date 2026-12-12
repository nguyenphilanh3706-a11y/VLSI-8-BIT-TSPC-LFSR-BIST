; Build clean integrated TOP_Level_BIST schematic and symbol in TSPC_BIST_Lib (0 errors, 0 warnings)
procedure(addSchPin(cv name dir x y)
  let((pinMaster)
    pinMaster = cond(
      (dir == "input"  dbOpenCellViewByType("basic" "ipin"  "symbol" nil "r"))
      (dir == "output" dbOpenCellViewByType("basic" "opin"  "symbol" nil "r"))
      (t               dbOpenCellViewByType("basic" "iopin" "symbol" nil "r"))
    )
    schCreatePin(cv pinMaster name dir nil x:y "R0")
    dbClose(pinMaster)
  )
)

procedure(addNetWire(cv netName x1 y1 x2 y2)
  let((w)
    w = schCreateWire(cv "draw" "full" list(x1:y1 x2:y2) 0.0625 0.0625 0.0)
    schCreateWireLabel(cv car(w) ((x1+x2)/2.0):((y1+y2)/2.0) netName "centerCenter" "R0" "euroStyle" 0.0625 nil)
  )
)

procedure(wireInstPins(cv inst pinMap)
  let((term bb cx cy x2 y2 pName nName dir)
    foreach(pair pinMap
      pName = car(pair)
      nName = cadr(pair)
      term = dbFindTermByName(inst~>master pName)
      if(term && car(term~>pins) && car(term~>pins)~>fig then
        bb = dbTransformBBox(car(term~>pins)~>fig~>bBox inst~>transform)
        cx = (caar(bb) + caadr(bb)) / 2.0
        cy = (cadar(bb) + cadadr(bb)) / 2.0
        dir = term~>direction
        cond(
          (pName == "VDD"   x2 = cx       y2 = cy + 0.375)
          (pName == "GND"   x2 = cx       y2 = cy - 0.375)
          (dir == "input"   x2 = cx - 0.5 y2 = cy)
          (dir == "output"  x2 = cx + 0.5 y2 = cy)
          (t                x2 = cx + 0.5 y2 = cy)
        )
        addNetWire(cv nName cx cy x2 y2)
      else
        printf("WARNING: pin %s not found on %s\n" pName inst~>name)
      )
    )
  )
)

procedure(addSymPin(scv name dir x y lx ly just)
  let((net term fig)
    net = dbMakeNet(scv name)
    term = dbCreateTerm(net name dir)
    fig = dbCreateRect(scv list("pin" "drawing") list(x-0.025:y-0.025 x+0.025:y+0.025))
    dbCreatePin(net fig)
    dbCreateLabel(scv list("pin" "label") lx:ly name just "R0" "stick" 0.06)
  )
)

procedure(buildTopBistSch()
  let((cv symCv master inst y)
    cv = dbOpenCellViewByType("TSPC_BIST_Lib" "TOP_Level_BIST" "schematic" "schematic" "w")
    unless(cv error("Cannot open TSPC_BIST_Lib/TOP_Level_BIST/schematic"))

    ; Instantiate 4 clock buffers (INV_CLK)
    master = dbOpenCellViewByType("tv4" "INV_CLK" "symbol" nil "r")
    inst = dbCreateInst(cv master "I_CK0" 0.0:5.5 "R0")
    wireInstPins(cv inst '(("A" "CLK") ("Y" "CLKB_INT") ("VDD" "VDD") ("GND" "GND")))
    inst = dbCreateInst(cv master "I_CK_TPG" 3.5:5.5 "R0")
    wireInstPins(cv inst '(("A" "CLKB_INT") ("Y" "CLK_TPG") ("VDD" "VDD") ("GND" "GND")))
    inst = dbCreateInst(cv master "I_CK_LT" 7.0:5.5 "R0")
    wireInstPins(cv inst '(("A" "CLKB_INT") ("Y" "CLK_LT") ("VDD" "VDD") ("GND" "GND")))
    inst = dbCreateInst(cv master "I_CK_ORA" 10.5:5.5 "R0")
    wireInstPins(cv inst '(("A" "CLKB_INT") ("Y" "CLK_ORA") ("VDD" "VDD") ("GND" "GND")))
    dbClose(master)

    ; Instantiate TPG: tv4/TSPC_CFSR_8bit
    master = dbOpenCellViewByType("tv4" "TSPC_CFSR_8bit" "symbol" nil "r")
    inst = dbCreateInst(cv master "I_TPG" 0.0:0.0 "R0")
    wireInstPins(cv inst '(
      ("CLK" "CLK_TPG") ("RST" "RST") ("VDD" "VDD") ("GND" "GND")
      ("Q0" "Q0") ("Q1" "Q1") ("Q2" "Q2") ("Q3" "Q3")
      ("Q4" "Q4") ("Q5" "Q5") ("Q6" "Q6") ("Q7" "Q7")
    ))
    dbClose(master)

    ; Instantiate LT_RTPG: tv4/LT_RTPG_8bit
    master = dbOpenCellViewByType("tv4" "LT_RTPG_8bit" "symbol" nil "r")
    inst = dbCreateInst(cv master "I_LT" 5.0:0.0 "R0")
    wireInstPins(cv inst '(
      ("CLK" "CLK_LT") ("RST" "RST") ("LP" "LP") ("VDD" "VDD") ("GND" "GND")
      ("Q0" "Q0") ("Q1" "Q1") ("Q2" "Q2") ("Q3" "Q3")
      ("Q4" "Q4") ("Q5" "Q5") ("Q6" "Q6") ("Q7" "Q7")
      ("V0" "V0") ("V1" "V1") ("V2" "V2") ("V3" "V3")
      ("V4" "V4") ("V5" "V5") ("V6" "V6") ("V7" "V7")
    ))
    dbClose(master)

    ; Instantiate CUT: TSPC_BIST_Lib/CUT_RCA_4bit
    master = dbOpenCellViewByType("TSPC_BIST_Lib" "CUT_RCA_4bit" "symbol" nil "r")
    inst = dbCreateInst(cv master "I_CUT" 10.0:2.5 "R0")
    wireInstPins(cv inst '(
      ("A0" "V0") ("A1" "V1") ("A2" "V2") ("A3" "V3")
      ("B0" "V4") ("B1" "V5") ("B2" "V6") ("B3" "V7")
      ("CIN" "GND") ("FAULT_SA0" "FAULT_SA0") ("FAULT_SA1_b" "FAULT_SA1_b")
      ("S0" "S0") ("S1" "S1") ("S2" "S2") ("S3" "S3") ("Cout" "COUT")
      ("VDD" "VDD") ("GND" "GND")
    ))
    dbClose(master)

    ; Instantiate ORA: QUOC_ANH_BILBO/BILBO_8BIT
    master = dbOpenCellViewByType("QUOC_ANH_BILBO" "BILBO_8BIT" "symbol" nil "r")
    inst = dbCreateInst(cv master "I_ORA" 15.0:2.5 "R0")
    wireInstPins(cv inst '(
      ("CLK" "CLK_ORA") ("RST" "RST") ("C0" "C0") ("C1" "C1")
      ("D0" "S0") ("D1" "S1") ("D2" "S2") ("D3" "S3")
      ("D4" "COUT") ("D5" "GND") ("D6" "GND") ("D7" "GND")
      ("Q0" "SIG0") ("Q1" "SIG1") ("Q2" "SIG2") ("Q3" "SIG3")
      ("Q4" "SIG4") ("Q5" "SIG5") ("Q6" "SIG6") ("Q7" "SIG7")
      ("VDD" "VDD") ("GND" "GND")
    ))
    dbClose(master)

    ; Add Top-Level Pins
    y = 3.0
    foreach(p '("CLK" "RST" "C0" "C1" "LP" "FAULT_SA0" "FAULT_SA1_b")
      addSchPin(cv p "input" -3.0 y)
      y = y - 0.5
    )
    y = 3.0
    foreach(p '("SIG0" "SIG1" "SIG2" "SIG3" "SIG4" "SIG5" "SIG6" "SIG7")
      addSchPin(cv p "output" 19.5 y)
      y = y - 0.5
    )
    addSchPin(cv "VDD" "inputOutput" -3.0 4.5)
    addSchPin(cv "GND" "inputOutput" -3.0 4.0)

    schCheck(cv)
    dbSave(cv)
    printf("SCHCHECK TOP_Level_BIST: errors=%d warnings=%d\n"
      length(setof(m cv~>markers m~>severity == "error"))
      length(setof(m cv~>markers m~>severity == "warning"))
    )
    dbClose(cv)

    ; Create TOP_Level_BIST symbol
    symCv = dbOpenCellViewByType("TSPC_BIST_Lib" "TOP_Level_BIST" "symbol" "schematicSymbol" "w")
    dbCreateRect(symCv list("device" "drawing") list(0.0:-2.375 2.5:0.75))
    dbCreateLabel(symCv list("device" "label") 1.25:0.05 "TOP_Level_BIST" "centerCenter" "R0" "stick" 0.08)
    dbCreateLabel(symCv list("device" "label") 1.25:-0.3 "(CFSR+LT+RCA+BILBO)" "centerCenter" "R0" "stick" 0.05)

    y = 0.5
    foreach(p '("CLK" "RST" "C0" "C1" "LP" "FAULT_SA0" "FAULT_SA1_b")
      dbCreateLine(symCv list("device" "drawing") list(-0.25:y 0.0:y))
      addSymPin(symCv p "input" -0.25 y 0.08 y "centerLeft")
      y = y - 0.375
    )
    y = 0.5
    foreach(p '("SIG0" "SIG1" "SIG2" "SIG3" "SIG4" "SIG5" "SIG6" "SIG7")
      dbCreateLine(symCv list("device" "drawing") list(2.5:y 2.75:y))
      addSymPin(symCv p "output" 2.75 y 2.42 y "centerRight")
      y = y - 0.375
    )
    dbCreateLine(symCv list("device" "drawing") list(1.25:0.75 1.25:1.0))
    addSymPin(symCv "VDD" "inputOutput" 1.25 1.0 1.25 0.65 "upperCenter")
    dbCreateLine(symCv list("device" "drawing") list(1.25:-2.375 1.25:-2.625))
    addSymPin(symCv "GND" "inputOutput" 1.25 -2.625 1.25 -2.275 "lowerCenter")

    dbSave(symCv)
    dbClose(symCv)
    printf("SUCCESS: Built TOP_Level_BIST schematic & symbol!\n")
  )
)
buildTopBistSch()
exit()
