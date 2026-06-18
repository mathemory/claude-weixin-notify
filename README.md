# claude-weixin-notify

Claude Code 任务完成后，通过 cc-connect 向微信发送通知。适用于在电脑端运行 Claude Code，希望任务结束时手机微信收到提醒的场景。

## 工作原理

Claude Code 的 Stop / StopFailure hook 触发时，调用 `cc-connect send` 向微信 ilink 机器人发送一条消息。

```
Claude Code 完成任务
    → Stop hook 触发
    → stop-notify-weixin.ps1
    → cc-connect send
    → 微信收到通知
```

## 依赖

- [cc-connect](https://github.com/chenhg5/cc-connect) — 已安装并配置好微信（ilink）通道
- Claude Code (Windows)

## 安装步骤

### 1. 安装 cc-connect

```powershell
npm install -g cc-connect
```

### 2. 配置微信通道

```powershell
cc-connect weixin setup
```

扫描终端中出现的二维码（有效期约 10 秒，需快速扫码）。

### 3. 安装为后台服务

```powershell
cc-connect daemon install --config "$env:USERPROFILE\.cc-connect\config.toml"
```

### 4. 配置 config.toml

关键配置项（`~/.cc-connect/config.toml`）：

```toml
[[projects]]
name = "my-backend"

[projects.agent]
type = "claudecode"

[projects.agent.options]
work_dir = "C:/Users/<你的用户名>/.cc-connect/workspace"
command = "C:/Users/<你的用户名>/AppData/Roaming/npm/node_modules/@anthropic-ai/claude-code/bin/claude.exe"
mode = "default"

[[projects.platforms]]
type = "weixin"
```

> **Windows 注意**：`work_dir` 必须用正斜杠或双反斜杠，且路径中不能含中文；`command` 必须指向 `claude.exe`，不能用 `claude.cmd`。

### 5. 复制 hooks 文件

将本仓库 `hooks/` 目录下的四个文件复制到 `%USERPROFILE%\.claude\hooks\`：

```
hooks/
  cc-connect-notify-on.ps1      # 开启通知
  cc-connect-notify-off.ps1     # 关闭通知
  cc-connect-notify-status.ps1  # 查看状态
  stop-notify-weixin.ps1        # Stop hook 主体（由 Claude Code 自动调用）
```

### 6. 在 Claude Code settings.json 中注册 hook

在 `%USERPROFILE%\.claude\settings.json` 中添加：

```json
{
  "hooks": {
    "Stop": [
      {
        "hooks": [
          {
            "type": "command",
            "command": "powershell -ExecutionPolicy Bypass -File \"%USERPROFILE%\\.claude\\hooks\\stop-notify-weixin.ps1\""
          }
        ]
      }
    ],
    "StopFailure": [
      {
        "hooks": [
          {
            "type": "command",
            "command": "powershell -ExecutionPolicy Bypass -File \"%USERPROFILE%\\.claude\\hooks\\stop-notify-weixin.ps1\""
          }
        ]
      }
    ]
  }
}
```

## 使用

### 开启通知

```powershell
powershell -ExecutionPolicy Bypass -File "$env:USERPROFILE\.claude\hooks\cc-connect-notify-on.ps1"
```

### 关闭通知

```powershell
powershell -ExecutionPolicy Bypass -File "$env:USERPROFILE\.claude\hooks\cc-connect-notify-off.ps1"
```

### 查看状态

```powershell
powershell -ExecutionPolicy Bypass -File "$env:USERPROFILE\.claude\hooks\cc-connect-notify-status.ps1"
```

## 已知问题（Windows）

- cc-connect daemon 的 `restart` 命令不会重新加载 ps1 脚本，需要用 `uninstall` + `install` 或直接通过 `schtasks` 重启
- `claude.cmd` 无法被 cc-connect 直接 fork/exec，必须在 config.toml 中用 `command` 字段指向 `claude.exe`
- `work_dir` 中不能包含中文字符
