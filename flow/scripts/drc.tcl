# magic: load routed DEF layout, run DRC, write GDS
# best-known config: merged lef (via defs) + double preload of original gds + def read
lef read /home/IC_verify/project/logic_op/flow/scripts/sky130_fd_sc_hd_merged.lef
gds readonly false
gds rescale false
gds path /eda_tools/library/sky130_fd_sc_hd/gds
# pass 1: preload cell layouts
source /home/IC_verify/project/logic_op/flow/pv/load_cells.tcl
# pass 2: re-read (gds->gds merge path; heals last-file session bug)
source /home/IC_verify/project/logic_op/flow/pv/load_cells.tcl
catch {cif ostyle sky130(vendor)} e
def read /home/IC_verify/project/logic_op/flow/pv/logic_op_drc.def
load logic_op

puts "===== DRC ====="
drc count
drc count total
set drcout [drc listall count]
puts "DRC violations by rule: $drcout"

gds write /home/IC_verify/project/logic_op/flow/pv/logic_op.gds
puts "===== GDS written ====="
quit
