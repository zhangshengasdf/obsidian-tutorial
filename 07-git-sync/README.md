# 第07章 · Git 同步笔记库（实战：免费多设备同步）⭐

> **目标**: 用 Git 管理笔记库，实现版本控制 + 多设备免费同步
> **实战项目**: 把 vault 变成 Git 仓库，配置 `.gitignore`，多设备协同
> **前置**: 第06章 LazyVim 集成 + 基础 Git 知识（见 [Git 教程](https://zhangshengasdf.github.io/git-tutorial/)）
> **预计耗时**: 3-4 小时（含实践）

---

## TL;DR

> **Git = 版本控制 + 免费同步**，替代 ¥88/年的 Obsidian Sync。
>
> 核心操作：`git init` → 配置 `.gitignore` → 私有 GitHub 仓库 → `push`/`pull` 同步。
>
> 关键排除：`.obsidian/workspace.json`、`.trash/`、缓存文件。
>
> 推荐工具：Obsidian Git 插件（自动同步）+ LazyVim fugitive（高级操作）。
>
> **如果只记一件事**：`.gitignore` 配对了，Git 同步就成功了一半。

---

## 目录

- [1. 为什么用 Git 同步笔记](#1-为什么用-git-同步笔记)
- [2. 准备工作](#2-准备工作)
- [3. 把 vault 变成 Git 仓库](#3-把-vault-变成-git-仓库)
- [4. .gitignore 配置（⭐关键）](#4-gitignore-配置-关键)
- [5. 哪些文件提交，哪些不提交](#5-哪些文件提交哪些不提交)
- [6. 分支策略](#6-分支策略)
- [7. LazyVim 里管理笔记 Git](#7-lazyvim-里管理笔记-git)
- [8. Obsidian Git 插件](#8-obsidian-git-插件)
- [9. 多设备工作流](#9-多设备工作流)
- [10. 实战：完整同步流程](#10-实战完整同步流程)
- [11. 自动化脚本](#11-自动化脚本)
- [12. 备份策略](#12-备份策略)
- [13. 隐私与安全](#13-隐私与安全)
- [14. 常见错误](#14-常见错误)
- [15. 练习题](#15-练习题)
- [16. 知识检查清单](#16-知识检查清单)

---

## 1. 为什么用 Git 同步笔记

### 1.1 同步方案对比

| 方案 | 价格 | 版本历史 | 多端同步 | 冲突处理 | 离线可用 |
|------|------|----------|----------|----------|----------|
| **Obsidian Sync** | $8/月（¥88/年） | ✅ 1年 | ✅ | ✅ 自动 | ✅ |
| **iCloud** | 免费（5GB） | ❌ | ⚠️ Apple 生态 | ❌ 经常丢 | ✅ |
| **OneDrive** | 免费（5GB） | ⚠️ 30天 | ✅ | ❌ 覆盖 | ✅ |
| **Git + GitHub** | **免费** | **✅ 永久** | **✅ 全平台** | **✅ 手动合并** | **✅** |
| **Syncthing** | 免费 | ❌ | ✅ | ❌ | ✅ |

### 1.2 Git 的核心优势

```
免费 ──────────── GitHub 私有仓库免费，无限历史
     │
版本历史 ──────── 每次 commit 都是快照，随时回滚
     │
多端同步 ──────── Mac / Linux / Windows / 手机全覆盖
     │
冲突可追溯 ────── 看到哪里冲突、为什么冲突、如何解决
     │
分支实验 ──────── 试新结构不影响主线笔记
```

### 1.3 Git 的代价

| 代价 | 说明 | 缓解方案 |
|------|------|----------|
| 学习曲线 | 需要基础 Git 知识 | 本章手把手教 |
| 手动操作 | 需要 commit/push/pull | Obsidian Git 插件自动化 |
| 冲突处理 | 同一笔记两端编辑会冲突 | 分设备编辑 + 合并策略 |
| 二进制文件 | 图片等不支持 diff | 用 Git LFS 或外部图床 |

### 1.4 什么人适合 Git 同步

- ✅ 有基础 Git 知识（或愿意学）
- ✅ 笔记库 < 5GB（GitHub 免费限制）
- ✅ 想要免费 + 版本历史
- ✅ 用 LazyVim / 终端的效率党
- ❌ 完全不想碰命令行 → 用 Obsidian Sync
- ❌ 笔记库 > 5GB 且含大量图片 → 考虑 Git LFS 或 Syncthing

---

## 2. 准备工作

### 2.1 安装 Git

```bash
# macOS（Homebrew）
brew install git

# Ubuntu / Debian
sudo apt update && sudo apt install git

# Arch Linux
sudo pacman -S git

# Windows
# 下载安装包：https://git-scm.com/download/win

# 验证安装
git --version
# git version 2.44.0
```

### 2.2 注册 GitHub

1. 访问 [github.com](https://github.com) 注册账号
2. 免费账号即可创建**私有仓库**（Private）
3. 私有仓库内容只有你自己能看到

### 2.3 配置 SSH 密钥

SSH 密钥让你无需每次输入密码：

```bash
# 1. 生成密钥（替换为你的邮箱）
ssh-keygen -t ed25519 -C "your-email@example.com"

# 一路回车，使用默认路径

# 2. 启动 ssh-agent
eval "$(ssh-agent -s)"

# 3. 添加密钥
ssh-add ~/.ssh/id_ed25519

# 4. 复制公钥
# macOS
pbcopy < ~/.ssh/id_ed25519.pub
# Linux（安装 xclip 后）
xclip -selection clipboard < ~/.ssh/id_ed25519.pub
# 手动复制
cat ~/.ssh/id_ed25519.pub
```

在 GitHub 添加公钥：

1. GitHub → Settings → SSH and GPG keys → New SSH key
2. Title 填设备名（如 `MacBook`）
3. Key 粘贴公钥
4. 点击 Add SSH key

```bash
# 5. 测试连接
ssh -T git@github.com
# Hi username! You've successfully authenticated...
```

### 2.4 创建私有仓库

```bash
# 方式一：网页创建（推荐）
# GitHub → 右上角 + → New repository
# 名称：obsidian-vault
# 选 Private
# 不要勾选任何初始化选项（README / .gitignore）
# 点 Create repository

# 方式二：命令行创建（需要 GitHub CLI）
gh repo create obsidian-vault --private
```

> ⚠️ **重要**：不要在 GitHub 上初始化仓库，否则本地 push 会冲突。
> 如果已经初始化了，先 `git pull --rebase origin main` 再 push。

---

## 3. 把 vault 变成 Git 仓库

### 3.1 初始化本地仓库

```bash
# 进入你的 Obsidian vault 目录
cd ~/obsidian-vault    # 替换为你的实际路径

# 初始化 Git
git init
# Initialized empty Git repository in ~/obsidian-vault/.git/
```

### 3.2 关联远程仓库

```bash
# 添加 GitHub 远程仓库（替换用户名）
git remote add origin git@github.com:YOUR_USERNAME/obsidian-vault.git

# 验证
git remote -v
# origin  git@github.com:YOUR_USERNAME/obsidian-vault.git (fetch)
# origin  git@github.com:YOUR_USERNAME/obsidian-vault.git (push)
```

### 3.3 首次提交

```bash
# 添加所有文件（先别急，下一步配置 .gitignore）
git add .

# 查看待提交文件
git status

# 提交
git commit -m "feat: 初始化 Obsidian 笔记库"

# 推送到 GitHub
git branch -M main
git push -u origin main
```

> 💡 **建议**：先完成第 4 步 `.gitignore` 配置再做首次提交。

---

## 4. .gitignore 配置（⭐关键）

这是本章**最重要的配置**。配错了，要么同步垃圾文件，要么丢失重要配置。

### 4.1 核心原则

```
提交（track）：                不提交（ignore）：
├── 笔记 *.md                  ├── 窗口布局 / 状态
├── 插件配置                    ├── 缓存文件
├── 主题配置                    ├── 回收站
├── 模板                        ├── 日志
├── 自定义 CSS                  └── 临时文件
└── 附件（图片等）
```

### 4.2 完整 .gitignore

在 vault 根目录创建 `.gitignore`：

```gitignore
# ============================================
# Obsidian Vault .gitignore
# 用途：Git 同步时排除本地状态文件
# ============================================

# ---- Obsidian 本地状态（每台设备不同） ----
.obsidian/workspace.json
.obsidian/workspace-mobile.json
.obsidian/workspace-tabs.json

# ---- 缓存和临时文件 ----
.obsidian/cache
.obsidian/cache.json
.trash/
.DS_Store
Thumbs.db
*.tmp
*.bak

# ---- 系统文件 ----
.DS_Store
.Spotlight-V100
.Trashes
._*
.fseventsd
.VolumeIcon.icns
.com.apple.timemachine.donotpresent

# ---- 编辑器临时文件 ----
*~
*.swp
*.swo
.vscode/
.idea/

# ---- 日志 ----
*.log

# ---- 不排除的目录（重要！） ----
# .obsidian/          ← 保留（插件配置、主题、快捷键）
# .obsidian/plugins/  ← 保留（插件安装状态和设置）
# .obsidian/themes/   ← 保留
# templates/          ← 保留
# attachments/        ← 保留（图片等附件）
```

> 📄 完整可用版本见 [examples/.gitignore](examples/.gitignore)

### 4.3 为什么排除这些文件

| 文件 | 排除原因 |
|------|----------|
| `workspace.json` | 记录窗口布局（哪些面板打开、大小），每台设备屏幕不同 |
| `workspace-mobile.json` | 手机端窗口布局 |
| `workspace-tabs.json` | 标签页状态 |
| `.obsidian/cache` | 索引缓存，自动生成 |
| `.trash/` | 回收站，临时存放 |
| `.DS_Store` | macOS 系统文件 |

### 4.4 为什么不排除 .obsidian/ 整个目录

```bash
.obsidian/
├── app.json              # ← 需要同步（编辑器设置）
├── appearance.json       # ← 需要同步（主题、字体）
├── core-plugins.json     # ← 需要同步（核心插件开关）
├── community-plugins.json # ← 需要同步（已安装插件列表）
├── hotkeys.json          # ← 需要同步（快捷键自定义）
├── snippets/             # ← 需要同步（CSS 片段）
├── plugins/
│   ├── obsidian-git/
│   │   └── data.json     # ← 需要同步（插件配置）
│   └── dataview/
│       └── data.json     # ← 需要同步
└── workspace.json        # ← 排除（本地状态）
```

只排除 `workspace*.json`，保留其余所有配置。

### 4.5 应用 .gitignore

```bash
# 如果之前已经提交了需要忽略的文件，先清除缓存
git rm -r --cached .obsidian/workspace.json
git rm -r --cached .obsidian/workspace-mobile.json
git rm -r --cached .obsidian/workspace-tabs.json
git rm -r --cached .trash/
git rm -r --cached .DS_Store

# 重新添加
git add .

# 提交
git commit -m "chore: 添加 .gitignore，排除本地状态文件"
```

---

## 5. 哪些文件提交，哪些不提交

### 5.1 完整分类表

| 类型 | 提交？ | 示例 | 原因 |
|------|--------|------|------|
| 笔记 | ✅ | `*.md` | 核心内容 |
| 附件 | ✅ | `*.png`, `*.jpg`, `*.pdf` | 笔记引用 |
| 模板 | ✅ | `templates/*.md` | 工作流配置 |
| 插件配置 | ✅ | `.obsidian/plugins/*/data.json` | 多端一致 |
| 主题 | ✅ | `.obsidian/themes/` | 外观一致 |
| CSS 片段 | ✅ | `.obsidian/snippets/` | 自定义样式 |
| 快捷键 | ✅ | `.obsidian/hotkeys.json` | 效率配置 |
| 窗口布局 | ❌ | `workspace.json` | 每台设备不同 |
| 回收站 | ❌ | `.trash/` | 临时文件 |
| 缓存 | ❌ | `.obsidian/cache` | 自动生成 |
| 系统文件 | ❌ | `.DS_Store`, `Thumbs.db` | 操作系统生成 |
| 日志 | ❌ | `*.log` | 调试用 |

### 5.2 大文件处理

GitHub 单文件限制 100MB，仓库建议 < 5GB：

```bash
# 查看大文件
find . -type f -size +10M -exec ls -lh {} \;

# 如果有大文件，考虑：
# 1. 用图床替代本地图片（推荐）
# 2. 用 Git LFS 管理大文件
git lfs install
git lfs track "*.pdf"
git lfs track "*.zip"
git add .gitattributes
```

---

## 6. 分支策略

### 6.1 方案一：单分支（推荐）

```
main ──●──●──●──●──●──●──●──→
       ↑  ↑        ↑     ↑
      Mac Mac    Phone  Mac
     edit push   pull   push
```

**优点**：简单、不易出错
**操作**：编辑前 `pull`，编辑后 `push`

```bash
# 日常工作流
git pull origin main    # 编辑前拉取
# ... 编辑笔记 ...
git add .
git commit -m "feat: 添加新笔记"
git push origin main    # 推送
```

### 6.2 方案二：设备分支

```
main ──────●──────●──────●──→
           ↑      ↑      ↑
         merge  merge  merge
        ╱    ╲
mac ───●──●   phone ──●──●
```

**优点**：隔离设备差异
**缺点**：频繁合并，增加复杂度

```bash
# Mac 端
git checkout -b mac
git add . && git commit -m "mac: 编辑笔记"
git checkout main && git merge mac
git push origin main

# 手机端
git pull origin main
git checkout -b phone
# ... 编辑 ...
git checkout main && git merge phone
git push origin main
```

### 6.3 推荐方案

**单分支 + 频繁 pull/push**，理由：

1. 笔记库不是代码，不需要严格分支管理
2. Obsidian Git 插件只支持单分支自动同步
3. 冲突概率很低（不同设备编辑不同笔记）

---

## 7. LazyVim 里管理笔记 Git

### 7.1 LazyVim Git 相关插件

LazyVim 内置 Git 支持，按 `<Space>g` 打开 Git 菜单：

| 快捷键 | 功能 | 说明 |
|--------|------|------|
| `<Space>gg` | LazyGit | 全功能 Git TUI |
| `<Space>gb` | Git blame | 查看每行最后修改 |
| `<Space>gd` | Git diff | 查看当前改动 |
| `<Space>gl` | Git log | 查看提交历史 |
| `<Space>gp` | Git push | 推送 |
| `<Space>gP` | Git pull | 拉取 |

### 7.2 用 fugitive 操作

```vim
" 在 LazyVim 中，fugitive 已内置
:Git status          " 查看状态
:Git add %           " 添加当前文件
:Git commit          " 提交（打开编辑器写 message）
:Git push            " 推送
:Git pull            " 拉取
:Git diff            " 查看 diff
:Git log             " 查看历史
```

### 7.3 快速提交当前笔记

自定义快捷键，在 `~/.config/nvim/lua/config/keymaps.lua` 添加：

```lua
-- 快速提交当前笔记
vim.keymap.set("n", "<leader>ms", function()
  local file = vim.fn.expand("%:t")
  vim.cmd("Git add %")
  vim.cmd('Git commit -m "edit: ' .. file .. '"')
  vim.cmd("Git push")
end, { desc = "Sync current note (add + commit + push)" })

-- 快速拉取更新
vim.keymap.set("n", "<leader>mp", function()
  vim.cmd("Git pull")
end, { desc = "Pull latest notes" })

-- 快速提交所有笔记
vim.keymap.set("n", "<leader>mA", function()
  vim.cmd("Git add .")
  vim.cmd('Git commit -m "sync: 批量更新笔记"')
  vim.cmd("Git push")
end, { desc = "Sync all notes" })
```

> `<leader>ms` = **m**arkdown **s**ync，记忆方式：在 markdown 文件里按 `ms` 同步。

### 7.4 用 diffview 查看变更

```vim
" DiffviewOpen 打开 diff 视图
:DiffviewOpen           " 查看工作区变更
:DiffviewOpen HEAD~1    " 与上一次提交对比
:DiffviewClose          " 关闭 diff 视图

" 快捷键
<Space>gd               " LazyVim 内置 diff 快捷键
```

---

## 8. Obsidian Git 插件

### 8.1 安装

1. Obsidian → Settings → Community plugins → Browse
2. 搜索 `Obsidian Git`
3. 安装 → Enable

### 8.2 核心配置

Settings → Obsidian Git：

```
┌─────────────────────────────────────────────────┐
│  Obsidian Git 配置                               │
├─────────────────────────────────────────────────┤
│                                                  │
│  基础设置                                         │
│  ├── Auto pull on startup: ✅ 启动时自动拉取     │
│  ├── Auto commit after change: ❌ 关闭           │
│  ├── Auto commit interval (minutes): 10          │
│  ├── Auto push after commit: ✅ 提交后自动推送   │
│  ├── Pull updates on focus: ✅ 切回时拉取        │
│  └── Show status bar: ✅ 显示同步状态            │
│                                                  │
│  提交消息                                         │
│  ├── Commit message: "vault backup: {{date}}"    │
│  └── Pull commit message: "vault sync: {{date}}" │
│                                                  │
│  高级                                             │
│  ├── Custom Git binary path: (留空)              │
│  └── Date format: YYYY-MM-DD HH:mm:ss           │
│                                                  │
└─────────────────────────────────────────────────┘
```

### 8.3 推荐配置

```json
{
  "autoPullOnBoot": true,
  "autoPullInterval": 10,
  "autoCommitMessage": "vault: {{date}}",
  "autoCommitAfterFileChange": false,
  "autoPushInterval": 10,
  "autoBackupAfterFileChange": true,
  "showStatusBar": true,
  "dateFormat": "YYYY-MM-DD HH:mm:ss"
}
```

> 📄 详细配置见 [examples/obsidian-git-config.md](examples/obsidian-git-config.md)

### 8.4 常用操作

| 操作 | 快捷键 / 入口 | 说明 |
|------|---------------|------|
| 拉取 | Command Palette → `Git: Pull` | 拉取远程更新 |
| 推送 | Command Palette → `Git: Push` | 推送本地提交 |
| 提交 | Command Palette → `Git: Commit all changes` | 提交所有改动 |
| 历史 | Command Palette → `Git: View history` | 查看提交记录 |
| Diff | Command Palette → `Git: Diff of current file` | 当前文件改动 |

### 8.5 移动端配合

iOS / Android 的 Obsidian 移动版：

1. 安装 Obsidian Git 插件（与桌面端同步的插件配置会自动带上）
2. 确保 `.obsidian/workspace-mobile.json` 已在 `.gitignore` 中
3. 打开 vault 后，插件会自动 pull
4. 编辑后手动 commit + push（或开启自动备份）

> ⚠️ 移动端 Git 操作较慢，建议设置较长的自动同步间隔（30分钟）。

---

## 9. 多设备工作流

### 9.1 桌面端（Mac + Linux / Windows）

```
设备 A (Mac)                    设备 B (Linux)
    │                               │
    ├── git pull                    │
    ├── 编辑笔记 A                  │
    ├── git commit + push ────────→ │
    │                               ├── git pull
    │                               ├── 编辑笔记 B
    │                               ├── git commit + push ──→
    ├── git pull ←──────────────────┘
    │
    └── 继续编辑...
```

**日常节奏**：

```bash
# 早上开工
git pull origin main

# 编辑笔记...

# 离开前 / 完成一组笔记后
git add .
git commit -m "feat: 今日笔记更新"
git push origin main
```

### 9.2 手机端方案

**方案一：Obsidian 移动版 + Obsidian Git 插件**

```
┌──────────────────────────────┐
│  Obsidian Mobile             │
│  ├── 打开 vault（iCloud）    │
│  ├── Obsidian Git 自动 pull  │
│  ├── 编辑笔记                │
│  └── 手动 commit + push      │
└──────────────────────────────┘
```

**方案二：Termux + Git（Android）**

```bash
# 安装 Termux
pkg install git openssh

# 克隆仓库
git clone git@github.com:YOUR_USERNAME/obsidian-vault.git

# 编辑（用任意 Markdown 编辑器）
# ...

# 同步
git add . && git commit -m "mobile: 更新" && git push
```

**方案三：Working Copy（iOS）**

1. App Store 安装 Working Copy（Git 客户端）
2. 克隆仓库
3. 在 Obsidian 中打开 Working Copy 的 vault
4. 用 Working Copy 同步

### 9.3 冲突处理

冲突发生在：同一笔记在两台设备上都修改了，且没有先 pull。

```
设备 A：修改了 note.md 第 10 行
设备 B：也修改了 note.md 第 10 行
设备 A：push 成功
设备 B：push 失败 ← 冲突！
```

**冲突标志**：

```markdown
<<<<<<< HEAD
设备 B 的内容
=======
设备 A 的内容
>>>>>>> main
```

**解决步骤**：

```bash
# 1. 拉取（会提示冲突）
git pull origin main

# 2. 查看冲突文件
git status
# both modified: note.md

# 3. 编辑冲突文件
# 手动选择保留哪部分，或合并两部分

# 4. 标记已解决
git add note.md

# 5. 提交
git commit -m "merge: 解决 note.md 冲突"

# 6. 推送
git push origin main
```

> 📄 完整冲突处理指南见 [examples/conflict-resolution.md](examples/conflict-resolution.md)

---

## 10. 实战：完整同步流程

### Step 1: 创建 GitHub 私有仓库

```
GitHub → + → New repository
├── Name: obsidian-vault
├── Private ✅
├── 不要勾选 Initialize
└── Create repository
```

### Step 2: vault 初始化 Git

```bash
cd ~/obsidian-vault
git init
git remote add origin git@github.com:YOUR_USERNAME/obsidian-vault.git
```

### Step 3: 配置 .gitignore

```bash
# 下载示例 .gitignore
curl -o .gitignore https://raw.githubusercontent.com/.../examples/.gitignore

# 或手动创建（见第 4 节内容）
```

### Step 4: 首次提交 push

```bash
git add .
git status           # 检查有没有不该提交的文件
git commit -m "feat: 初始化 Obsidian 笔记库"
git branch -M main
git push -u origin main
```

**验证**：打开 GitHub 仓库页面，确认文件已上传。

### Step 5: 第二台设备 clone

```bash
# 确保第二台设备已配置 SSH 密钥
git clone git@github.com:YOUR_USERNAME/obsidian-vault.git ~/obsidian-vault

# 在 Obsidian 中打开这个目录作为 vault
```

### Step 6: 配置 Obsidian Git 自动同步

在两台设备的 Obsidian 中：

1. 安装 Obsidian Git 插件
2. 开启 `Auto pull on startup`
3. 开启 `Auto push after commit`
4. 设置 `Auto commit interval: 10` 分钟

### Step 7: 模拟冲突并解决

```bash
# 设备 A
echo "# 测试笔记 A" >> test.md
git add test.md
git commit -m "test: 设备 A"
git push

# 设备 B（不 pull 直接改）
echo "# 测试笔记 B" >> test.md
git add test.md
git commit -m "test: 设备 B"
git push
# ! [rejected] main -> main (fetch first)

# 设备 B 解决冲突
git pull origin main
# Auto-merging test.md
# CONFLICT (content): Merge conflict in test.md

# 编辑 test.md，删除冲突标记
# git add test.md
# git commit -m "merge: 解决测试冲突"
# git push
```

---

## 11. 自动化脚本

### 11.1 一键同步脚本

```bash
#!/bin/bash
# obsidian-sync.sh — 一键同步笔记库
# 用法：./obsidian-sync.sh [vault_path]

VAULT_DIR="${1:-$HOME/obsidian-vault}"
cd "$VAULT_DIR" || exit 1

echo "📦 同步笔记库: $VAULT_DIR"

# 拉取远程更新
echo "⬇️  拉取更新..."
git pull --rebase origin main

# 添加所有改动
git add -A

# 检查是否有改动
if git diff --cached --quiet; then
    echo "✅ 没有新改动"
    exit 0
fi

# 提交
TIMESTAMP=$(date "+%Y-%m-%d %H:%M:%S")
git commit -m "sync: $TIMESTAMP"

# 推送
echo "⬆️  推送中..."
git push origin main

echo "✅ 同步完成！"
```

> 📄 完整版见 [examples/sync-script.sh](examples/sync-script.sh)

### 11.2 设置定时同步

```bash
# 赋予执行权限
chmod +x obsidian-sync.sh

# 每 30 分钟同步一次（cron）
crontab -e

# 添加（每 30 分钟执行）
*/30 * * * * /path/to/obsidian-sync.sh >> /tmp/obsidian-sync.log 2>&1
```

### 11.3 系统级自动同步

**macOS（launchd）**：

```xml
<!-- ~/Library/LaunchAgents/com.obsidian.sync.plist -->
<plist version="1.0">
<dict>
    <key>Label</key>
    <string>com.obsidian.sync</string>
    <key>ProgramArguments</key>
    <array>
        <string>/path/to/obsidian-sync.sh</string>
    </array>
    <key>StartInterval</key>
    <integer>1800</integer>
</dict>
</plist>
```

```bash
launchctl load ~/Library/LaunchAgents/com.obsidian.sync.plist
```

**Linux（systemd timer）**：

```ini
# ~/.config/systemd/user/obsidian-sync.service
[Unit]
Description=Obsidian Vault Sync

[Service]
Type=oneshot
ExecStart=/path/to/obsidian-sync.sh
```

```ini
# ~/.config/systemd/user/obsidian-sync.timer
[Unit]
Description=Sync Obsidian every 30 minutes

[Timer]
OnBootSec=5min
OnUnitActiveSec=30min

[Install]
WantedBy=timers.target
```

```bash
systemctl --user enable --now obsidian-sync.timer
```

---

## 12. 备份策略

### 12.1 Git ≠ 备份

Git 是版本控制，不是备份：

| | Git | 备份 |
|---|---|---|
| 目的 | 追踪变更历史 | 防止数据丢失 |
| 存储 | 本地 + 远程 | 多个独立位置 |
| 删除 | `git push --force` 可能丢失 | 难以意外删除 |

### 12.2 多 remote 备份

```bash
# 添加第二个远程仓库（如 Gitea / GitLab）
git remote add backup git@your-server:obsidian-vault.git

# 推送到两个远程
git push origin main
git push backup main

# 一键推送到所有远程
git remote | xargs -I {} git push {} main
```

### 12.3 定期打包备份

```bash
#!/bin/bash
# 备份为压缩包（每月一次）
DATE=$(date +%Y%m%d)
tar -czf ~/backups/obsidian-vault-$DATE.tar.gz ~/obsidian-vault

# 保留最近 6 个备份
ls -t ~/backups/obsidian-vault-*.tar.gz | tail -n +7 | xargs rm -f
```

---

## 13. 隐私与安全

### 13.1 私有仓库

- GitHub 私有仓库内容**只有你自己**能看到
- 免费账号可以创建**无限**私有仓库
- 确保不要误设为 Public

### 13.2 敏感信息处理

**不要提交的敏感信息**：

- API 密钥、Token
- 密码
- 个人身份信息（身份证号等）
- 加密货币钱包密钥

**如果已提交**：

```bash
# 从历史中删除（BFG 工具）
bfg --delete-files "secret.md"
git reflog expire --expire=now --all
git gc --prune=now --aggressive
git push --force
```

### 13.3 git-crypt 加密

对特定文件加密：

```bash
# 安装
brew install git-crypt    # macOS
sudo apt install git-crypt # Linux

# 初始化
git-crypt init

# 指定加密文件（在 .gitattributes 中）
echo "secrets/** filter=git-crypt diff=git-crypt" >> .gitattributes
echo "*.secret filter=git-crypt diff=git-crypt" >> .gitattributes

# 提交
git add .gitattributes secrets/
git commit -m "feat: 添加加密目录"

# 导出密钥（备份）
git-crypt export-key ~/git-crypt-key
```

---

## 14. 常见错误

### 14.1 workspace.json 冲突

**症状**：每次 pull 都有 `workspace.json` 冲突

**解决**：

```bash
# 确保 .gitignore 包含
echo ".obsidian/workspace.json" >> .gitignore
echo ".obsidian/workspace-mobile.json" >> .gitignore

# 从 Git 中移除（保留本地文件）
git rm --cached .obsidian/workspace.json
git rm --cached .obsidian/workspace-mobile.json
git commit -m "chore: 忽略 workspace 文件"
```

### 14.2 文件名大小写问题

**症状**：`Note.md` 和 `note.md` 被当成不同文件

**解决**：

```bash
# macOS/Windows 文件系统不区分大小写
# 设置 Git 区分大小写
git config core.ignorecase false

# 或重命名文件
git mv note.md Note.md.tmp
git mv Note.md.tmp Note.md
git commit -m "fix: 统一文件名大小写"
```

### 14.3 二进制文件冲突

**症状**：图片/PDF 文件无法合并

**解决**：

```bash
# 保留当前版本
git checkout --ours image.png
# 或保留远程版本
git checkout --theirs image.png

git add image.png
git commit -m "merge: 保留图片文件"
```

### 14.4 LF/CRLF 换行符

**症状**：`warning: LF will be replaced by CRLF`

**解决**：

```bash
# 统一使用 LF（推荐）
git config core.autocrlf input    # macOS/Linux
git config core.autocrlf true     # Windows
```

### 14.5 推送被拒绝

**症状**：`! [rejected] main -> main (fetch first)`

**解决**：

```bash
# 先拉取再推送
git pull --rebase origin main
git push origin main

# 如果确定远程没有重要更新（危险！）
git push --force origin main  # 不推荐
```

---

## 15. 练习题

### 练习 1：基础 — 配置 Git 同步（必做）

1. 在 GitHub 创建私有仓库 `obsidian-vault`
2. 把你的 Obsidian vault 初始化为 Git 仓库
3. 配置 `.gitignore`（使用本章模板）
4. 完成首次 `push`
5. 在另一台设备（或另一个目录）`clone` 验证

**验证标准**：两台设备都能看到相同的笔记内容。

### 练习 2：进阶 — 配置自动同步

1. 安装 Obsidian Git 插件
2. 配置自动 pull/push
3. 在两台设备上各编辑不同笔记
4. 验证自动同步是否生效

**验证标准**：编辑后 10 分钟内，另一台设备自动看到更新。

### 练习 3：高级 — 写自动同步脚本

1. 编写 `obsidian-sync.sh` 脚本
2. 添加错误处理和日志
3. 设置 cron 定时任务
4. 模拟冲突并自动解决

**验证标准**：cron 日志显示每 30 分钟成功同步。

### 练习 4：挑战 — 多 remote 备份

1. 创建第二个 Git 仓库（如 GitLab / Gitea）
2. 配置多 remote
3. 编写一键推送到所有 remote 的脚本

**验证标准**：两个远程仓库内容一致。

---

## 16. 知识检查清单

完成本章后，你应该能够：

- [ ] 解释为什么用 Git 同步笔记（vs Obsidian Sync / iCloud）
- [ ] 配置 SSH 密钥连接 GitHub
- [ ] 创建 GitHub 私有仓库并关联本地 vault
- [ ] 编写正确的 `.gitignore`（排除 workspace、缓存、trash）
- [ ] 区分哪些文件应提交、哪些应忽略
- [ ] 执行 `git add` → `commit` → `push` → `pull` 工作流
- [ ] 在 LazyVim 中用 fugitive / diffview 管理 Git
- [ ] 配置 Obsidian Git 插件实现自动同步
- [ ] 在多设备间同步笔记（桌面 + 手机）
- [ ] 识别和解决 Git 冲突
- [ ] 编写一键同步脚本
- [ ] 配置定时自动同步（cron / systemd）
- [ ] 理解 Git ≠ 备份，配置多 remote 备份策略
- [ ] 处理敏感信息（git-crypt / .gitignore）

---

## 下一章

**[第08章 · 模板进阶](../08-templates/)** — 用模板自动化日常笔记，包括日记、会议记录、项目追踪等场景。

---

## 附录：常用 Git 命令速查

```bash
# 基础操作
git status              # 查看状态
git add .               # 添加所有改动
git commit -m "msg"     # 提交
git push                # 推送
git pull                # 拉取

# 查看历史
git log --oneline       # 简洁日志
git log --graph         # 图形化分支
git diff                # 查看改动
git blame file.md       # 查看每行修改者

# 分支操作
git branch              # 查看分支
git branch -a           # 查看所有分支
git checkout -b dev     # 创建并切换分支
git merge dev           # 合并分支

# 撤销操作
git restore file.md     # 撤销文件改动
git reset HEAD~1        # 撤销上一次提交（保留改动）
git stash               # 暂存改动
git stash pop           # 恢复暂存

# 远程操作
git remote -v           # 查看远程仓库
git fetch               # 获取远程更新（不合并）
git push -u origin main # 首次推送并关联
```
