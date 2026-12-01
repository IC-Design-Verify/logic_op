# magic: load DEF layout (with stdcell GDS), DRC, write GDS
# run from flow/pv with SKY130 magicrc
lef read /home/IC_verify/project/logic_op/flow/scripts/sky130_fd_sc_hd_merged.lef
# attach real cell layouts
gds readonly true
gds rescale false
gds path /eda_tools/library/sky130_fd_sc_hd/gds
foreach f [glob /eda_tools/library/sky130_fd_sc_hd/gds/sky130_fd_sc_hd__*.gds] {
    gds read $f
}
def read /home/IC_verify/project/logic_op/flow/pr/logic_op.def
load logic_op -view?
