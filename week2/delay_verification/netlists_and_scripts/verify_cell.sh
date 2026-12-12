#!/bin/bash
# Usage: verify_cell.sh <lay_lib> <lay_cell> <sch_lib> <sch_cell>
source ~/.bashrc >/dev/null 2>&1
export PATH=$PATH:/home/buet/cadence/ASSURA41/tools/assura/bin:/home/buet/cadence/ASSURA41/tools/bin
export ASSURAHOME=/home/buet/cadence/ASSURA41

LLIB=$1; LCELL=$2; SLIB=${3:-$1}; SCELL=${4:-$2}
CDSLIB=/home/buet/Desktop/cds.lib
TECHLIB=/home/buet/cadence/gpdk090_v4.6/assura_tech.lib
ASSURADIR=/home/buet/cadence/gpdk090_v4.6/assura
W=/home/buet/agy_verif/${LLIB}_${LCELL}
rm -rf $W && mkdir -p $W
cd /home/buet/Desktop

# 1. DRC RSF
cat > $W/drc.rsf <<EOF
avParameters(
  ?inputLayout ( "df2" "$LLIB" )
  ?cellName "$LCELL"
  ?viewName "layout"
  ?runName "drc_run"
  ?workingDirectory "$W"
  ?technology "gpdk090"
  ?techLib "$TECHLIB"
  ?rulesFile "$ASSURADIR/drc.rul"
  ?avrpt t
  ?dbuPerUU 2000.0
  ?flagNon45 t
  ?flagOffGrid (0.005 1.0)
  ?joinPins top
  ?overwrite t
  ?textPriOnly nil
  ?userUnits "micron"
)
EOF

echo "=== [1/3] RUNNING ASSURA DRC on $LLIB/$LCELL ==="
assura $W/drc.rsf -cdslib $CDSLIB > $W/drc_stdout.log 2>&1
grep -iE "error|violat|Total DRC" $W/drc_run.err $W/drc_stdout.log 2>/dev/null | tail -25

# 2. LVS VLR + RSF
cat > $W/lvs.vlr <<EOF
avSimName = "auLvs"
avDisableWildcardPG = nil
avLibName  = "$SLIB"
avCellName = "$SCELL"
avViewName = "schematic"
avViewList = "auLvs schematic symbol"
avStopList = "auLvs"
avVldbFile = "$W/lvs_run.sdb"
EOF

cat > $W/lvs.rsf <<EOF
avCompareRules(
  bind( net("*[*]" "*<*>") )
  mergeSplitGate( sameOrder )
  autoPinSwap(t 3000)
  expandOnError((pins t) (swap t) (reduce t) (swapThres t))
)
avParameters(
  ?inputLayout ( "df2" "$LLIB" )
  ?cellName "$LCELL"
  ?viewName "layout"
  ?runName "lvs_run"
  ?workingDirectory "$W"
  ?technology "gpdk090"
  ?techLib "$TECHLIB"
  ?rulesFile "$ASSURADIR/extract.rul"
  ?avrpt t
  ?dbuPerUU 2000.0
  ?joinPins top
  ?overwrite t
  ?textLevel ( 0:0 )
  ?textPriOnly t
  ?userUnits "micron"
)
load( "$ASSURADIR/compare.rul" )
avCompareRules(
  listXRef()
)
avCompareRules(
  schematic(
    netlist( dfII "$W/lvs.vlr" )
  )
  bindingFile("$ASSURADIR/bind.rul")
)
avLVS()
EOF

echo "=== [2/3] RUNNING ASSURA LVS on $LLIB/$LCELL vs $SLIB/$SCELL ==="
assura $W/lvs.rsf -cdslib $CDSLIB > $W/lvs_stdout.log 2>&1
cat $W/lvs_run.cls 2>/dev/null | tail -35

# 3. RCX / PEX RSF -> creates av_extracted view inside $LLIB/$LCELL/av_extracted
cat > $W/rcx.rsf <<EOF
avParameters(
  ?workingDirectory "$W"
  ?runName "lvs_run"
  ?inputLayout ( "df2" "$LLIB" )
  ?cellName "$LCELL"
  ?viewName "layout"
  ?techLib "$TECHLIB"
)
rcxParameters(
  ?rcxSetupDir "$ASSURADIR/rcx"
  ?outputFormat   "dfII"
  ?extractedView  "av_extracted"
  ?checkCellView  nil
  ?resistor       "presistor"
  ?resPropName    "r"
  ?capacitor      "pcapacitor"
  ?capPropName    "c"
  ?extract        "both"
  ?netNameSpace   "schematic"
  ?maxFractureLength  "infinite"
  ?fractureLengthUnits "microns"
  ?temperature    25.0
  ?capExtractMode "decoupled"
  ?capGround      "GND"
  ?capCouplingFactor 1.0
  ?type           "full"
  ?rcxfsType      "none"
  ?minR           0.001
  ?maxMergedViaSize  "auto"
  ?arrayViasSpacing  "auto"
  ?capModels      "no"
  ?parasiticCapModels "no"
  ?resModels      "no"
  ?parasiticResModels "comment"
  ?parasiticResWidth  nil
  ?parasiticResWidthDrawn nil
  ?runName        "lvs_run"
)
setShellEnvVar("CDS_AUTO_CKOUT=all")
avRCX()
EOF

if [ "$5" = "rcx" ]; then
  echo "=== [3/3] RUNNING ASSURA RCX (PEX -> av_extracted) on $LLIB/$LCELL ==="
  assura $W/rcx.rsf -cdslib $CDSLIB > $W/rcx_stdout.log 2>&1
  tail -20 $W/rcx_stdout.log
fi
