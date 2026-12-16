# X-HiBer Debug Studio

**一个窗口的集成调试工作台**：FluxScope 的 Rust/Tauri 后端 + 波形分析 UI + NeoKeil GDB 调试面板，
调试后端作为 sidecar 由 Rust 后端隐藏拉起，终端不出现在任何地方。

| 组成 | 说明 |
|---|---|
| 前端 | FluxScope 的 `ui/`（示波器/分析/控件）+ 内嵌 `Debug` 面板（iframe 到 sidecar） |
| Rust 后端 | 原有 FluxScope 引擎/MCP + `neokeil_start/stop/status`，负责拉起/管理调试 sidecar |
| 调试 sidecar | `neokeil-debug.exe`（GDB/MI + Web UI + MCP），`CREATE_NO_WINDOW` + `--hide-console` |
| VS Code 插件 | `xh-neokeil-debug-0.1.2.vsix`，调试面板在编辑器内，后端无终端，输出面板注册 **NeoKeil Debug** 通道 |

## 发布物

- `X-HiBer-DebugStudio_0.2.0_x64-setup.exe`：**单文件安装器**（Tauri NSIS，含主程序与 sidecar，可安装到系统/当前用户）
- `X-HiBer-DebugStudio-0.2.0-win64.zip`：免安装便携版（`X-HiBer-DebugStudio.exe` + `neokeil-debug.exe`）
- `xh-neokeil-debug-0.1.2.vsix`：VS Code 扩展


## 界面

![集成主界面](docs/img/studio-main.png)

调试面板纵向停靠在窗口右侧（**不遮挡右侧读值抽屉**），可拖拽左边缘调宽，深色主题与主界面一致；
变量监视支持**树形折叠/展开、表头对齐、双击改值（只读自动标记 🔒）、变化高亮、刷新率可选、中文化**：

![变量监视树](docs/img/studio-watch.png)

调试面板分两页，连接表单不再常驻占空间：

**监看页**（变量/寄存器/内存/调用栈/控制台/断点/实例）
![监看页](docs/img/nk-monitor.png)

**连接设置页**
![连接设置](docs/img/nk-conn.png)

F407ZG + ST-Link V3 实测截图：

![硬件调试会话](docs/img/studio-hardware.png)
## 使用

1. 安装器安装后直接运行 **X-HiBer Debug Studio**（开始菜单/桌面）；
   或解压便携版，双击 `X-HiBer-DebugStudio.exe`（务必保持 `neokeil-debug.exe` 同目录）。
2. 顶部工具栏点击 **调试** 打开右侧调试面板（窗口内，不是第二个程序）：
   断点 / 单步 / 变量树 / 实例查询（`chassis_.*`）/ 寄存器 / 内存 / 调用栈；
3. 波形区照常接收 JustFloat/FireWater；
4. 面板地址显示在调试面板标题栏（`127.0.0.1:<port>`），MCP 工具也可直接调 `POST /mcp`。

> 调试后端随主程序一起由 Rust 侧拉起（应用启动约 0.8s 后自动就绪），不需要单独启动任何进程。

## VS Code

```powershell
code --install-extension xh-neokeil-debug-0.1.2.vsix
```

命令面板 → **NeoKeil: 连接目标**；后端由扩展进程启动（无终端），日志在
**输出 → NeoKeil Debug** 通道。

## 构建

```powershell
.\scripts\build.ps1                 # 构建 sidecar + vsix，并从 FluxScope CI 取集成版产物
.\scripts\build.ps1 -SkipFluxScope  # 只做 NeoKeil 部分
```

FluxScope 集成版（Rust）由本仓库 submodule 的 CI 构建：
下载 `X-HiBer-DebugStudio.exe`、NSIS 安装器与 sidecar。

## 目录

```
third_party/FluxScope               # submodule：集成版前端 + Rust 后端（sidecar 管理）
third_party/X-HiBer-NeoKeilDebug    # submodule：调试 sidecar + VS Code 扩展
scripts/build.ps1                   # 一键打包/校验
```

## 许可证

本项目采用 **OH IT'S HiBer'S SHIT 私有许可证（OIHS）版本 1.2**。OIHS 是私有、源码可用的许可证，不是开源许可证，不向公众授予使用许可。

除 OIHS 1.2 明确允许的情形外，任何使用均须取得单独的书面 OIHS-UAL；商业使用须取得明确允许商业使用的 UAL。官方发布的二进制发行文件可无需 UAL 用于非商业用途。贡献受 OIHS-CLA 管辖（参见 https://github.com/HiBer2007/OIHS）。

- 英文正式文本：[LICENSE](LICENSE)
- 中文译本：[LICENSE.CN](LICENSE.CN)

SPDX-License-Identifier: LicenseRef-OIHS-1.2
