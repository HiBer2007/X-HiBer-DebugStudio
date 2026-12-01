# v0.1.0

首个组合发布：

- **neokeil-debug.exe**：Keil 风格 GDB 调试栏（单文件、内嵌 Web UI）
  - 断点、单步、Reset、寄存器、内存、调用栈、控制台
  - 结构体/类监视（`debug_var` 成员树）
  - 实例查询（`-symbol-info-variables` 按名称正则）
  - MCP：stdio + `POST /mcp`，21 个工具
  - 兼容 OpenOCD / J-Link / ST-LINK_gdbserver / 已有 gdbserver
- **FluxScope.exe**（fork）：右下角 NeoKeil 状态胶囊，点击复制地址、右键改端口
- **xh-neokeil-debug-0.1.0.vsix**：VS Code 扩展（面板 + 后端进程管理 + 设置项）
- **Start-DebugStudio.cmd**：一键启动两个程序

已知限制：

- 调试服务器（OpenOCD/J-Link/ST-LINK）需自行安装并在 PATH 或 `--server-cmd` 指定；
- 首次使用需在 NeoKeil 面板里填 ELF 与 gdb 路径；
- 实车 SWD 链路尚未在本机验证（无硬件）。
# v0.1.1

- NeoKeil 升级到 v0.1.1：**STM32F407ZGT6 + ST-Link V3 实测通过**
  - OpenOCD 与官方 ST-LINK_gdbserver 两条链路（断点/单步/成员树/实例/寄存器/内存）；
  - 修复 Windows 动态端口排除导致 OpenOCD telnet 绑定失败、连接重试无上限、C++ 成员树 public 伪节点；
  - 新增 tests/board_f407zg 测试固件与 docs/hardware-test.md。
- VSIX 同步 0.1.1。