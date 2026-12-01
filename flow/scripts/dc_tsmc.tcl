# DC commercial synthesis: logic_op -> tsmc28hpcplus tcbn28hpcplusbwp12t40p140
set TSMC_DB /eda_tools/pdk/tsmc28hpcplus/TSMCHOME/digital/Front_End/timing_power_noise/NLDM/tcbn28hpcplusbwp12t40p140_180a/tcbn28hpcplusbwp12t40p140tt0p9v25c.db

set_app_var search_path [list [format "%s" /eda_tools/synopsys/syn/X-2025.06/libraries] .]
set_app_var link_library [list * $TSMC_DB]
set_app_var target_library $TSMC_DB

analyze -format verilog {/home/IC_verify/project/logic_op/design/logic_op/logic_op_reg_ctrl.v /home/IC_verify/project/logic_op/design/logic_op/logic_op.v}
elaborate logic_op
current_design logic_op
link

source /home/IC_verify/project/logic_op/flow/scripts/logic_op_tsmc.sdc

compile_ultra

report_qor    > /home/IC_verify/project/logic_op/flow/syn/dc_tsmc_qor.rpt
report_timing -max_paths 3 > /home/IC_verify/project/logic_op/flow/syn/dc_tsmc_timing.rpt
report_area   > /home/IC_verify/project/logic_op/flow/syn/dc_tsmc_area.rpt

write -format ddc -output /home/IC_verify/project/logic_op/flow/syn/logic_op_tsmc28.ddc
write -hierarchy -format verilog -output /home/IC_verify/project/logic_op/flow/syn/logic_op_tsmc28.v
write_sdc /home/IC_verify/project/logic_op/flow/syn/logic_op_tsmc28.sdc
exit
