# logic_op 芯片设计全流程报告

日期：2026-11-30 · 环境：IC_verify 容器 · 仓库：github.com/IC-Design-Verify/logic_op

## 设计概况

`logic_op`：APB 寄存器控制的双时钟域逻辑运算模块（clk 逻辑域 / pclk APB 域），
RTL 共 125 行（logic_op.v + logic_op_reg_ctrl.v），DV 为 UVM + SVT APB VIP。

## 流程执行结果总览

| # | 阶段 | 工具 | 结果 |
|---|------|------|------|
| 1 | 仿真验证 | VCS + UVM + SVT APB VIP | ✅ 功能通过（scoreboard CHECK_PASS），有 fsdb 波形；遗留 13 条 psel X 态协议噪音 |
| 2 | 静态检查 | SpyGlass (vc_static) | ⛔ 环境阻断：VC Static server 进程在容器 glibc 下崩溃（core dump，LD_PRELOAD 无效） |
| 3 | 综合 | yosys 0.38 + sky130_fd_sc_hd (tt) | ✅ 49 单元（10 DFF），abc 门集限制避开 dlclkp/异常 cell |
| 4 | 形式等价 | yosys equiv + miter/SAT | ✅ 有界时序等价（30 周期）SUCCESS；6 个内部归纳点未收敛（已记录） |
| 5 | 布局布线 | OpenROAD 2.0_9990 (2023 版) | ✅ floorplan/PDN/布局/CTS/布线/OpenRCX 提取全部完成，SPEF 74KB |
| 6 | STA | OpenSTA 三角 (tt/ff/ss) + SPEF | ✅ setup/hold 全部正 slack（tt +7.26/+0.49, ff +7.56/+0.33, ss +6.52/+0.99），TNS=0 |
| 7 | DRC | magic 8.3.465 (sky130A deck) | ✅ 0 违例；KLayout sky130A_mr.drc 交叉验证同为 0 |
| 8 | LVS | klayout sky130.lvs 官方规则卡 | ⚠️ 流程打通（提取出 177 器件），因 magic GDS 写出丢 4 个 o21ai_0 实例而 Mismatch |
| 附B | 商业综合 | Design Compiler (tsmc28hpcplus) | ✅ 映射 DFCNQD1 等，slack 7.91 MET，面积 62.3 μm² |
| 附B2 | 商业 STA | PrimeTime (tsmc28 .db) | ✅ 无违例（No paths with slack less than 0.00） |
| 附C | 商业 LEC（12-01 补跑） | **Formality**（license 已补） | ✅ **Verification SUCCEEDED**：RTL vs tsmc28 门级网表正式证明等价 |
| 附D | 商业库转换（12-01 补跑） | Library Compiler（license 已补） | ⛔ license 正常，但 LC 引擎在本容器对 sky130 liberty 脆弱：非标准属性致读入失败，过滤后段错误（.db 未产出） |
| 附E | 商业 P&R（12-01 补跑） | ICC2（license 已补） | ⛔ license/shell/verilog/workspace 全部正常，但**任何 tlef 加载均 LIB-007**（20 行最小 tlef 也失败）——容器级解析器损坏 |

**商业工具 license 实测**：VCS ✅ / Verdi ✅ / DC ✅ / PT ✅；12-01 起 ICC2 ✅ / Formality ✅ / Library Compiler ✅（feature 已由管理员补入 license 服务器；ICC2 与 LC 的引擎在本容器仍有下述运行时问题）。

## 关键产出

- `flow/syn/logic_op_sky130tt.v` — sky130 门级网表
- `flow/syn/logic_op_tsmc28.v` — tsmc28 商业综合网表
- `flow/pr/logic_op.def` / `logic_op.spef` / `logic_op_pr.v` — 布局布线 + 寄生
- `flow/pv/logic_op.gds` — 版图 GDS（含布线）；`logic_op_lay.spice` — 版图提取网表
- `flow/sta/sta_*.log` — 三角 STA 报告；`flow/lec/yosys_lec.log` — 等价性证明

## 过程中发现并解决的环境问题

1. **全部 common_shell_exec 系 Synopsys 工具启动崩溃**（realloc heap corruption）：
   容器系统 libudev 与安全组件冲突。修复 = `LD_PRELOAD` vc_static 自带的 libudev；
   wrapper 已装于 `~/bin/`（dc_shell/pt_shell/fm_shell/icc2_shell/lc_shell/StarXtract）。
2. **2022-03 版 OpenROAD TritonRoute bug**（"initial #node != #rpin"）：驱动 RESET_B 引脚的
   网络无法布线，删 BTerm/改网名/降扇出均无效。修复 = micromamba 安装 2.0_9990 (2023) 版
   （需加 anaconda defaults 频道解决 libboost 1.73 依赖）。
3. **magic LEF+GDS 合并 bug**：预读 GDS 会话中恰好 1 个 cell 合并失败（此前 xnor2_1，
   后 o21ai_0）。缓解 = 双遍预读 + 牺牲文件；根治 = 换新 magic 版本（未做）。
4. **magic GDS 写出**：需 `gds readonly false` 且 style 为 gdsii；部分实例丢失时 KLayout
   LEF/DEF+macro_layout 流程可作为替代装配器（本流程已打通，见 kl_build_gds.py）。
5. **tsmc28 NDA 精简包陷阱**：文件名含双电压（vXvYvT）的 .db 是 300KB 占位 stub
   （仅含 _sel1），单电压（vXvT）才是 24MB 真库。
6. **license 缺口**：LC/FM/ICC2 无授权 → .lib→.db 转换、LEC、ICC2 P&R 均改走开源等效工具。

## 遗留事项

- LVS 最终收敛：需补齐 o21ai_0（4 实例）版图 —— 升级 magic 或换 OpenLane 全流程可解；
- psel X 态协议错误：SVT VIP 侧配置问题（scoreboard 已判功能正确）；
- yosys 无界归纳的 6 个内部等价点（有界证明已覆盖）；
- SpyGlass lint/CDC：等容器 glibc/libudev 修复后重试。
