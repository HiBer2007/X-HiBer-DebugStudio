# 架构

```
┌────────────────────────────── X-HiBer Debug Studio ──────────────────────────────┐
│                                                                                   │
│  FluxScope.exe (Tauri)                      neokeil-debug.exe (C++/静态)          │
│  ┌──────────────────────────┐               ┌──────────────────────────────────┐  │
│  │ JustFloat/FireWater 波形 │               │ HTTP :7890  (UI + /api/rpc)      │  │
│  │ 阶跃/FFT/滤波分析        │               │ MCP  (stdio + POST /mcp)         │  │
│  │ neokeil.js 状态胶囊 ─────┼── status ───▶ │ GDB/MI ─▶ gdb ─▶ OpenOCD/JLink   │  │
│  └──────────────────────────┘               │        └─▶ ST-LINK_gdbserver     │  │
│                                             └──────────────────────────────────┘  │
│  VS Code 插件 (xh-neokeil-debug.vsix)                                              │
│  └─ webview (同一套 UI) ── fetch ──▶ http://127.0.0.1:<port>/api/rpc               │
└───────────────────────────────────────────────────────────────────────────────────┘
```

## 进程

| 进程 | 说明 |
|---|---|
| `neokeil-debug.exe` | 单线程 HTTP 服务 + 每请求线程；持有 gdb 子进程与可选调试服务器子进程 |
| `gdb` | `--interpreter=mi3`，token 化命令队列；异步事件（`*stopped` 等）入队 |
| 调试服务器 | openocd / JLinkGDBServer / ST-LINK_gdbserver，由模式或 `--server-cmd` 拉起 |
| `FluxScope.exe` | 独立 Tauri 窗口；`neokeil.js` 每 1.5s 轮询一次状态 |

## 调试数据流

1. 浏览器/VS Code 调用 `POST /api/rpc {method, params}`；
2. `Api` 串行化后转成 GDB/MI 命令（如 `-data-evaluate-expression`、`-var-list-children`）；
3. GDB 返回结果记录，按 token 匹配回填；`*stopped` 更新会话状态与停止位置；
4. 结果转 JSON 返回，UI 轮询渲染。

## 实例查询

`-symbol-info-variables --name <regex>` 由 GDB 解析 DWARF，返回变量名/类型/文件/行号；
UI 按名称展示，点击后 `-var-create` 建立监视对象，`--all-values` 一次性取值。

## 构建

- NeoKeil：CMake 静态库 `neokeil_core` + `neokeil-debug`，Web 资源在构建期转 C++ 数组嵌入；
- FluxScope：Tauri v2，`ui/` 为纯静态资源，CI 在 windows-latest 构建；
- VSIX：`vsce package`，把 `neokeil-debug.exe` 与 `media/` 打进扩展。
