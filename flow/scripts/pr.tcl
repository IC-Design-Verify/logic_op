# OpenROAD P&R: logic_op @ sky130_fd_sc_hd
read_lef /home/IC_verify/project/logic_op/flow/scripts/sky130_fd_sc_hd_merged.lef
read_liberty /eda_tools/library/sky130_fd_sc_hd/lib/sky130_fd_sc_hd__tt_025C_1v80.lib
read_verilog /home/IC_verify/project/logic_op/flow/syn/logic_op_sky130tt.v
link_design logic_op
read_sdc /home/IC_verify/project/logic_op/flow/scripts/logic_op.sdc

# floorplan: tiny design, 30% utilization
initialize_floorplan -utilization 30 -aspect_ratio 1.0 -core_space 10.0 -site unithd
make_tracks

# power
add_global_connection -net VPWR -pin_pattern VPWR -power
add_global_connection -net VPWR -pin_pattern VPB
add_global_connection -net VGND -pin_pattern VGND -ground
add_global_connection -net VGND -pin_pattern VNB
set_voltage_domain -name CORE -power VPWR -ground VGND
define_pdn_grid -name main -voltage_domains CORE
add_pdn_stripe -grid main -layer met1 -width 0.48 -followpins
add_pdn_stripe -grid main -layer met4 -width 4.95 -pitch 27.14 -offset 13.57
add_pdn_connect -grid main -layers {met1 met4}
pdngen

source /eda_tools/pdk/sky130A/libs.tech/starrc/setRC.tcl

place_pins -hor_layers met3 -ver_layers met2 -corner_avoidance 3
global_placement -density 0.55
detailed_placement

# CTS
clock_tree_synthesis -root_buf sky130_fd_sc_hd__clkbuf_4 \
    -buf_list "sky130_fd_sc_hd__clkbuf_4 sky130_fd_sc_hd__clkbuf_2" \
    -sink_clustering_enable
set_propagated_clock [all_clocks]
detailed_placement
check_placement -verbose

# route
set_routing_layers -signal li1-met4 -clock li1-met4
global_route -congestion_iterations 30

if {[catch {detailed_route -output_drc /home/IC_verify/project/logic_op/flow/pr/route_drc.rpt} msg]} {
    puts "WARNING: detailed_route failed ($msg); falling back to placement-based parasitic estimate"
    estimate_parasitics -global_routing
} else {
    # parasitic extraction (OpenRCX) on detailed-routed layout
    define_process_corner -ext_model_index 0 X
    extract_parasitics -ext_model_file /eda_tools/pdk/sky130A/libs.tech/starrc/rcx_patterns.rules
}
write_spef /home/IC_verify/project/logic_op/flow/pr/logic_op.spef

# outputs
write_def /home/IC_verify/project/logic_op/flow/pr/logic_op.def
write_verilog /home/IC_verify/project/logic_op/flow/pr/logic_op_pr.v
report_design_area
exit
