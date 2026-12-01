#!/usr/bin/env python3
"""Build LVS inputs: add power pins to verilog instances, insert dummy decap on both sides."""
import re

PR_DIR = "/home/IC_verify/project/logic_op/flow/pr"
PV_DIR = "/home/IC_verify/project/logic_op/flow/pv"

# ---- 1. verilog: add power pins to every sky130 instance ----
v = open(f"{PR_DIR}/logic_op_pr.v").read()

def add_pwr(m):
    body = m.group(0)
    if "VPWR" in body:
        return body
    return body.replace(");", " , .VPWR(VPWR), .VGND(VGND), .VPB(VPB), .VNB(VNB) );")

# instances look like:  cellname instname ( .A(x), ... );  possibly multiline
v2 = re.sub(r"sky130_fd_sc_hd__\w+\s+\S+\s*\([^;]*?\);", add_pwr, v, flags=re.S)

# declare power wires after module ports, insert dummy decap instance before endmodule
v2 = v2.replace("endmodule",
    "  wire VPWR, VGND, VPB, VNB;\n"
    "  sky130_fd_sc_hd__decap_3 _filler_dummy_ ( .VPWR(VPWR), .VGND(VGND), .VPB(VPB), .VNB(VNB) );\n"
    "endmodule")
open(f"{PV_DIR}/logic_op_pr_pwr.v", "w").write(v2)
print("verilog written:", f"{PV_DIR}/logic_op_pr_pwr.v")

# ---- 2. DEF: insert dummy decap as FIRST component ----
d = open(f"{PR_DIR}/logic_op.def").read()
d = d.replace("COMPONENTS 92 ;", "COMPONENTS 93 ;", 1)
d = d.replace("    - _046_ sky130_fd_sc_hd__lpflow_isobufsrc_1",
    "    - _filler_dummy_ sky130_fd_sc_hd__decap_3 + PLACED ( 500 500 ) N ;\n"
    "    - _046_ sky130_fd_sc_hd__lpflow_isobufsrc_1", 1)
open(f"{PV_DIR}/logic_op_drc.def", "w").write(d)
print("def written:", f"{PV_DIR}/logic_op_drc.def")

# ---- 3. decap_3 gds fix ----
import pya
ly = pya.Layout()
ly.read("/eda_tools/library/sky130_fd_sc_hd/gds/sky130_fd_sc_hd__decap_3.gds")
ly.write(f"{PV_DIR}/gds_fix/sky130_fd_sc_hd__decap_3.gds")
print("decap gds fixed")
open(f"{PV_DIR}/load_cells.tcl", "a").write("gds read " + f"{PV_DIR}/gds_fix/sky130_fd_sc_hd__decap_3.gds\n")
