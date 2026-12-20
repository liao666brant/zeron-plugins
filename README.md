# Zeron 插件

本仓库保存可安装到 Zeron 的独立插件。每个插件目录包含 `zeron-plugin.json`、入口脚本、SDK 副本和图标，可以单独复制到 Zeron 数据目录的 `plugins/`。

## 插件

| 目录 | 功能 |
| --- | --- |
| `antigravity-acp` | 透明转发官方 `agy acp --process-per-session`，提供 ACP 校验和 Zeron 自定义 ACP 注册说明 |
| `agent-quota` | 在标题栏直接显示各个 Agent 的 5 小时和每周额度，点击后查看完整额度窗口 |

## 安装

开发时使用 Zeron 的 `create_plugin` 创建插件目录，再编辑目录中的文件，Zeron 会在保存时重新签名并热加载。已安装插件不要直接覆盖其目录，否则完整性校验会将插件标记为 tampered。分享或迁移时使用 Zeron 的 `export_plugin` 生成 `.zeron-plugin`，再通过插件设置或 `install_plugin` 安装。

Antigravity 插件的 ACP 入口在 `antigravity-acp/bin/`。在 Zeron 的“添加自己的 Agent”中，Windows 使用 `antigravity-acp/bin/antigravity-acp.cmd`，Linux 或 macOS 使用 `antigravity-acp/bin/antigravity-acp`。客户端不能直接执行脚本时，使用 `node` 加 `antigravity-acp/bin/antigravity-acp.mjs`。入口继承标准输入、标准输出和退出码，ACP 数据由官方 `agy acp` 处理。

## 本地检查

```text
jq empty antigravity-acp/zeron-plugin.json
jq empty agent-quota/zeron-plugin.json
git diff --check
```
