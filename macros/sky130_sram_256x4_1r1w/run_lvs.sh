#!/bin/sh
export OPENRAM_TECH="/opt/OpenRAM/technology:/opt/OpenRAM/compiler/../technology"
echo "$(date): Starting LVS using Netgen /opt/OpenRAM/miniconda/bin/netgen"
/opt/OpenRAM/miniconda/bin/netgen -noconsole << EOF
lvs {sky130_sram_256x4_1r1w.spice sky130_sram_256x4_1r1w} {sky130_sram_256x4_1r1w.lvs.sp sky130_sram_256x4_1r1w} setup.tcl sky130_sram_256x4_1r1w.lvs.report -full -json
quit
EOF
magic_retcode=$?
echo "$(date): Finished ($magic_retcode) LVS using Netgen /opt/OpenRAM/miniconda/bin/netgen"
exit $magic_retcode
