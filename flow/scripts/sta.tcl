# OpenSTA: logic_op post-route STA (corner passed as env CORNER)
read_liberty /eda_tools/library/sky130_fd_sc_hd/lib/sky130_fd_sc_hd__${CORNER}.lib
read_verilog /home/IC_verify/project/logic_op/flow/pr/logic_op_pr.v
link_design logic_op
read_sdc /home/IC_verify/project/logic_op/flow/scripts/logic_op.sdc
read_spef /home/IC_verify/project/logic_op/flow/pr/logic_op.spef

puts "==================== CORNER: $CORNER ===================="
report_worst_slack -max
report_worst_slack -min
report_tns
report_wns
report_checks -path_delay max -group_count 2 -field {slew cap input_pins} -digits 3
puts "=== setup paths done; hold ==="
report_checks -path_delay min -group_count 2 -digits 3
puts "========================================================"
exit
