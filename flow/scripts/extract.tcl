# magic: load routed layout, extract, write SPICE
# best-known config: merged lef + double preload + def read
lef read /home/IC_verify/project/logic_op/flow/scripts/sky130_fd_sc_hd_merged.lef
gds readonly true
gds rescale false
gds path /eda_tools/library/sky130_fd_sc_hd/gds
source /home/IC_verify/project/logic_op/flow/pv/load_cells.tcl
source /home/IC_verify/project/logic_op/flow/pv/load_cells.tcl
def read /home/IC_verify/project/logic_op/flow/pv/logic_op_drc.def
load logic_op
extract all
ext2spice hierarchy off
ext2spice -o /home/IC_verify/project/logic_op/flow/pv/logic_op_lay.spice
quit
