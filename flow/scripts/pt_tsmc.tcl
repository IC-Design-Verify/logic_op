# PrimeTime STA: logic_op tsmc28 post-synthesis (pre-layout)
set TSMC_DB /eda_tools/pdk/tsmc28hpcplus/TSMCHOME/digital/Front_End/timing_power_noise/NLDM/tcbn28hpcplusbwp12t40p140_180a/tcbn28hpcplusbwp12t40p140tt0p9v25c.db
set_app_var link_library [list * $TSMC_DB]
set_app_var target_library $TSMC_DB

read_verilog /home/IC_verify/project/logic_op/flow/syn/logic_op_tsmc28.v
current_design logic_op
link_design

read_sdc /home/IC_verify/project/logic_op/flow/syn/logic_op_tsmc28.sdc

report_timing -max_paths 3
report_constraint -all_violators

puts "=== PT tsmc28 STA done ==="
exit
