#!/usr/bin/env python3
"""Split high-fanout async-reset nets with buffer trees (deterministic text edit).
Works on the yosys-written gate netlist: dfrtp_1 .RESET_B(rst_n) -> buffered branches.
"""
import re, sys

NETLIST = sys.argv[1] if len(sys.argv) > 1 else "/home/IC_verify/project/logic_op/flow/syn/logic_op_sky130tt.v"
MAXLOAD = 2

src = open(NETLIST).read()

# find dfrtp instances with .RESET_B(rst_n) or .RESET_B(presetn)
inst_re = re.compile(r"(sky130_fd_sc_hd__dfrtp_1\s+)(\S+)(\s*\()([^;]*?)(\);)", re.S)

def process(net_name, src):
    loads = []
    def collect(m):
        body = m.group(4)
        if f".RESET_B({net_name})" in body:
            loads.append(m.group(2))
        return m.group(0)
    inst_re.sub(collect, src)
    if len(loads) <= MAXLOAD:
        print(f"{net_name}: {len(loads)} loads, no split needed")
        return src
    nbuf = (len(loads) + MAXLOAD - 1) // MAXLOAD
    add = []
    for i in range(nbuf):
        add.append(f"  sky130_fd_sc_hd__buf_1 {net_name}_buf{i} ( .A({net_name}), .X({net_name}_b{i}) );")
    assignment = {inst: f"{net_name}_b{i // MAXLOAD}" for i, inst in enumerate(loads)}
    def rewrite(m):
        inst, body = m.group(2), m.group(4)
        if inst in assignment:
            body = body.replace(f".RESET_B({net_name})", f".RESET_B({assignment[inst]})")
        return m.group(1) + inst + m.group(3) + body + m.group(5)
    src = inst_re.sub(rewrite, src)
    add.append("")  # placeholder replaced below
    # insert buffer instantiations before final endmodule
    idx = src.rfind("endmodule")
    src = src[:idx] + "\n".join(add[:-1]) + "\n" + src[idx:]
    print(f"{net_name}: {len(loads)} loads split with {nbuf} buffers")
    return src

for net in ["rst_n", "presetn"]:
    src = process(net, src)

open(NETLIST, "w").write(src)
print("netlist updated:", NETLIST)
