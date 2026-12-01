#!/bin/sh
# netgen LVS: layout GDS vs post-route netlist
# usage: lvs.sh (run after drc.tcl)
netgen -batch lvs \
    "/home/IC_verify/project/logic_op/flow/pv/logic_op.gds logic_op" \
    "/home/IC_verify/project/logic_op/flow/pr/logic_op_pr.v logic_op" \
    /eda_tools/pdk/sky130A/libs.tech/netgen/sky130A_setup.tcl \
    /home/IC_verify/project/logic_op/flow/pv/logic_op_comp.out
