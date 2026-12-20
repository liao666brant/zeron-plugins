# Google Antigravity ACP

这个目录包含一个透明的 Antigravity ACP 启动适配器和 ACP v1 校验工具。

适配器默认启动命令如下。

```text
agy acp --process-per-session
```

Google 文档规定 `agy acp` 通过标准输入和标准输出传输 JSON-RPC。适配器不解析、不修改、不缓存任何 ACP 消息，只转发子进程的标准输入、标准输出和标准错误。认证、权限、提问、会话和工具调用仍由 Antigravity CLI 与 ACP 客户端处理。

## 使用条件

1. 安装包含 ACP 的 Antigravity CLI。
2. 执行 `agy acp --help` 确认 ACP 命令可用。
3. 使用 `agy` 完成登录，或使用 `agy acp --login` 完成个人 Google 账号登录。
4. 在 ACP 客户端中把启动脚本注册为自定义 Agent。Windows 使用 `bin/antigravity-acp.cmd`，Linux 或 macOS 使用 `bin/antigravity-acp`。客户端不能直接执行脚本时，使用 `node` 加 `bin/antigravity-acp.mjs`。

Windows 配置示例如下。

```json
{
  "agent_servers": {
    "Antigravity (Zeron adapter)": {
      "type": "custom",
      "command": "C:/path/to/zeron-plugins/antigravity-acp/bin/antigravity-acp.cmd"
    }
  }
}
```

Zed 和 JetBrains 的完整示例分别在 `examples/zed-settings.json` 与 `examples/jetbrains-acp.json`。配置中的路径必须替换为本机绝对路径。

## 命令覆盖

默认命令是 `agy`，默认参数是 `acp --process-per-session`。需要使用绝对路径时设置 `ANTIGRAVITY_COMMAND` 或 `AGY_COMMAND`。需要覆盖参数时设置 JSON 字符串数组 `ANTIGRAVITY_ACP_ARGS`。

```text
ANTIGRAVITY_COMMAND=C:/Tools/antigravity.exe
ANTIGRAVITY_ACP_ARGS=["acp","--process-per-session","--disable-telemetry"]
```

Windows 下也可以把命令设置为 `.cmd` 或 `.bat` 文件。适配器只在这种情况下使用系统命令解释器，其他命令保持直接启动。

适配器不会自动加入 `--dangerously-skip-permissions`，也不会读取或上传凭据。

## ACP 校验

校验工具启动同一个适配器，发送 ACP v1 `initialize`，验证协议版本、Agent 信息和能力字段，然后结束进程。

```powershell
node .\bin\check-acp.mjs
```

校验工具要求 Agent 的标准输出每行都是 JSON-RPC。标准错误只用于显示诊断信息。它不会伪造权限批准，也不会自动完成认证。

## 与 Zeron 插件的关系

Zeron 插件 API 可以添加 UI、运行受允许的命令和监听 Agent 事件，但不能注册新的 ACP Harness，也不能把一个插件进程接入 Zeron 的 ACP stdin/stdout 管道。因此这个目录中的脚本是独立的 ACP 启动适配器，不能仅靠安装 Zeron 插件就替换 Zeron 内建的 Antigravity 提供方。

在 Zeron 中使用它需要通过 ACP Registry 的“添加自己的 Agent”注册脚本。直接将插件安装到 Zeron 后不会添加标题栏入口，也不会偷偷启动外部进程。

## 规范依据

- Google Antigravity ACP 文档 <https://antigravity.google/docs/cli/acp/>
- Google IDE ACP 文档 <https://antigravity.google/docs/ide/extensions/acp/>
- Agent Client Protocol v1 初始化 <https://agentclientprotocol.com/protocol/v1/initialization>
- Agent Client Protocol v1 工具调用和权限 <https://agentclientprotocol.com/protocol/v1/tool-calls>
