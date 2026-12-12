# TIMEOUT=900
P=/home/buet/cadence/gpdk090_v4.6/assura
dorcx() { # lib cell cdl
  L=$1; C=$2; D=/home/buet/cds_work/postlay/rcx_$C; mkdir -p $D && cd $D
  echo "INCLUDE /home/buet/cds_work/cds.lib" > cds.lib
  echo "DEFINE gpdk090 $P" > tech.lib
  cp -f $3 sch.cdl
  cat > rcx.rsf <<RSF
avParameters(
  ?inputLayout ( "DFII" "$L" )
  ?cellName "$C"
  ?viewName "layout"
  ?rulesFile "$P/extract.rul"
  ?runName "$C"
  ?workingDirectory "$D"
  ?technology "gpdk090"
  ?techLib "./tech.lib"
  ?overwrite t
)
avCompareRules(
  schematic( netlist( cdl "./sch.cdl" ) )
  bind( net("*[*]" "*<*>") )
  mergeSplitGate( sameOrder )
)
rcxParameters(
  ?runName "$C"
  ?outputFormat "dfII"
  ?extractedView "av_extracted"
  ?extract "both"
  ?type "full"
  ?capExtractMode "decoupled"
  ?capGround "GND"
  ?rcxSetupDir "$P/rcx"
)
avLVS()
avRCX()
RSF
  assura rcx.rsf > rcx.out 2>&1
  echo "== $L/$C rc=$? $(grep -c . $C.csm 2>/dev/null) $(grep -i 'schematic and layout match\|mismatch' $C.csm | head -2 | tr '\n' ' ')"
  grep -i "error" rcx.out | head -3
  ls /home/buet/cds_work/$L/$C 2>/dev/null | tr '\n' ' '; echo
}
G=/home/buet/pjck_tv4/gh10/layout/cdl
dorcx tv4_post TSPC_LFSR_8bit $G/TSPC_LFSR_8bit.cdl
