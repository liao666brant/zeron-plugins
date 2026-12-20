# Agent 额度

这个插件在 Zeron 标题栏直接显示每个已接入 Agent 的图标、5 小时剩余额度和每周剩余额度。点击标题栏额度区域后，弹窗会显示每个账户的完整额度窗口、剩余额度和预计重置时间。

在“设置 → 插件 → Agent 额度”中可以分别开启或关闭 Codex、Antigravity、Claude Code、Gemini CLI、Cursor、Devin、Grok、Hermes、OpenCode、Pi、Muse、FX、OMP、ACP Agent、Zeron 和其他 Agent 的显示。开关同时作用于标题栏和额度弹窗，默认全部开启。

插件使用 `zeron.usage_refresh` 和 `zeron.usage` 读取 Zeron 宿主账户，并通过官方 `agy usage --output-format text` 读取 Antigravity ACP 的额度。插件不访问 Google 私有接口，也不读取凭据。命令由 Antigravity CLI 自己完成认证和额度刷新。

## 权限

- `ui.add` 用于添加标题栏图标和额度弹窗。
- `usage.read` 用于读取和刷新 Agent 账户额度。
- `commands` 用于运行已允许的 `agy` 官方 CLI。

## 支持范围

弹窗展示 Zeron `usage` 接口返回的账户，并单独显示 `agy usage` 返回的 Antigravity 额度。其他自定义 ACP Agent 只有在 Zeron 宿主或对应官方 CLI 提供额度记录时才会显示额度。
