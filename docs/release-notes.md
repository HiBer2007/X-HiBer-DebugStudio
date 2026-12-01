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
