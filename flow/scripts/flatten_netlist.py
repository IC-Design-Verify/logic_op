#!/usr/bin/env python3
"""Fully flatten the gate spice netlist to transistor level for netgen LVS."""
import re, json

PV = "/home/IC_verify/project/logic_op/flow/pv"
cellports = json.load(open("/tmp/cellports.json"))

# cell subckt bodies from used_cells.spice (device lines only, with port map)
lib = open(f"{PV}/used_cells.spice").read()
cells = {}
cur = None; body = []; ports = []
for l in lib.splitlines():
    ls = l.strip()
    if ls.startswith(".subckt"):
        cur = ls.split()[1]; ports = ls.split()[2:]; body = []
    elif ls.startswith(".ends"):
        cells[cur] = (ports, body); cur = None
    elif cur and ls and not ls.startswith("*") and not ls.startswith("."):
        body.append(ls)

top = open(f"{PV}/logic_op_pr.spice").read()
# top ports
mm = re.search(r'\.subckt logic_op (.*)', top)
out = ["* logic_op flattened transistor netlist", f".subckt logic_op {mm.group(1)}"]
# global power nets (already ports)
counter = [0]
inst_re = re.compile(r"^X(\S+)\s+(.*?)\s+(sky130_fd_sc_hd__\w+)$")
for l in top.splitlines():
    m = inst_re.match(l.strip())
    if not m:
        continue
    inst, nets, cell = m.group(1), m.group(2).split(), m.group(3)
    ports_c, body_c = cells[cell]
    pmap = dict(zip(ports_c, nets))
    for dl in body_c:
        counter[0] += 1
        nl = dl
        # replace positional ports: device lines are "Xname p1 p2 p3 p4 model ..." (X) or "Mname p1 p2 p3 model"
        toks = nl.split()
        if toks[0].startswith("X"):
            # sub-cell call inside cell spice (e.g. X0 a b c d model) - ports are positional after name
            newtoks = [toks[0]] + [pmap.get(t, t) if t in pmap else t for t in toks[1:]]
            nl = " ".join(newtoks)
        else:
            # M/D/R/C lines: positional ports after name, count by model position unknown - map tokens in pmap
            newtoks = [toks[0]] + [pmap.get(t, t) if t in pmap else t for t in toks[1:]]
            nl = " ".join(newtoks)
        out.append(nl.replace(" ", " ", 1))
out.append(".ends")
open(f"{PV}/logic_op_flat.spice", "w").write("\n".join(out))
print("flattened devices:", counter[0])
