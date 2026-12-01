# logic_op SDC - sky130 flow
# clk: 100MHz logic domain / pclk: 50MHz APB domain

create_clock -name clk  -period 10 [get_ports clk]
create_clock -name pclk -period 20 [get_ports pclk]

# two unrelated clock domains
set_clock_groups -asynchronous -group [get_clocks clk] -group [get_clocks pclk]

# async reset: no timing path through it
set_false_path -from [get_ports rst_n]
set_false_path -from [get_ports presetn]

# input delays
set_input_delay 2 -clock clk  [get_ports {in_en in1[*] in2[*]}]
set_input_delay 2 -clock pclk [get_ports {psel penable pwrite paddr[*] pwdata[*]}]

# output delays
set_output_delay 2 -clock clk  [get_ports {out[*] out_en}]
set_output_delay 2 -clock pclk [get_ports {prdata[*] pready}]

set_load 0.01 [all_outputs]
set_driving_cell -lib_cell sky130_fd_sc_hd__buf_1 [all_inputs]
