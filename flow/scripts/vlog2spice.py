#!/usr/bin/env python3
"""Convert gate-level verilog netlist (with power pins) to spice X-instance netlist."""
import re, sys

PV = "/home/IC_verify/project/logic_op/flow/pv"
vlog = open(f"{PV}/logic_op_pr_pwr.v").read()

# port order per cell from used_cells.spice (with + continuation lines)
import json
cellports = json.load(open("/tmp/cellports.json"))

out = ["* logic_op gate netlist converted to spice", ""]
# module ports
mm = re.search(r'\bmodule\s+logic_op\s*\((.*?)\)\s*;', vlog, re.S)
ports = [p.strip() for p in re.split(r'[,\s]+', mm.group(1).strip()) if p.strip()]
out.append(".subckt logic_op " + " ".join(ports) + " VPWR VGND VPB VNB")
out.append("")

# instance regex: cellname instname ( .port(net), ... );
inst_re = re.compile(r"(sky130_fd_sc_hd__\w+)\s+(\S+)\s*\(([^;]*?)\)\s*;", re.S)
def conv(m):
    cell, inst, body = m.group(1), m.group(2), m.group(3)
    pins = dict(re.findall(r'\.(\w+)\s*\(\s*([^)]*?)\s*\)', body))
    plist = cellports.get(cell)
    if plist is None:
        return "  * MISSING CELL DEF: " + cell + " " + inst
    nets = []
    for p in plist:
        nets.append(pins.get(p, "UNCONNECTED_" + p))
    return f"X{inst} {' '.join(nets)} {cell}"
body_lines = inst_re.sub(conv, vlog)
# drop non-instance verilog noise (wire decls, module lines, dummies text)
for line in body_lines.splitlines():
    ls = line.strip()
    if not ls or ls.startswith(("*", "module", "endmodule", "wire", "input", "output", "inout", "//", "assign")):
        continue
    if ls.startswith("X") or ls.startswith("  * MISSING"):
        out.append(ls)
out.append("")
out.append(".ends")
out.append("")
open(f"{PV}/logic_op_pr.spice", "w").write("\n".join(out))
print("spice written; instances:", sum(1 for l in out if l.startswith("X")))
print("missing:", sum(1 for l in out if "MISSING" in l))
