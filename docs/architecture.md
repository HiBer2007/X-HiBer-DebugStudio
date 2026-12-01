# 架构

```
┌────────────────────────── X-HiBer Debug Studio（单窗口 Tauri 应用） ──────────────────────────┐
│                                                                                              │
│  WebView2（FluxScope ui/）                                                                   │
│  ┌───────────────────────────────┐   ┌──────────────────────────────────────────────────┐  │
│  │ 示波器 / 分析 / 控件（原生 UI）│   │ Debug 面板（右侧 iframe）                          │  │
│  │ JustFloat / FireWater / CSV    │   │ 断点 / 单步 / 变量树 / 实例 / 寄存器 / 内存 / 栈  │  │
│  └───────────────────────────────┘   └───────────────┬──────────────────────────────────┘  │
│                                                       │ HTTP(127.0.0.1:<port>)              │
│  Rust 后端（Tauri commands）                          ▼                                      │
│  ┌───────────────────────────────┐   ┌──────────────────────────────────────────────────┐  │
│  │ FluxScope 引擎 / MCP / 文件    │   │ neokeil-debug.exe（sidecar，隐藏窗口）            │  │
│  │ neokeil_start/stop/status ────┼──▶│ GDB/MI ─▶ gdb ─▶ OpenOCD / ST-LINK_gdbserver      │  │
│  └───────────────────────────────┘   └──────────────────────────────────────────────────┘  │
└──────────────────────────────────────────────────────────────────────────────────────────────┘

VS Code 插件（xh-neokeil-debug.vsix）
└─ webview（同一套 NeoKeil UI）── fetch ──▶ 扩展拉起的 neokeil-debug.exe（无终端）
   输出面板注册 “NeoKeil Debug” 通道
```

## 关键点

| 点 | 实现 |
|---|---|
| 单窗口 | Tauri 主窗口内 `#nkd-panel` 底部堆叠 + `iframe` 指向 sidecar 的 HTTP UI（深色 `?theme=dark`） |
| 布局 | `.workspace-body` 中把 `.pages-host` 包进 `.main-col`，调试面板作为其下子项；右侧读值抽屉是独立 flex 项，始终完整可见 |
| 调高 | 面板顶部 6px 拖拽条，180px–78% 窗口高度，高度写入 localStorage |
| VS Code | 扩展在主编辑区开两个 webview（One/Two），Run & Debug 区提供 webview 视图：连接信息、固定监视、打开两个面板的开关 |
| 无终端 | 主程序 `windows_subsystem = windows`；sidecar 用 `CREATE_NO_WINDOW` + `--hide-console` 启动 |
| Rust 后端职责 | 复用 FluxScope 引擎；新增 `neokeil_start/stop/status`，管理子进程生命周期（退出时 kill） |
| sidecar 查找 | 主程序同目录 `neokeil-debug.exe`；开发态回退到 `K:/Hardware/X-HiBer-NeoKeilDebug/build/` |
| 打包 | `bundle.externalBin = binaries/neokeil-debug`（CI 下载 v0.1.2 资产并重命名带 target triple） |
| 调试协议 | sidecar 暴露 `POST /api/rpc`（UI 用）与 `POST /mcp`（AI 用）；同源 CORS 允许 `*` |
| VS Code 输出 | `createOutputChannel("NeoKeil Debug")` 在激活时创建，记录启动参数/停止/错误 |

## 与旧版差异（v0.1.x）

- 旧版把 NeoKeil 当独立浏览器页面 + 独立进程，与 FluxScope 是两个 GUI；
- v0.2.0 起合并为单一 Tauri 窗口：scope UI 与 debug 面板同窗（底部堆叠、可调高、深色），
  sidecar 由 Rust 后端隐藏管理；
- 发布物为单文件 NSIS 安装器（含 sidecar）与便携 zip（exe + sidecar）；
- `--open-debug` 启动参数可用于固定布局/自动化（Rust 侧 eval 展开面板）。
