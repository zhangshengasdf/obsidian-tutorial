# Obsidian Git 插件配置详解

## 概述

Obsidian Git 是社区插件，让 Obsidian 内置 Git 操作，支持自动同步。

## 安装

1. Obsidian → Settings → Community plugins → Browse
2. 搜索 `Obsidian Git`
3. 点击 Install → Enable

## 核心配置

### 基础设置

| 配置项 | 推荐值 | 说明 |
|--------|--------|------|
| `Auto pull on startup` | ✅ 开启 | 打开 Obsidian 时自动拉取 |
| `Auto pull interval` | `10` | 自动拉取间隔（分钟） |
| `Auto commit after file change` | ❌ 关闭 | 文件改动后自动提交（太频繁） |
| `Auto commit interval` | `10` | 自动提交间隔（分钟） |
| `Auto push after commit` | ✅ 开启 | 提交后自动推送到远程 |
| `Auto push interval` | `10` | 自动推送间隔（分钟） |
| `Auto backup on file change` | ✅ 开启 | 文件改动后自动备份（commit + push） |

### 提交消息

| 配置项 | 推荐值 | 说明 |
|--------|--------|------|
| `Commit message` | `vault: {{date}}` | 提交消息模板 |
| `Pull commit message` | `vault sync: {{date}}` | 拉取时的提交消息 |
| `Push commit message` | `vault push: {{date}}` | 推送时的提交消息 |

**模板变量**：
- `{{date}}` — 当前日期时间
- `{{files}}` — 改动的文件列表

### 界面设置

| 配置项 | 推荐值 | 说明 |
|--------|--------|------|
| `Show status bar` | ✅ 开启 | 底部显示同步状态 |
| `Show file status` | ✅ 开启 | 文件旁显示 Git 状态 |
| `Show branch in status bar` | ✅ 开启 | 显示当前分支 |

### 高级设置

| 配置项 | 推荐值 | 说明 |
|--------|--------|------|
| `Date format` | `YYYY-MM-DD HH:mm:ss` | 日期格式 |
| `Custom Git binary path` | 留空 | 自定义 Git 路径 |
| `Merge strategy` | `merge` | 合并策略 |
| `Pull strategy` | `rebase` | 拉取策略（推荐 rebase） |

## 完整配置 JSON

直接复制到 `.obsidian/plugins/obsidian-git/data.json`：

```json
{
  "autoPullOnBoot": true,
  "autoPullInterval": 10,
  "autoCommitMessage": "vault: {{date}}",
  "autoCommitAfterFileChange": false,
  "autoCommitInterval": 10,
  "autoPushAfterBackup": true,
  "autoPushInterval": 10,
  "autoBackupOnFileChange": true,
  "autoSweepMaxAge": 365,
  "autoSweepMinChanges": 10,
  "dateFormat": "YYYY-MM-DD HH:mm:ss",
  "showStatusBar": true,
  "showFileStatus": true,
  "showBranchInStatusBar": true,
  "mergeStrategy": "merge",
  "pullStrategy": "rebase",
  "defaultCommitMessage": "vault: {{date}}",
  "defaultPullCommitMessage": "vault sync: {{date}}",
  "defaultPushCommitMessage": "vault push: {{date}}"
}
```

## 快捷键配置

Settings → Hotkeys → 搜索 `Obsidian Git`：

| 命令 | 推荐快捷键 | 说明 |
|------|------------|------|
| `Git: Pull` | `Ctrl+Shift+P` | 拉取更新 |
| `Git: Push` | `Ctrl+Shift+U` | 推送 |
| `Git: Commit all changes` | `Ctrl+Shift+C` | 提交所有改动 |
| `Git: Commit staged changes` | `Ctrl+Shift+S` | 提交暂存的改动 |
| `Git: Open source control view` | `Ctrl+Shift+G` | 打开 Git 面板 |
| `Git: View history` | `Ctrl+Shift+H` | 查看历史 |

## 常用操作

### 手动同步

1. `Ctrl+Shift+P` → 输入 `Git: Pull` → 回车
2. 编辑笔记
3. `Ctrl+Shift+C` → 输入提交消息 → 回车
4. `Ctrl+Shift+U` → 推送

### 查看历史

1. `Ctrl+Shift+G` → 打开 Git 面板
2. 点击文件查看 diff
3. 点击历史按钮查看提交记录

### 解决冲突

1. Git 面板会显示冲突文件
2. 点击冲突文件 → 选择保留版本
3. 标记为已解决 → 提交

## 移动端配置

iOS / Android 的 Obsidian 移动版：

1. 插件配置会自动同步（通过 `.obsidian/plugins/obsidian-git/data.json`）
2. 建议调整：
   - `Auto pull interval`: `30`（移动端拉取间隔更长）
   - `Auto commit interval`: `30`
   - `Auto push interval`: `30`

3. 手动操作：
   - 打开 Command Palette → `Git: Pull`
   - 编辑后 → `Git: Commit all changes`
   - → `Git: Push`

## 故障排除

### 插件无法连接 Git

```
检查：
1. Git 是否安装：终端运行 git --version
2. SSH 密钥是否配置：ssh -T git@github.com
3. 远程仓库是否正确：git remote -v
```

### 自动同步不工作

```
检查：
1. 插件是否启用
2. Auto pull/push 是否开启
3. 网络连接是否正常
4. 查看 Obsidian 开发者工具（Ctrl+Shift+I）的错误信息
```

### 冲突频繁发生

```
解决：
1. 减少自动同步间隔（更频繁 pull）
2. 不同设备编辑不同笔记
3. 使用 rebase 策略而非 merge
```

## 推荐工作流

### 工作日

```
早上：
  1. 打开 Obsidian（自动 pull）
  2. 查看更新的笔记
  3. 开始编辑

工作中：
  4. 编辑笔记（自动 commit 每 10 分钟）
  5. 切换到其他应用时自动 pull

下班前：
  6. 手动 commit + push（确保所有改动同步）
```

### 周末

```
1. 手动 pull（检查是否有更新）
2. 整理笔记
3. 手动 commit + push
```
