# v0.2.0（集成单窗口版）

## 变化

- **单窗口集成 GUI**：FluxScope 的 Rust/Tauri 后端 + 示波器 UI 与 NeoKeil 调试面板合并为一个应用
  （`X-HiBer-DebugStudio.exe`）。调试面板在窗口右侧内嵌打开，不再是第二个程序/浏览器页面。
- **无终端**：主程序 `windows_subsystem = windows`；调试 sidecar 由 Rust 后端以
  `CREATE_NO_WINDOW` + `--hide-console` 拉起，所有组件均不显示控制台。
- **Rust 后端管理 sidecar**：`neokeil_start/stop/status` 命令，应用启动约 0.8s 后自动就绪，
  退出时自动结束子进程。
- **VS Code 插件 v0.1.2**：激活时在“输出”面板注册 **NeoKeil Debug** 通道（记录启动参数/停止/错误），
  新增命令“NeoKeil: 显示输出日志”。
- 发布物：
  - `X-HiBer-DebugStudio_0.2.0_x64-setup.exe`（NSIS 单文件安装器，含 sidecar）
  - `X-HiBer-DebugStudio-0.2.0-win64.zip`（便携：主程序 + `neokeil-debug.exe`）
  - `xh-neokeil-debug-0.1.2.vsix`

## 已验证

- 调试链路（F407ZG + ST-Link V3，OpenOCD 与官方 ST-LINK_gdbserver）：
  断点/单步/结构体与类成员树/实例查询/寄存器/内存/调用栈；
- NeoKeil sidecar：`--hide-console`、ready 行协议、HTTP/MCP 两种接口；
- VS Code 扩展：安装/卸载、激活注册输出通道。

## 说明

- Rust 后端无法在无 Rust 工具链的机器上本地构建：FluxScope 集成版由 GitHub Actions
  （`windows-latest`）构建，工作流会下载 NeoKeil v0.1.2 资产作为 sidecar 一并打包。
- Tauri 依赖系统 WebView2（Windows 10/11 一般已预装）。
# v0.2.0（单窗口集成版，硬件实测）

## 集成形态

- 一个 Tauri 窗口：FluxScope 波形/分析 UI + 底部停靠的 NeoKeil 调试面板；
- 调试面板为**底部堆叠**布局：右侧读值抽屉保持完整可见，波形区只缩放高度；
- 面板顶部边缘可**拖拽调高**（180px–78% 窗口高度），高度记忆；
- 调试面板**深色主题**，与主界面一致；
- 后端管理：Rust 侧 `neokeil_start/stop/status` 隐藏拉起 sidecar（无终端），退出自动结束。

## 硬件实测（2026-12-01，STM32F407ZGT6 + ST-Link V3）

在集成 GUI 内完成真实调试：

| 步骤 | 结果 |
|---|---|
| 连接（OpenOCD 12、ST-Link V3、3.25V） | 停在 `main.cpp:76 demo_step` |
| `demo_step` 断点命中 | `breakpoint-hit`，`main.cpp:77` |
| `g_counter` | 0 → 单步后 1 |
| `g_ctrl` 成员树 | kp=2, ki=0.1, kd=0.01, state=1, target=0.5 |
| 内存 0x20000000 | `a5a5a5a5 0000803e 0000c03f 01000000`（与固件初值一致） |
| 截图 | docs/img/studio-hardware.png |

## VS Code（扩展 v0.1.4）

- 命令 **NeoKeil: 打开左右工作区**：主编辑区左 FluxScope、右 Debug 两个可拖动编辑区（默认左右分页）；
- **Run & Debug 区新增“NeoKeil 监视”视图**：连接信息（端口/状态/停点）、固定监视表达式实时值、
  打开调试/FluxScope/左右工作区的开关；
- 激活即注册输出通道 **NeoKeil Debug**，记录启动参数/停止/错误。

## 发布物

- `X-HiBer-DebugStudio_2.0.0_x64-setup.exe`：单文件 NSIS 安装器（含 sidecar）
- `X-HiBer-DebugStudio-0.2.0-win64.zip`：便携版（主程序 + sidecar + vsix）
- `xh-neokeil-debug-0.1.4.vsix`
# v0.2.1

- 调试面板恢复**右侧纵向停靠**（更适合纵向 GDB 面板），可拖拽左边缘调宽，宽度记忆；
- 变量监视升级：**可折叠树形结构**（▸/▾ + 分支线）、**表头（名称/类型/值）对齐**、
  **双击修改值**、只读自动标记 🔒、值变化高亮、监视列表持久化、**刷新率 200ms–2s 可选**、**界面中文化**；
- 调试面板深色配色统一；
- sidecar 升级 0.1.6；VS Code 扩展 0.1.6（自动发现 bridge 端口）。

硬件实测（F407ZG + ST-Link V3）：断点命中 `demo_step`，`g_ctrl`/`g_demo` 树展开、
`g_ctrl.target` 写入 0.75 后回读一致，内存与寄存器读取正常。
# v0.2.3

- 调试面板**分两页**：
  - **监看**：变量监视 / 寄存器 / 内存 / 调用栈 / 控制台 / 断点 / 实例，全部页签化、占满面板；
  - **连接设置**：ELF/GDB/模式/服务器命令/目标/复位 + 连接·检测·断开会话 + 状态摘要；
  连接表单不再常驻占用监看空间，页面选择记忆。
- 断点与实例从左侧栏并入监看页签，窄面板下不再挤压监视树。
- sidecar 0.1.8；VS Code 扩展 0.1.8。