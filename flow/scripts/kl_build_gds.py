import pya

PDK = "/eda_tools/pdk/sky130A"
DEF = "/home/IC_verify/project/logic_op/flow/pv/logic_op_drc.def"
OUT = "/home/IC_verify/project/logic_op/flow/pv/logic_op_kl.gds"

tech = pya.Technology()
tech.load(f"{PDK}/libs.tech/klayout/tech/sky130A.lyt")
opts = tech.load_layout_options
lc = opts.lefdef_config
lc.lef_files = ["/home/IC_verify/project/logic_op/flow/scripts/sky130_fd_sc_hd_merged.lef"]
cells = [l.strip() for l in open("/tmp/cells.txt") if l.strip()]
gds_dir = "/eda_tools/library/sky130_fd_sc_hd/gds"
ly = pya.Layout()
lm = pya.LayerMap()
for (l, dt) in [(67,20),(67,44),(68,20),(68,44),(69,20),(69,44),(70,20),(70,44),(71,20),(71,44),(72,20)]:
    lm.map(pya.LayerInfo(l, dt), ly.layer(l, dt))
lc.layer_map = lm
lc.macro_resolution_mode = 2
lc.macro_layout_files = [f"{gds_dir}/sky130_fd_sc_hd__{c}.gds" for c in cells]

ly = pya.Layout()
ly.read(DEF, opts)
ly.write(OUT)
tops = [ci.name for ci in ly.each_cell() if ci.is_top()]
print("cells:", ly.cells(), "tops:", tops)
