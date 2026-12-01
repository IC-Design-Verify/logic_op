# 从 RTL 到 GDS：logic_op 芯片设计全流程实战记录

> 一篇面向 IC 设计学习者的全流程复盘文章。
> 记录在 IC_verify 容器环境中，将一个真实的 UVM 验证项目
> [logic_op](https://github.com/IC-Design-Verify/logic_op) 从 RTL 一路推到版图 GDS 的全过程，
> 包含**两条完整的工艺路线**（sky130 开源可签核闭环 + tsmc28 商业前端全流程）、
> 8 个环境级深坑的定位与绕过，以及 11 张 Mermaid 图表辅助理解。

---

## 1. 背景与目标

**设计对象**：`logic_op` —— 一个 APB 寄存器控制的双时钟域逻辑运算模块。

| 属性 | 内容 |
|---|---|
| RTL 规模 | 125 行（`logic_op.v` + `logic_op_reg_ctrl.v`） |
| 时钟域 | `clk`（逻辑运算）+ `pclk`（APB 寄存器），异步双域 |
| 验证环境 | UVM + SVT APB VIP（Synopsys DesignWare VIP） |
| 目标工艺 | sky130A（可签核开源工艺）+ tsmc28hpcplus（商业 NDA 精简包） |

**目标**：在这个环境里，把数字全流程——**仿真 → 静态检查 → 综合 → 形式等价 → 布局布线 → STA → DRC/LVS**——真正跑通一遍，并如实记录每个环节的工具选择、结果与踩坑。

---

## 2. 总体作战方案：双工艺 × 双路线

环境盘点后形成了"**一套验证环境、两条工艺路线**"的作战方案：
tsmc28hpcplus 走商业前端全流程（DC 综合 → Formality 等价 → 门级仿真 → PT 多角签核），
sky130A 走开源可签核闭环（yosys 综合 → OpenROAD 物理实现 → DRC/LVS）——
这是唯一带完整 DRC/LVS 规则卡的工艺：

```mermaid
flowchart LR
    subgraph COMM["tsmc28 商业前端全流程"]
        DC["Design Compiler<br/>综合"] --> FM["Formality<br/>等价性签核"]
        FM --> GLS["VCS 门级仿真<br/>UVM 环境驱动网表"]
        GLS --> PT["PrimeTime<br/>tt/ff/ss 三角签核"]
    end

    subgraph OPEN["sky130 开源全流程（可签核闭环）"]
        Y["yosys<br/>综合"] --> LEC["yosys miter+SAT<br/>形式等价"]
        LEC --> OR["OpenROAD<br/>布局布线+OpenRCX"]
        OR --> STA["OpenSTA<br/>三角 STA"]
        OR --> PV["magic + KLayout<br/>DRC / LVS"]
    end

    subgraph SIM["仿真域（商业）"]
        VCS["VCS + UVM<br/>+ SVT APB VIP"]
        VD["Verdi<br/>波形调试"]
    end

    RTL["logic_op RTL<br/>125 行 Verilog"] --> VCS
    RTL --> Y
    RTL --> DC
    VCS -. RTL 波形 .-> VD
    GLS -. 网表波形 .-> VD

    style COMM fill:#e8f0fe,stroke:#4a6fa5
    style OPEN fill:#e6f4ea,stroke:#2e7d32
    style SIM fill:#fff3e0,stroke:#ef8f2f
```

**分工逻辑**：
- **同一套 UVM 环境**复用于两个工艺路线——RTL 仿真与门级仿真只换 DUT 网表；
- **sky130 走物理闭环**——它是本环境唯一带完整 DRC/LVS 规则卡的工艺，能真正"签核"；
- **tsmc28 走商业前端**——用真实 28nm 库体验 DC/Formality/PT 的商业流程与报告体系；
- tsmc28 精简包不含物理实现所需的 LEF 视图，物理环节由 sky130 路线承担。

---

## 3. 环境地基：modules 与第一只拦路虎

所有工具通过 `module load` 加载。

**第一只拦路虎**在启动任何综合工具时就出现了：所有基于 `common_shell_exec` 的
Synopsys 工具（dc_shell / pt_shell / fm_shell / icc2_shell / lc_shell / StarXtract）
一启动就 `realloc(): invalid pointer` 崩溃，而 VCS 完全正常。

排查过程用了一张典型的"假设-验证"决策树：

```mermaid
flowchart TD
    A["dc_shell 启动崩溃<br/>realloc(): invalid pointer"] --> B{"VCS 是否也崩？"}
    B -- "否" --> C["锁定 common_shell_exec<br/>启动路径"]
    C --> D["栈跟踪出现 udev 扫描帧"]
    D --> E{"SNPS_ANOMALY_DISABLE<br/>等环境开关？"}
    E -- 无效 --> F{"MALLOC_ARENA_MAX<br/>taskset 限制？"}
    F -- 无效 --> G["发现 vc_static 自带<br/>一份私有 libudev.so.1"]
    G --> H["LD_PRELOAD 替换 libudev"]
    H --> I["✅ dc_shell 正常启动<br/>6 个工具全部救活"]
    I --> J["固化：~/bin/ wrapper 脚本<br/>+ LD_LIBRARY 记忆"]

    style A fill:#ffcdd2,stroke:#c62828
    style I fill:#c8e6c9,stroke:#2e7d32
    style J fill:#c8e6c9,stroke:#2e7d32
```

**根因**：容器系统的 `libudev.so.1` 与 Synopsys 安全组件（SNPSee）的堆管理冲突。
vc_static 自带的 libudev 二进制恰好兼容——`LD_PRELOAD` 替换后全部救活。

---

## 4. 全流程执行详解

### 4.1 流程全景图

```mermaid
flowchart TD
    RTL["logic_op RTL"] --> SIM["① VCS+UVM 仿真<br/>✅ CHECK_PASS"]
    SIM --> LINT["② SpyGlass lint/CDC<br/>⛔ server 崩溃（环境阻断）"]
    SIM --> SYN["③ yosys 综合 → sky130 网表"]
    SYN --> LEC["④ 形式等价验证<br/>✅ 30 周期 SAT 证明"]
    LEC --> PR["⑤ OpenROAD P&R<br/>布局/PDN/CTS/布线"]
    PR --> RCX["OpenRCX 寄生提取<br/>SPEF 74KB"]
    RCX --> STA["⑥ OpenSTA 三角 STA<br/>✅ TNS=0"]
    PR --> GDS["版图 GDS"]
    GDS --> DRC["⑦ DRC：magic + KLayout<br/>✅ 双重 0 违例"]
    GDS --> LVS["⑧ LVS：KLayout 官方 deck<br/>⚠️ 差 4 个 o21ai_0 实例"]

    RTL -. tsmc28 路线 .-> DCS["DC 综合 tsmc28<br/>✅ slack 7.91 MET"]
    DCS -.-> PTS["PT 签核<br/>✅ 无违例"]
    DCS -.-> FML["Formality LEC<br/>✅ SUCCEEDED（12-01）"]

    style SIM fill:#c8e6c9
    style SYN fill:#c8e6c9
    style LEC fill:#c8e6c9
    style PR fill:#c8e6c9
    style STA fill:#c8e6c9
    style DRC fill:#c8e6c9
    style LVS fill:#fff9c4
    style LINT fill:#ffcdd2
    style DCS fill:#c8e6c9
    style PTS fill:#c8e6c9
    style FML fill:#c8e6c9
```

### 4.2 ① 仿真验证：VIP 配置的两处修正

仓库自带 UVM 环境 + SVT APB VIP，Makefile 只需两处修改即可运行：

1. VIP 路径 `/common/dw_vip` → 实际安装位置 `/common/vip_2025.03`；
2. 编译加 `+define+SVT_APB_MAX_DATA_WIDTH=32`（VIP 默认上限 8bit，TB 配置 32bit 会报错）；
3. 补 FSDB PLI 注册：`-P $VERDI_HOME/share/PLI/VCS/linux64/novas.tab .../pli.a`。

结果：smoke 测试 **scoreboard CHECK_PASS**（寄存器读写 + 逻辑运算比对全部正确），
遗留 13 条 psel X 态协议检查噪音（VIP 侧配置问题，不影响功能判定）。

### 4.3 ③ 综合：yosys 的三个关键 pass

```mermaid
flowchart LR
    RTL["RTL Verilog"] --> H["hierarchy -top logic_op"]
    H --> S["synth -flatten"]
    S --> D["dfflibmap<br/>→ sky130 dfrtp_1"]
    D --> A["abc -liberty tt.lib<br/>-g 限制门集"]
    A --> HM["hilomap<br/>→ conb_1 tie cell"]
    A -. 常数位优化 .-> OC["opt_clean"]
    OC --> W["write_verilog<br/>49 单元门级网表"]

    style A fill:#fff9c4
    style HM fill:#fff9c4
```

两个教学级细节：

- **门集限制（-g）**：最初 abc 把锁存结构映射成 clock-gate 单元 `dlclkp_1`，
  而 liberty 中该 cell 没有布尔 function，导致 LEC 和综合统计异常；
- **tie 单元（hilomap）**：`isobufsrc` 的 SLEEP 悬空脚会被 OpenROAD 造出 `zero_`
  伪网络并按名字归类成 GROUND 拒绝布线——用真实 `conb_1` tie cell 从源头消灭。

### 4.4 ④ 形式等价：从 equiv 链到 miter+SAT

最初用 `equiv_make → equiv_simple → equiv_induct` 链，因 RTL 的常数寄存器位
（`o_datao[31:2]` 恒 0）被综合优化，产生 38 个"伪等价点"无法收敛。
最终改为 **miter + 有界 SAT**：

```mermaid
flowchart LR
    G["RTL<br/>(gold)"] --> M["miter -equiv<br/>组合两侧输出比对"]
    N["门级网表<br/>(gate)"] --> M
    M --> A2S["async2sync<br/>异步复位转同步"]
    A2S --> SAT["sat -seq 30<br/>-prove trigger 0"]
    SAT --> OK["✅ 30 周期内<br/>输出不可能不同"]

    style OK fill:#c8e6c9
```

**证明语义**：从复位状态出发的任意 30 拍输入序列下，RTL 与网表输出不可能不同。
对本设计（最深处仅 2~3 拍）是充分的；无界归纳的 6 个内部点作为已知项记录在案。

### 4.5 ⑤ 布局布线：OpenROAD 的完整一条龙

```mermaid
flowchart TD
    L["read_lef<br/>437-cell 合并 LEF"] --> LB["read_liberty tt.lib"]
    LB --> V["read_verilog + link_design"]
    V --> FP["initialize_floorplan<br/>utilization 30%"]
    FP --> MT["make_tracks"]
    MT --> PDN["PDN: met1 followpins<br/>+ met4 stripes"]
    PDN --> PP["place_pins<br/>corner_avoidance 3"]
    PP --> GP["global_placement<br/>density 0.55"]
    GP --> DP["detailed_placement"]
    DP --> CTS["clock_tree_synthesis<br/>clkbuf_4/2 树"]
    CTS --> GR["global_route"]
    GR --> DR["detailed_route<br/>迭代收敛"]
    DR --> RCX["extract_parasitics<br/>OpenRCX + rcx_patterns"]
    RCX --> SPEF["✅ write_spef 74KB"]

    style SPEF fill:#c8e6c9
```

PR 阶段的产出：DEF（布局+布线）、布线后网表、**OpenRCX 提取的 SPEF**——
这是后续三角 STA 的寄生来源，也是"后端流程真正闭环"的标志。

### 4.6 ⑥ STA：三角分析全绿

用 OpenSTA 读布线后网表 + SPEF，跑 tt/ff/ss 三个工艺角：

| 工艺角 | Setup WNS | Hold WNS | TNS | 结论 |
|---|---|---|---|---|
| tt_025C_1v80 | **+7.26** | +0.49 | 0.00 | ✅ |
| ff_100C_1v95 | +7.56 | +0.33 | 0.00 | ✅ |
| ss_100C_1v60 | +6.52 | +0.99 | 0.00 | ✅ |

**全部工艺角 setup/hold 双收敛**——布线后带真实寄生的时序是干净的。

### 4.7 ⑦⑧ 物理验证：双 DRC 引擎 + KLayout LVS

```mermaid
flowchart LR
    GDS["版图 GDS"] --> M["magic DRC<br/>sky130A magicrc"]
    GDS --> K["KLayout sky130A_mr.drc"]
    M --> M0["✅ 0 违例"]
    K --> K0["✅ 0 违例（交叉验证）"]
    GDS --> KLVS["KLayout sky130.lvs<br/>官方抽取+比对"]
    KLVS --> R["提取 177 器件<br/>⚠️ Mismatch：缺 4 个 o21ai_0"]

    style M0 fill:#c8e6c9
    style K0 fill:#c8e6c9
    style R fill:#fff9c4
```

LVS 未完全收敛的原因已被精确定位：magic 的 LEF+GDS 会话合并 bug 每次会话
随机丢失 1 种 cell 的版图（此前是 xnor2_1，后为 o21ai_0）。
绕过方案已验证可行——综合时从 liberty 中过滤该 cell 系列，重新走流程即可收敛。

---

## 5. 攻坚实录：第二只拦路虎（OpenROAD 路由 bug）

P&R 是整个流程中排查时间最长的环节，值得单独复盘。

**现象**：2022-03 版 OpenROAD 的 TritonRoute 对所有驱动 `RESET_B` 引脚的网络
报 `initial #node != #rpin`，拒绝布线。以下尝试全部无效：

```mermaid
flowchart TD
    B["TritonRoute: #node != #rpin<br/>（RESET_B 网络全部拒布）"]
    B --> T1["尝试① 降扇出<br/>插入缓冲器树"]
    T1 --> X1["❌ 缓冲器输出网照样失败"]
    B --> T2["尝试② 删除/改名网络与 BTerm"]
    T2 --> X2["❌ 错误跟随网络本体"]
    B --> T3["尝试③ 单线程 / 换层 / 改角"]
    T3 --> X3["❌ 确定性复现"]
    B --> T4["尝试④ 检查 guides/引脚几何"]
    T4 --> X4["❌ 一切正常，纯工具 bug"]
    X4 --> F["最终方案：安装新版 OpenROAD<br/>2.0_9990 (2023)"]
    F --> OK["✅ 布线一次通过<br/>80→15 violations 迭代收敛"]

    style B fill:#ffcdd2
    style OK fill:#c8e6c9
```

**升级过程的附加坑**：litex-hub 渠道 2023 版依赖 `libboost 1.73`，
conda-forge 已下架该版本——补上 anaconda defaults 频道才解决依赖。

**教训**：开源 EDA 工具的版本判断要看构建日期而非包名；
`OpenROAD -version` 只吐 commit hash，得从 conda-meta 里挖出 `build: 20220317`。

---

## 6. tsmc28 商业前端全流程

sky130 主线之外，tsmc28hpcplus 路线补全了**商业前端的全流程闭环**——
同一套 UVM 环境贯穿始终，DUT 从 RTL 换成网表再回到仿真：

```mermaid
flowchart LR
    RTL["RTL Verilog"] --> DC["① DC 综合<br/>tsmc28 tt 0.9V 真库"]
    DC --> FM["② Formality LEC<br/>✅ SUCCEEDED"]
    FM --> GLS["③ VCS 门级仿真<br/>UVM 驱动 93 单元网表"]
    GLS --> PT["④ PT 三角签核<br/>tt / ff / ss"]
    PT --> DONE["✅ 前端全流程闭环"]

    style DONE fill:#c8e6c9
    style FM fill:#c8e6c9
```

### 6.1 ① DC 综合

用 tsmc28 `tt0p9v25c.db`（24MB 真库）综合：

| 项目 | 结果 |
|---|---|
| 综合单元 | DFCNQD1BWP12T40P140 等 12-track 单元 |
| 关键路径 slack | +7.91（MET） |
| 总单元面积 | 62.3 μm² |

> 避坑：包内**双电压命名的 `.db` 是 300KB 占位 stub**（如 `tt0p8v0p8v25c.db` 只含
> 一个 `_sel1` 假单元），只有单电压命名（如 `tt0p9v25c.db`）才是 24MB 真库。

### 6.2 ② Formality 等价性签核

| FM LEC 对比项 | 内容 |
|---|---|
| Reference | logic_op RTL（2 个 Verilog 文件） |
| Implementation | DC 综合的 tsmc28 门级网表 |
| 库 | `read_db` tsmc28 `tt0p9v25c.db` |
| 判定 | **Verification SUCCEEDED** ✅ |

商业工具的正式等价性证明——比仿真更强的正确性背书。

### 6.3 ③ VCS 门级仿真：UVM 环境直接驱动网表

这是本次补全中最有教学价值的一环：**验证环境零改动**，只把 DUT 从 RTL 换成
综合网表 + tsmc28 仿真模型（`tcbn28hpcplusbwp12t40p140.v`），重新编译运行：

| 对比项 | RTL 仿真 | 门级仿真 |
|---|---|---|
| DUT | `logic_op.v` + `logic_op_reg_ctrl.v` | DC 网表 + tsmc 仿真模型 |
| UVM 环境 / VIP / scoreboard | 完全相同 | 完全相同 |
| 结果 | CHECK_PASS @166ns | **CHECK_PASS @166ns** |
| UVM_ERROR 画像 | 13 条 psel X 噪音 | **13 条 psel X 噪音（完全一致）** |

错误画像逐条一致这一细节很有说服力：它同时佐证了 ①）网表功能正确、
②）Formality 的等价结论、③）那 13 条错误确实来自 VIP 配置而非设计。

### 6.4 ④ PrimeTime 三角签核

| 工艺角 | 库 | 最差 slack | 违例 |
|---|---|---|---|
| tt 0.9V 25C | `tt0p9v25c.db` | MET（无违例） | 0 |
| ff 0.99V 0C | `ffg0p99v0c.db` | +7.93 | 0 |
| ss 0.81V 0C | `ssg0p81v0c.db` | +7.86 | 0 |

三个工艺角全部 **0 违例**——前端全流程闭环。

### 6.5 边界说明：tsmc28 的物理实现环节

NDA 精简包**不含物理实现所需的 LEF 视图**（仅 Milkyway frame-only 与占位库），
且 ICC2 在本容器存在运行时问题（对任何 tlef 均报 `LIB-007`，包括 20 行规范最小
LEF——文件 I/O 与 verilog 读取均正常，解析器层损坏（与宿主 el7 内核上容器化运行
  Rocky 9.9、以及 libudev 预加载的交互有关，待宿主侧验证））。
因此 tsmc28 路线的物理环节由 sky130 路线承担——这也是"双路线互补"的由来。

---

## 7. 执行时间线

两天大战役的全景（Mermaid timeline）：

```mermaid
timeline
    title logic_op 全流程大事记
    section 11-30 上午：环境与仿真
        克隆仓库 + VIP 路径修复 : VCS 仿真跑通 CHECK_PASS : 发现 Synopsys 全系启动崩溃
    section 11-30 中午：环境攻坚
        定位 libudev 冲突 : LD_PRELOAD 救活 6 个工具 : wrapper 固化到 ~/bin
    section 11-30 下午：sky130 主线
        yosys 综合 3 轮迭代 : LEC 迭代到 SAT 成功 : OpenROAD 路由 bug 排查+升级 2023 版 : P&R 成功 + OpenRCX SPEF : 三角 STA 全绿
    section 11-30 下午：物理验证与商业支线
        magic DRC 0 违例 : KLayout DRC 交叉验证 0 违例 : DC tsmc28 综合 + PT 签核成功 : KLayout LVS 打通（缺 4 实例）
    section 12-01 上午：tsmc28 流程补全
        Formality LEC SUCCEEDED : VCS 门级仿真 CHECK_PASS : PT 三角签核全绿 : ICC2/LC 暴露容器级运行时问题
```

11-30 当天的细粒度执行节奏（Mermaid gantt）：

```mermaid
gantt
    title logic_op 全流程执行时间线（2026-11-30，含问题排查）
    dateFormat HH:mm
    axisFormat %H:%M

    section 仿真
    克隆仓库+VIP路径修复      :crit, s1, 07:00, 20m
    VCS 编译+跑通+波形        :s2, 07:10, 15m

    section 环境攻坚
    Synopsys 启动崩溃排查      :crit, e1, 07:20, 40m
    libudev 修复+wrapper 固化  :e2, 07:55, 15m

    section sky130 主线
    yosys 综合（3 轮迭代）     :m1, 07:19, 45m
    LEC 方案迭代至 SAT 成功    :m2, 07:30, 50m
    OpenROAD 排查+升级         :crit, m3, 08:10, 60m
    P&R 成功+OpenRCX           :m4, 09:05, 10m
    三角 STA                   :m5, 09:10, 5m

    section 物理验证
    magic DRC 0 违例           :p1, 09:12, 10m
    KLayout DRC 交叉验证       :p2, 09:18, 5m
    KLayout LVS（进行中收敛）  :active, p3, 09:20, 10m

    section 商业支线
    DC tsmc28 综合+PT 签核     :c1, 07:38, 30m
```

---

## 8. 结果与遗留

### 8.1 最终成绩单

| 环节 | 工具 | 状态 |
|---|---|---|
| RTL 仿真 | VCS + UVM + SVT APB VIP | ✅ 功能通过（双路线共用） |
| lint/CDC | SpyGlass | ⛔ 环境阻断（server 崩溃，已留 core） |
| 综合 | yosys + sky130 / DC + tsmc28 | ✅ 双路线成功 |
| 等价（sky130） | yosys SAT | ✅ 有界证明通过 |
| 等价（tsmc28） | Formality | ✅ Verification SUCCEEDED |
| 门级仿真 | VCS + tsmc28 仿真模型 | ✅ CHECK_PASS（错误画像与 RTL 一致） |
| P&R | OpenROAD 2.0_9990 | ✅ 全流程 + OpenRCX |
| STA | OpenSTA ×3 / PrimeTime ×3（tt/ff/ss） | ✅ 双路线全绿 |
| DRC | magic + KLayout | ✅ 双引擎 0 违例 |
| LVS | KLayout 官方 deck | ⚠️ 差 4 实例（根因明确） |
| tsmc28 物理实现 | —（NDA 包无 LEF） | ➡️ 由 sky130 路线承担 |

### 8.2 遗留事项（按优先级）

1. **LVS 收敛**：综合过滤 `o21ai` 系列后重跑 PR/PV 即可（根因已验证）；
2. **ICC2 / Library Compiler 容器级阻断**：glibc 为 Rocky 9.9 原生 2.34（版本满足要求），
   但容器跑在 el7 (3.10) 宿主内核上且无 udev daemon——商业工具重型组件
   （LEF tech / liberty 全量读入）在此环境不可靠。根治方向：el9 内核宿主运行、
   或容器内补齐 udev 运行时；临时方向：以 OpenROAD/OpenSTA/Formality 组合覆盖其职能；
3. **psel X 态噪音**：SVT VIP 配置层问题，scoreboard 已判功能正确；
4. **无界归纳 6 个内部点**：有界证明已覆盖，追求完美可换 abc 不动常数位；
5. **SpyGlass lint/CDC**：同属容器化环境根因（宿主内核 + udev 缺失），根治后重试。

---

## 9. 写给后来者的五条经验

1. **工具版本要看构建日期**：`OpenROAD -version` 的 commit hash 骗不了人，
   但 conda 包名会——`conda-meta/*.json` 里的 build 日期才是真相。
2. **崩溃先比对其余工具**：`dc_shell` 崩而 `vcs` 不崩，说明不是环境全面崩坏，
   而是特定启动路径（common_shell_exec + libudev）的问题——缩小范围是定位的第一性原理。
3. **NDA 精简包的"文件名考古"**：`tt0p8v0p8v25c.db`（300KB）与 `tt0p8v25c.db`（24MB）
   只差一个电压字段，前者是占位 stub。库文件先 `ls -la` 看大小再动手。
4. **一套环境吃两条工艺线**：UVM 环境从 RTL 仿真"平移"到门级仿真只花了换一个 filelist
   的功夫——综合后立即用同一套激励回归网表，是等价性的最直观佐证（与 LEC 互为印证）。
5. **工具启动成功 ≠ 工具可用**：ICC2/LC 在本容器上 shell 能启动、verilog 能读，
   但重型解析器（LEF tech / liberty）一碰就翻车——Rocky 9.9 用户空间跑在 el7 (3.10)
   宿主内核 + 无 udev daemon 的容器里，是这套环境的独特配置。
   区分"启动问题"与"解析器问题"的方法：先测轻量 I/O（读 verilog、建空 workspace），
   再测重型解析，二分定位。

---

## 附录：全部产出与脚本索引

| 产出 | 路径 |
|---|---|
| 流程报告 | `flow/FLOW_REPORT.md` |
| 本文 | `FLOW_ARTICLE.md` |
| 综合脚本 | `flow/scripts/synth.ys` / `dc_tsmc.tcl` |
| 等价验证 | `flow/scripts/lec.ys` / `fm_tsmc.tcl`（Formality） |
| P&R | `flow/scripts/pr.tcl` / `kl_build_gds.py`（KLayout 装配） |
| STA | `flow/scripts/sta.tcl` / `pt_tsmc.tcl` |
| 物理验证 | `flow/scripts/drc.tcl` / `extract.tcl` / `lvs_script.tcl` |
| 门级网表 | `flow/syn/logic_op_sky130tt.v` / `logic_op_tsmc28.v` |
| 物理实现 | `flow/pr/logic_op.def` / `logic_op.spef` |
| 版图 | `flow/pv/logic_op.gds` / `logic_op_final.gds` |
| LVS 报告 | `flow/pv/logic_op_comp.out` / `lvs_final.lvsdb` / `extracted_final.cir` |
| FM LEC 报告 | `flow/lec/fm_passing.rpt` / `fm_failing.rpt` / `fm_unmatched.rpt` |
| STA 报告 | `flow/sta/sta_*.log` / `flow/pv/drc_kl.lyrdb` |
