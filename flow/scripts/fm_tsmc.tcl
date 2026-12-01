# Formality LEC: RTL (reference) vs tsmc28 gate netlist (implementation)
set_app_var synopsys_auto_setup true

set_app_var link_library [list * /eda_tools/pdk/tsmc28hpcplus/TSMCHOME/digital/Front_End/timing_power_noise/NLDM/tcbn28hpcplusbwp12t40p140_180a/tcbn28hpcplusbwp12t40p140tt0p9v25c.db]

# ---- Reference: RTL ----
read_verilog -r /home/IC_verify/project/logic_op/design/logic_op/logic_op_reg_ctrl.v
read_verilog -r /home/IC_verify/project/logic_op/design/logic_op/logic_op.v
set_top r:/WORK/logic_op

# ---- Implementation: DC-synthesized netlist ----
read_db -i /eda_tools/pdk/tsmc28hpcplus/TSMCHOME/digital/Front_End/timing_power_noise/NLDM/tcbn28hpcplusbwp12t40p140_180a/tcbn28hpcplusbwp12t40p140tt0p9v25c.db
read_verilog -i /home/IC_verify/project/logic_op/flow/syn/logic_op_tsmc28.v
set_top i:/WORK/logic_op

# ---- Match & Verify ----
match
verify

report_passing_points  > /home/IC_verify/project/logic_op/flow/lec/fm_passing.rpt
report_failing_points  > /home/IC_verify/project/logic_op/flow/lec/fm_failing.rpt
report_unmatched_points > /home/IC_verify/project/logic_op/flow/lec/fm_unmatched.rpt

puts "=== FM VERIFY DONE ==="
exit
