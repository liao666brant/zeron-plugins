# Zeron 插件

本仓库保存可安装到 Zeron 的独立插件。每个插件目录包含 `zeron-plugin.json`、入口脚本、SDK 副本和图标，可以单独复制到 Zeron 数据目录的 `plugins/`。

## 插件

| 目录 | 功能 |
| --- | --- |
| `antigravity-acp` | 透明转发官方 `agy acp --process-per-session`，提供 ACP 校验和 Zeron 自定义 ACP 注册说明 |
| `agent-quota` | 在标题栏直接显示各个 Agent 的 5 小时和每周额度，点击后查看完整额度窗口 |

## 安装

### 本地开发或直接安装

将需要的插件目录复制到当前 Zeron 数据目录的 `plugins/<id>/`，其中 `<id>` 使用插件清单中的目录名。复制完成后为插件签名并检查完整性：

```text
zeron plugin sign "<Zeron 数据目录>/plugins/<id>"
zeron plugin verify "<Zeron 数据目录>/plugins/<id>"
```

`sign` 使用当前用户签名插件，`verify` 检查签名和文件是否被修改。Zeron 首次加载插件时会按提示请求权限。开发新插件时也可以先执行 `zeron plugin new <id>` 创建已签名目录，再将本仓库文件复制进去并重新签名。修改已安装插件后需要重新签名，直接覆盖已签名目录会触发 `tampered` 状态。

### 导出发行版

已安装并验证的插件可以导出为安装包：

```text
zeron plugin export agent-quota --to "<输出目录>/agent-quota-0.1.0.zeron-plugin"
zeron plugin export antigravity-acp --to "<输出目录>/antigravity-acp-0.2.2.zeron-plugin"
```

将导出的 `.zeron-plugin` 文件作为 GitHub Release 资产发布。一个 Release 只放置一个插件包，避免安装器无法区分多个插件。版本更新时提高插件清单中的 `version`，重新导出并发布新的 Release。

### 从发行版安装

在 Zeron 的“设置 → 插件 → 安装…”中粘贴对应的 GitHub Release 链接，或在聊天中调用 `install_plugin`：

```json
{
  "url": "https://github.com/liao666brant/zeron-plugins/releases/tag/agent-quota-v0.1.0"
}
```

当前发行版链接如下。

| 插件 | Release |
| --- | --- |
| `agent-quota` | <https://github.com/liao666brant/zeron-plugins/releases/tag/agent-quota-v0.1.0> |
| `antigravity-acp` | <https://github.com/liao666brant/zeron-plugins/releases/tag/antigravity-acp-v0.2.2> |

也可以直接提供 Release 中对应的 `.zeron-plugin` 资产链接。Zeron 会校验包内签名后安装，并在需要时请求插件权限。

Antigravity 插件的 ACP 入口在 `antigravity-acp/bin/`。在 Zeron 的“添加自己的 Agent”中，Windows 使用 `antigravity-acp/bin/antigravity-acp.cmd`，Linux 或 macOS 使用 `antigravity-acp/bin/antigravity-acp`。客户端不能直接执行脚本时，使用 `node` 加 `antigravity-acp/bin/antigravity-acp.mjs`。入口继承标准输入、标准输出和退出码，ACP 数据由官方 `agy acp` 处理。

## 本地检查

```text
jq empty antigravity-acp/zeron-plugin.json
jq empty agent-quota/zeron-plugin.json
git diff --check
```
