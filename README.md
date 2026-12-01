# X-HiBer Debug Studio

把 **FluxScope**（波形/调参示波器）与 **X-HiBer NeoKeil Debug**（Keil 风格 GDB 调试栏 + MCP）
组合成一个调试工作台：一边看波形调 PID，一边断点单步、读结构体/类实例。

| 组件 | 仓库 | 作用 |
|---|---|---|
| FluxScope（Fork） | [HiBer2007/FluxScope](https://github.com/HiBer2007/FluxScope) | JustFloat/FireWater 波形、阶跃分析、FFT、MCP |
| NeoKeil Debug | [HiBer2007/X-HiBer-NeoKeilDebug](https://github.com/HiBer2007/X-HiBer-NeoKeilDebug) | GDB 调试栏、监视、寄存器/内存、实例查询、MCP |
| 本仓库 | X-HiBer-DebugStudio | submodule 组合、一键构建、发布 |

## 发布物

- `neokeil-debug.exe`：单文件可移植调试后端（内嵌 Web UI，绑定 127.0.0.1）
- `FluxScope.exe`：集成状态胶囊的示波器
- `xh-neokeil-debug-0.1.0.vsix`：VS Code 扩展（NeoKeil 面板）
- `X-HiBer-DebugStudio-<ver>-win64.zip`：以上三件套 + 启动脚本

## 一键构建

```powershell
# 需要：CMake、MinGW-w64（或 MSVC）、Node、Rust（仅构建 FluxScope 时需要）
.\scripts\build.ps1
```

产物在 `dist/`。脚本步骤：

1. 构建 `third_party/X-HiBer-NeoKeilDebug`（CMake/Ninja，Release，静态链接）；
2. 打包 VS Code 扩展（`vsce`，把 exe 与 UI 打进 vsix）；
3. 取 `FluxScope.exe`：优先用已构建产物，其次从本 fork 的 GitHub Actions 构建下载；
4. 生成启动脚本、README、SHA256 并打 zip。

只重建其中一部分：

```powershell
.\scripts\build.ps1 -SkipFluxScope       # 只做 NeoKeil + VSIX
.\scripts\build.ps1 -SkipNeoKeil         # 只打 FluxScope 包
```

## 使用

解压 zip 后运行 `Start-DebugStudio.cmd`：

1. 启动 `neokeil-debug.exe`（默认端口 7890，`--no-start`）；
2. 启动 `FluxScope.exe`；
3. 在 NeoKeil 面板里填 ELF/gdb/模式并 Connect，在 FluxScope 里接 JustFloat 波形；
4. FluxScope 右下角胶囊显示 NeoKeil 状态（RUN/STOP/OFF）。

也可以只装 VS Code 插件：`code --install-extension xh-neokeil-debug-0.1.0.vsix`，
在命令面板执行 **NeoKeil: 连接目标**。

## 目录

```
third_party/FluxScope               # submodule（fork，含 neokeil.js 集成）
third_party/X-HiBer-NeoKeilDebug    # submodule（C++ 后端 + Web UI + MCP）
scripts/build.ps1                   # 一键构建/打包
launcher/Start-DebugStudio.ps1      # 启动器（被 build.ps1 拷进 zip）
```

## 发布

```powershell
gh release create v0.1.0 dist/*.zip dist/*.vsix --title "v0.1.0" --notes-file docs/release-notes.md
```
