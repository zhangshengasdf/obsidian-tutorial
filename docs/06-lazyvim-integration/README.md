# 第06章 · LazyVim 集成（实战：用 Neovim 写笔记）⭐

> **目标**: 在 LazyVim 里配置 obsidian.nvim，享受编辑器内写笔记的流畅体验
> **实战项目**: 配置 obsidian.nvim，从 LazyVim 直接管理笔记库
> **前置**: 第01-05章 Obsidian + 基础 LazyVim 知识（见 https://zhangshengasdf.github.io/lazyvim/）

---

## TL;DR

> **30秒速读**
>
> - **obsidian.nvim** = Neovim 里的 Obsidian 客户端，让你在编辑器内完成所有笔记操作
> - 配置文件位于 `lua/plugins/obsidian.lua`，LazyVim 自动加载
> - 核心能力：双链 `[[]]` 自动补全、笔记搜索、Daily Notes、模板插入
> - **如果只记一件事**：安装插件 → 配置 vault 路径 → 重启 LazyVim → 开始写笔记

---

## 目录

- [1. 为什么用 LazyVim 写 Obsidian 笔记？](#1-为什么用-lazyvim-写-obsidian-笔记)
- [2. obsidian.nvim 插件介绍](#2-obsididannvim-插件介绍)
- [3. 安装与配置](#3-安装与配置)
- [4. 完整配置示例](#4-完整配置示例lua/pluginsobsidianlua)
- [5. 核心功能使用](#5-核心功能使用)
- [6. 快捷键映射](#6-快捷键映射推荐配置)
- [7. 与 Obsidian App 协同](#7-与-obsidian-app-协同)
- [8. Markdown 编辑增强](#8-markdown-编辑增强)
- [9. 实战：完整工作流](#9-实战完整工作流)
- [10. 故障排查](#10-故障排查)
- [11. 进阶：自定义命令](#11-进阶自定义命令)
- [12. 常见错误](#12-常见错误)
- [13. 练习题](#13-练习题)
- [14. 知识检查清单](#14-知识检查清单)

---

## 1. 为什么用 LazyVim 写 Obsidian 笔记？

### 1.1 Vim 的编辑效率

Vim 的模态编辑是已知最高效的文本编辑方式。当你需要：

| 场景 | Obsidian App | LazyVim + obsidian.nvim |
|------|-------------|------------------------|
| 快速移动 | 鼠标点击 | `w` / `b` / `f{char}` / `/` |
| 批量编辑 | 多光标（有限） | `:%s/old/new/g` / 宏录制 |
| 跨文件搜索 | Ctrl+Shift+F | `grep` / Telescope |
| 代码块编辑 | 基础高亮 | Treesitter 语法高亮 |
| 键盘流 | 需要鼠标辅助 | 纯键盘操作 |

### 1.2 统一工作流

```
┌─────────────────────────────────────────────┐
│              LazyVim 工作区                  │
│                                             │
│  ┌─────────┐  ┌─────────┐  ┌─────────┐     │
│  │ 代码文件 │  │ 笔记文件 │  │ 终端    │     │
│  │ .py/.ts │  │  .md    │  │ $ shell │     │
│  └─────────┘  └─────────┘  └─────────┘     │
│       ↑            ↑            ↑           │
│       └────────────┼────────────┘           │
│                    │                        │
│            统一的快捷键                      │
│            统一的搜索                        │
│            统一的补全                        │
└─────────────────────────────────────────────┘
```

**核心优势**：

1. **不切换应用** — 写代码时想到什么，直接 `:ObsidianNew` 记下来
2. **复用 LazyVim 能力** — LSP、Treesitter、Telescope、补全引擎全部可用
3. **Markdown 体验极佳** — render-markdown.nvim 提供实时渲染
4. **Git 集成** — 笔记版本控制与代码在同一套 Git 工作流中

### 1.3 适合谁？

- ✅ 已经习惯 LazyVim 的用户
- ✅ 需要频繁在代码和笔记间切换的人
- ✅ 追求纯键盘操作效率的人
- ✅ 想把笔记纳入 Git 工作流的人
- ❌ 不熟悉 Vim 操作的用户（建议先学基础）
- ❌ 重度依赖 Obsidian 图谱视图的用户（App 更好）

---

## 2. obsidian.nvim 插件介绍

### 2.1 功能概览

[obsidian.nvim](https://github.com/epwalsh/obsidian.nvim) 是一个功能完整的 Neovim Obsidian 客户端：

```
obsidian.nvim
├── 笔记管理
│   ├── 新建笔记（:ObsidianNew）
│   ├── 搜索笔记（:ObsidianSearch）
│   ├── 快速切换（:ObsidianQuickSwitch）
│   └── 打开笔记（:ObsidianOpen）
├── 双链系统
│   ├── [[ 自动补全
│   ├── gd 跟随链接
│   ├── 反向链接（:ObsidianBacklinks）
│   └── 链接插入（:ObsidianLink）
├── Daily Notes
│   ├── :ObsidianToday
│   ├── :ObsidianYesterday
│   ├── :ObsidianTomorrow
│   └── :ObsidianDailies
├── 模板系统
│   ├── :ObsidianTemplate
│   └── 自动填充日期/标题
├── 标签
│   ├── :ObsidianTags
│   └── # 标签补全
└── 其他
    ├── Frontmatter 管理
    ├── 图片粘贴
    └── YAML 元数据
```

### 2.2 前置要求

| 依赖 | 最低版本 | 说明 |
|------|---------|------|
| Neovim | ≥ 0.10 | 需要最新 Lua API |
| LazyVim | 最新版 | 提供基础配置框架 |
| plenary.nvim | 最新版 | Lua 工具库（LazyVim 自带） |
| telescope.nvim 或 fzf-lua | 可选 | 搜索后端（推荐 telescope） |
| nvim-cmp 或 blink.cmp | 可选 | 补全引擎（LazyVim 自带） |

### 2.3 与其他方案对比

| 方案 | 优势 | 劣势 |
|------|------|------|
| obsidian.nvim | 功能完整、原生集成 | 配置稍复杂 |
| markdown-preview.nvim | 实时预览 | 无笔记管理功能 |
| 直接编辑 .md | 零配置 | 无双链、无补全 |
| Obsidian App | 图谱视图、插件生态 | 非 Vim 操作 |

---

## 3. 安装与配置

### Step 1: 创建 lua/plugins/obsidian.lua

在你的 LazyVim 配置目录下创建插件文件：

```bash
# LazyVim 配置目录通常在：
# Linux/macOS: ~/.config/nvim/lua/plugins/
# Windows: ~/AppData/Local/nvim/lua/plugins/

mkdir -p ~/.config/nvim/lua/plugins
touch ~/.config/nvim/lua/plugins/obsidian.lua
```

### Step 2: 配置 vault 路径

vault 路径是**最关键的配置**，必须指向你的 Obsidian 笔记库根目录：

```lua
-- ~/.config/nvim/lua/plugins/obsidian.lua
return {
  "epwalsh/obsidian.nvim",
  version = "*",  -- 使用最新稳定版
  lazy = true,
  ft = "markdown",  -- 只在打开 markdown 文件时加载
  dependencies = {
    "nvim-lua/plenary.nvim",
  },
  opts = {
    workspaces = {
      {
        name = "personal",
        path = "~/obsidian-vault",  -- ⬅️ 改成你的 vault 路径
      },
    },
  },
}
```

> ⚠️ **重要**：路径必须是**绝对路径**或 `~` 开头的路径，不能是相对路径。

### Step 3: 配置 daily notes、模板、补全

```lua
-- 续上...
opts = {
  workspaces = {
    {
      name = "personal",
      path = "~/obsidian-vault",
    },
  },

  -- Daily Notes 配置
  daily_notes = {
    folder = "daily",
    date_format = "%Y-%m-%d",
    template = "daily-note",
  },

  -- 模板配置
  templates = {
    folder = "templates",
    date_format = "%Y-%m-%d",
    time_format = "%H:%M",
  },

  -- 补全配置
  completion = {
    nvim_cmp = true,  -- 使用 nvim-cmp 补全
    min_chars = 2,
  },
}
```

### Step 4: 重启 LazyVim 自动安装

```bash
# 保存文件后，重启 Neovim
nvim

# LazyVim 会自动检测并安装 obsidian.nvim
# 安装完成后，打开任意 .md 文件即可使用
```

验证安装：

```vim
" 在 Neovim 中运行
:ObsidianOpen
" 如果没有报错，说明安装成功
```

---

## 4. 完整配置示例（lua/plugins/obsidian.lua）

以下是**生产级完整配置**，可直接复制使用：

> 📁 完整文件见 [examples/obsidian.lua](examples/obsidian.lua)

```lua
-- ============================================================
-- obsidian.nvim 完整配置
-- 文件: ~/.config/nvim/lua/plugins/obsidian.lua
-- 说明: 在 LazyVim 中集成 Obsidian 笔记管理
-- ============================================================

return {
  "epwalsh/obsidian.nvim",
  version = "*",
  lazy = true,
  ft = "markdown",
  dependencies = {
    "nvim-lua/plenary.nvim",
    "hrsh7th/nvim-cmp",      -- 补全引擎
    "nvim-telescope/telescope.nvim",  -- 搜索
    "nvim-treesitter/nvim-treesitter", -- 语法高亮
  },
  opts = {
    -- ========================================================
    -- 工作区配置（必须）
    -- ========================================================
    workspaces = {
      {
        name = "personal",
        path = "~/obsidian-vault",
      },
      -- 如果有多个 vault，可以添加：
      -- {
      --   name = "work",
      --   path = "~/work-notes",
      -- },
    },

    -- ========================================================
    -- 笔记配置
    -- ========================================================
    -- 新笔记的存放位置
    notes_subdir = "notes",

    -- 新笔记的文件名格式
    note_id_func = function(title)
      -- 如果有标题，用标题作为文件名
      if title ~= nil then
        return title
      else
        -- 否则用时间戳
        return tostring(os.time())
      end
    end,

    -- 笔记 frontmatter 模板
    note_frontmatter_func = function(note)
      -- 如果已经有 frontmatter，保留它
      if note.metadata ~= nil and not vim.tbl_isempty(note.metadata) then
        return note.metadata
      end

      -- 否则创建默认 frontmatter
      local out = {
        id = note.id,
        aliases = note.aliases,
        tags = note.tags,
        created = os.date("%Y-%m-%d %H:%M"),
      }

      -- 如果有标题，添加到 frontmatter
      if note.title then
        out.title = note.title
      end

      return out
    end,

    -- ========================================================
    -- Daily Notes 配置
    -- ========================================================
    daily_notes = {
      folder = "daily",
      date_format = "%Y-%m-%d",
      alias_format = "%B %-d, %Y",
      template = "daily-note",
    },

    -- ========================================================
    -- 模板配置
    -- ========================================================
    templates = {
      folder = "templates",
      date_format = "%Y-%m-%d",
      time_format = "%H:%M",
      -- 模板中的变量替换
      substitutions = {
        ["date:YYYY-MM-DD"] = function()
          return os.date("%Y-%m-%d")
        end,
        ["date:dddd"] = function()
          local days = {"Sunday","Monday","Tuesday","Wednesday","Thursday","Friday","Saturday"}
          return days[os.date("*t").wday]
        end,
      },
    },

    -- ========================================================
    -- 补全配置
    -- ========================================================
    completion = {
      nvim_cmp = true,
      min_chars = 2,
    },

    -- ========================================================
    -- 双链配置
    -- ========================================================
    -- 链接格式
    preferred_link_style = "wiki",  -- "wiki" 或 "markdown"

    -- 跟随链接时的行为
    follow_url_func = function(url)
      -- 用系统浏览器打开 URL
      vim.fn.jobstart({"xdg-open", url})  -- Linux
      -- macOS: vim.fn.jobstart({"open", url})
    end,

    -- ========================================================
    -- 搜索配置
    -- ========================================================
    picker = {
      name = "telescope",
    },

    -- ========================================================
    -- 排除路径
    -- ========================================================
    exclude = {
      "node_modules",
      ".git",
      "templates",  -- 模板文件不参与搜索
    },

    -- ========================================================
    -- 快捷键映射
    -- ========================================================
    mappings = {
      -- 跟随链接（在 [[]] 上按 gd）
      ["gf"] = {
        action = function()
          return require("obsidian").util.gf_passthrough()
        end,
        opts = { noremap = false, expr = true, buffer = true, desc = "Follow link" },
      },

      -- 检查链接目标
      ["<leader>ch"] = {
        action = function()
          return require("obsidian").util.toggle_checkbox()
        end,
        opts = { buffer = true, desc = "Toggle checkbox" },
      },

      -- 智能 Enter（在链接上按回车跟随）
      ["<cr>"] = {
        action = function()
          return require("obsidian").util.smart_action()
        end,
        opts = { buffer = true, expr = true, desc = "Smart action" },
      },
    },
  },

  -- ============================================================
  -- 快捷键配置（在 opts 外面）
  -- ============================================================
  keys = {
    { "<leader>on", "<cmd>ObsidianNew<cr>", desc = "New note" },
    { "<leader>oo", "<cmd>ObsidianQuickSwitch<cr>", desc = "Quick switch" },
    { "<leader>os", "<cmd>ObsidianSearch<cr>", desc = "Search notes" },
    { "<leader>ob", "<cmd>ObsidianBacklinks<cr>", desc = "Backlinks" },
    { "<leader>ot", "<cmd>ObsidianTags<cr>", desc = "Tags" },
    { "<leader>od", "<cmd>ObsidianToday<cr>", desc = "Today's note" },
    { "<leader>oy", "<cmd>ObsidianYesterday<cr>", desc = "Yesterday's note" },
    { "<leader>om", "<cmd>ObsidianTomorrow<cr>", desc = "Tomorrow's note" },
    { "<leader>op", "<cmd>ObsidianTemplate<cr>", desc = "Insert template" },
    { "<leader>ol", "<cmd>ObsidianLink<cr>", desc = "Link to note", mode = "v" },
    { "<leader>oL", "<cmd>ObsidianLinkNew<cr>", desc = "Link to new note", mode = "v" },
  },
}
```

---

## 5. 核心功能使用

### 5.1 新建笔记（:ObsidianNew）

```vim
" 创建新笔记
:ObsidianNew

" 创建带标题的新笔记
:ObsidianNew 我的笔记标题
```

**效果**：
- 在 `notes/` 目录下创建新文件
- 自动生成 frontmatter（id、title、tags、created）
- 打开新文件进入编辑模式

### 5.2 搜索笔记（:ObsidianSearch / :ObsidianQuickSwitch）

```vim
" 快速切换笔记（推荐，使用 Telescope）
:ObsidianQuickSwitch

" 全文搜索笔记内容
:ObsidianSearch
```

**使用技巧**：
- `:ObsidianQuickSwitch` — 按文件名搜索，速度快
- `:ObsidianSearch` — 按内容搜索，更全面
- 在 Telescope 窗口中：
  - `<C-n>` / `<C-p>` — 上下移动
  - `<CR>` — 打开选中笔记
  - `<C-x>` — 水平分割打开
  - `<C-v>` — 垂直分割打开

### 5.3 跟随双链（gd 在 [[]] 上跳转）

当光标在 `[[链接]]` 上时：

```vim
" 方法 1: 使用 gf（配置文件中已映射）
gf

" 方法 2: 使用 Enter（智能动作）
<CR>

" 方法 3: 使用 gd（LazyVim 默认跳转）
gd
```

**效果**：
- 如果链接的笔记存在 → 直接打开
- 如果链接的笔记不存在 → 创建新笔记

### 5.4 创建双链（[[ 触发补全）

在插入模式下输入 `[[`：

```
输入: [[
弹出: 补全菜单，列出所有笔记
选择: 按 <CR> 选择笔记
结果: [[笔记标题]]
```

**高级用法**：

```markdown
# 链接到笔记
[[笔记标题]]

# 链接到笔记的特定标题
[[笔记标题#标题]]

# 带显示文本的链接
[[笔记标题|显示文本]]
```

### 5.5 反向链接（:ObsidianBacklinks）

```vim
" 查看当前笔记被哪些笔记引用
:ObsidianBacklinks
```

**效果**：
- 打开 Telescope 窗口
- 列出所有包含 `[[当前笔记]]` 的文件
- 选择后直接跳转

### 5.6 标签（:ObsidianTags）

```vim
" 查看所有标签
:ObsidianTags

" 在笔记中使用标签
" 输入 # 触发标签补全
```

**标签格式**：

```markdown
# 单级标签
#tag

# 多级标签
#project/obsidian
#project/lazyvim

# 在 frontmatter 中
---
tags:
  - project
  - tutorial
---
```

### 5.7 Daily Notes（:ObsidianToday / :ObsidianYesterday / :ObsidianTomorrow）

```vim
" 打开今天的日记
:ObsidianToday

" 打开昨天的日记
:ObsidianYesterday

" 打开明天的日记（提前规划）
:ObsidianTomorrow

" 查看所有日记
:ObsidianDailies
```

**Daily Notes 结构**：

```
obsidian-vault/
└── daily/
    ├── 2024-01-15.md
    ├── 2024-01-16.md
    └── 2024-01-17.md
```

**日记模板**（`templates/daily-note.md`）：

```markdown
---
date: {{date:YYYY-MM-DD}}
day: {{date:dddd}}
tags:
  - daily
---

# {{date:YYYY-MM-DD}} {{date:dddd}}

## 📅 今日计划
- [ ] 

## 📝 笔记


## ✅ 完成
- [ ] 

## 💡 想法

```

### 5.8 模板（:ObsidianTemplate）

```vim
" 插入模板
:ObsidianTemplate

" 在 Telescope 中选择模板
```

**模板变量**：

| 变量 | 说明 | 示例 |
|------|------|------|
| `{{date:YYYY-MM-DD}}` | 日期 | 2024-01-15 |
| `{{date:dddd}}` | 星期 | Monday |
| `{{date:MMMM}}` | 月份全称 | January |
| `{{time:HH:MM}}` | 时间 | 14:30 |
| `{{title}}` | 笔记标题 | 我的笔记 |

### 5.9 插入链接（:ObsidianLink / :ObsidianLinkNew）

```vim
" 在可视模式下选中文本，然后：
:ObsidianLink        " 链接到已有笔记
:ObsidianLinkNew     " 链接到新笔记
```

**使用场景**：

```markdown
1. 选中 "这个概念"
2. :ObsidianLink
3. 选择目标笔记
4. 结果: [[目标笔记|这个概念]]
```

---

## 6. 快捷键映射（推荐配置）

### 6.1 核心快捷键速查表

> 📁 完整速查表见 [examples/keymappings.md](examples/keymappings.md)

| 快捷键 | 命令 | 说明 | 模式 |
|--------|------|------|------|
| `<leader>on` | `:ObsidianNew` | 新建笔记 | n |
| `<leader>oo` | `:ObsidianQuickSwitch` | 快速切换 | n |
| `<leader>os` | `:ObsidianSearch` | 全文搜索 | n |
| `<leader>ob` | `:ObsidianBacklinks` | 反向链接 | n |
| `<leader>ot` | `:ObsidianTags` | 查看标签 | n |
| `<leader>od` | `:ObsidianToday` | 今日日记 | n |
| `<leader>oy` | `:ObsidianYesterday` | 昨日日记 | n |
| `<leader>om` | `:ObsidianTomorrow` | 明日日记 | n |
| `<leader>op` | `:ObsidianTemplate` | 插入模板 | n |
| `<leader>ol` | `:ObsidianLink` | 链接到笔记 | v |
| `<leader>oL` | `:ObsidianLinkNew` | 链接到新笔记 | v |
| `gf` | 跟随链接 | 在 [[]] 上 | n |
| `<CR>` | 智能动作 | 在 [[]] 上 | n |
| `<leader>ch` | 切换复选框 | 在 - [ ] 上 | n |
| `[[` | 触发补全 | 输入双链 | i |

### 6.2 自定义快捷键

如果想修改快捷键，在 `keys` 表中修改：

```lua
keys = {
  -- 改用 <leader>m 前缀（mnemonic: markdown）
  { "<leader>mn", "<cmd>ObsidianNew<cr>", desc = "New note" },
  { "<leader>ms", "<cmd>ObsidianSearch<cr>", desc = "Search" },
  { "<leader>md", "<cmd>ObsidianToday<cr>", desc = "Daily" },
  -- ...
}
```

---

## 7. 与 Obsidian App 协同

### 7.1 双端协作模式

```
┌─────────────────────────────────────────────────────────┐
│                    Obsidian Vault                        │
│                                                         │
│  ┌─────────────────┐      ┌─────────────────┐          │
│  │   Obsidian App   │      │   LazyVim       │          │
│  │                  │      │                 │          │
│  │  • 图谱视图      │ ←──→ │  • 高效编辑     │          │
│  │  • 移动端访问    │ 同步  │  • 快速搜索     │          │
│  │  • 插件生态      │      │  • 代码集成     │          │
│  │  • 所见即所得    │      │  • Git 工作流   │          │
│  └─────────────────┘      └─────────────────┘          │
│                                                         │
│              共享同一个 vault 目录                        │
└─────────────────────────────────────────────────────────┘
```

### 7.2 协作建议

**分工明确**：

| 任务 | 推荐工具 | 原因 |
|------|---------|------|
| 快速记录想法 | Obsidian App（移动端） | 随时随地 |
| 深度写作 | LazyVim | 编辑效率高 |
| 查看知识图谱 | Obsidian App | 可视化更好 |
| 批量重命名 | LazyVim | `:rename` 命令 |
| 搜索笔记内容 | LazyVim (Telescope) | 速度更快 |
| 模板管理 | 两者皆可 | 模板是 .md 文件 |

### 7.3 避免冲突

**问题**：两边同时编辑同一文件会冲突

**解决方案**：

1. **实时同步**：Obsidian App 会自动检测文件变化并重新加载
2. **LazyVim**：使用 `:e` 重新加载文件
3. **最佳实践**：同一时间只在一端编辑

```vim
" 在 LazyVim 中重新加载文件
:e

" 或者设置自动检测外部修改
:set autoread
```

---

## 8. Markdown 编辑增强

### 8.1 render-markdown.nvim 渲染

LazyVim 自带的 `render-markdown.nvim` 可以在编辑器内实时渲染 Markdown：

```lua
-- 在 lua/plugins/ui.lua 或单独文件中
{
  "MeanderingProgrammer/render-markdown.nvim",
  opts = {
    -- 标题渲染
    heading = {
      enabled = true,
      sign = true,
      icons = { "󰲡 ", "󰲣 ", "󰲥 ", "󰲧 ", "󰲩 ", "󰲫 " },
    },
    -- 代码块渲染
    code = {
      enabled = true,
      sign = true,
      style = "full",
    },
    -- 复选框渲染
    checkbox = {
      enabled = true,
      unchecked = { icon = "󰄱 " },
      checked = { icon = "󰱒 " },
    },
  },
}
```

**效果**：

```markdown
# 标题          →  渲染为大号标题（带图标）
- [ ] 待办      →  渲染为 ☐
- [x] 完成      →  渲染为 ☑
`代码`          →  语法高亮
```

### 8.2 表格补全

使用 `tabular` 或 `vim-table-mode` 插件：

```lua
-- lua/plugins/markdown.lua
{
  "dhruvasagar/vim-table-mode",
  ft = "markdown",
  config = function()
    vim.g.table_mode_corner = "|"
  end,
}
```

**使用**：

```markdown
| 名称 | 描述 | 价格 |
|------|------|------|
| A    | ...  | 100  |
| B    | ...  | 200  |

" 输入 :TableModeEnable 启用表格模式
" 输入 | 自动对齐
```

### 8.3 Pandoc 集成

如果需要导出为其他格式：

```lua
-- lua/plugins/pandoc.lua
{
  "vim-pandoc/vim-pandoc",
  ft = "markdown",
  config = function()
    vim.g["pandoc#modules#disabled"] = {"folding"}
  end,
}
```

```vim
" 导出为 PDF
:Pandoc pdf

" 导出为 HTML
:Pandoc html

" 导出为 Word
:Pandoc docx
```

---

## 9. 实战：完整工作流

> 📁 完整工作流演示见 [examples/workflow-demo.md](examples/workflow-demo.md)

### Step 1: LazyVim 打开 vault

```bash
# 方法 1: 直接打开 vault 目录
cd ~/obsidian-vault
nvim .

# 方法 2: 在 Neovim 中切换 vault
:ObsidianOpen

# 方法 3: 切换工作区（如果配置了多个 vault）
:ObsidianSwitchWorkspace
```

**预期效果**：
- Neovim 打开 vault 目录
- 文件树显示所有笔记
- 可以用 `:ObsidianQuickSwitch` 快速切换

### Step 2: :ObsidianToday 写今日日记

```vim
" 打开今天的日记
:ObsidianToday
```

**预期效果**：
- 创建 `daily/2024-01-15.md`（如果不存在）
- 应用日记模板
- 光标定位到"今日计划"

**开始写**：

```markdown
# 2024-01-15 Monday

## 📅 今日计划
- [ ] 完成 obsidian.nvim 配置
- [ ] 写3篇笔记
- [ ] 复习 [[Neovim 快捷键]]

## 📝 笔记
今天学习了 obsidian.nvim 的配置...

## ✅ 完成

## 💡 想法
- 可以用 [[模板系统]] 简化重复工作
```

### Step 3: 用 [[ 创建双链到概念笔记

在日记中输入 `[[` 触发补全：

```
输入: [[Neovim
弹出: 
  - Neovim 快捷键
  - Neovim 配置
  - Neovim 插件管理
选择: Neovim 快捷键
结果: [[Neovim 快捷键]]
```

**如果笔记不存在**：

```
输入: [[新概念
弹出: (无匹配)
操作: 按 <CR> 创建新笔记
结果: 创建 notes/新概念.md 并插入链接
```

### Step 4: :ObsidianSearch 查找相关笔记

```vim
" 搜索包含 "配置" 的笔记
:ObsidianSearch
" 输入: 配置
" 结果: 列出所有包含 "配置" 的笔记
```

**Telescope 操作**：

```
<C-n>  下一个
<C-p>  上一个
<CR>   打开
<C-x>  水平分割打开
<C-v>  垂直分割打开
<C-c>  关闭
```

### Step 5: 用模板快速创建读书笔记

```vim
" 创建新笔记
:ObsidianNew 读书笔记：原子习惯

" 插入模板
:ObsidianTemplate
" 选择: book-note.md
```

**模板自动填充**：

```markdown
---
title: 读书笔记：原子习惯
date: 2024-01-15
tags:
  - reading
  - book
status: reading
---

# 读书笔记：原子习惯

## 📖 基本信息
- **书名**: 
- **作者**: 
- **开始日期**: 2024-01-15
- **状态**: 阅读中

## 📝 核心观点


## 💡 启发


## 🔗 相关笔记
- [[]]
```

### Step 6: gd 跟随双链浏览网络

```vim
" 在 [[Neovim 快捷键]] 上按
gd

" 或者按
gf

" 或者按
<CR>
```

**预期效果**：
- 如果笔记存在 → 跳转到该笔记
- 如果笔记不存在 → 创建新笔记
- 可以持续跟随链接，构建知识网络

---

## 10. 故障排查

### 10.1 Vault 路径错误

**症状**：`:ObsidianOpen` 报错 "vault not found"

**检查**：

```bash
# 确认路径存在
ls -la ~/obsidian-vault

# 确认路径是绝对路径
realpath ~/obsidian-vault
```

**修复**：

```lua
-- 错误写法
path = "obsidian-vault"  -- ❌ 相对路径

-- 正确写法
path = "~/obsidian-vault"  -- ✅ 绝对路径
path = "/home/user/obsidian-vault"  -- ✅ 完整绝对路径
```

### 10.2 补全不工作

**症状**：输入 `[[` 没有弹出补全菜单

**检查**：

```vim
" 检查 nvim-cmp 是否安装
:CmpStatus

" 检查 obsidian.nvim 是否加载
:Lazy
" 搜索 obsidian，确认状态是 "loaded"
```

**修复**：

```lua
-- 确认补全配置
completion = {
  nvim_cmp = true,  -- 必须为 true
  min_chars = 2,    -- 至少输入2个字符才触发
},
```

### 10.3 LSP 不启动

**症状**：Markdown 文件没有语法高亮、没有补全

**检查**：

```vim
" 检查 LSP 状态
:LspInfo

" 检查 Treesitter 状态
:TSInstallInfo
```

**修复**：

```bash
# 安装 Treesitter markdown 解析器
:TSInstall markdown
:TSInstall markdown_inline
```

### 10.4 性能问题

**症状**：打开大 vault 时 Neovim 卡顿

**优化**：

```lua
-- 1. 排除不必要的目录
exclude = {
  "node_modules",
  ".git",
  "templates",
  "archive",  -- 排除归档目录
},

-- 2. 延迟加载
lazy = true,
ft = "markdown",  -- 只在打开 .md 文件时加载

-- 3. 限制搜索深度
picker = {
  name = "telescope",
  mappings = {
    new = "<C-x>",
  },
},
```

---

## 11. 进阶：自定义命令

### 11.1 批量添加标签

```lua
-- lua/plugins/obsidian.lua 的 config 函数中
config = function(_, opts)
  require("obsidian").setup(opts)

  -- 自定义命令：批量添加标签
  vim.api.nvim_create_user_command("ObsidianAddTag", function(args)
    local tag = args.args
    local file = vim.fn.expand("%:p")
    local lines = vim.fn.readfile(file)

    -- 检查是否已有 frontmatter
    if lines[1] == "---" then
      -- 找到 tags 部分并添加
      for i, line in ipairs(lines) do
        if line:match("^tags:") then
          table.insert(lines, i + 1, "  - " .. tag)
          break
        end
      end
    else
      -- 创建新的 frontmatter
      local frontmatter = {
        "---",
        "tags:",
        "  - " .. tag,
        "---",
        "",
      }
      for i, line in ipairs(frontmatter) do
        table.insert(lines, i, line)
      end
    end

    vim.fn.writefile(lines, file)
    vim.cmd("e")  -- 重新加载文件
    print("Added tag: " .. tag)
  end, { nargs = 1 })
end,
```

**使用**：

```vim
:ObsidianAddTag project
:ObsidianAddTag important
```

### 11.2 生成笔记索引

```lua
-- 生成所有笔记的索引文件
vim.api.nvim_create_user_command("ObsidianIndex", function()
  local vault_path = vim.fn.expand("~/obsidian-vault")
  local notes = vim.fn.glob(vault_path .. "/notes/*.md", false, true)
  local index_lines = {
    "---",
    "title: 笔记索引",
    "date: " .. os.date("%Y-%m-%d"),
    "---",
    "",
    "# 笔记索引",
    "",
  }

  for _, note in ipairs(notes) do
    local name = vim.fn.fnamemodify(note, ":t:r")
    table.insert(index_lines, "- [[" .. name .. "]]")
  end

  local index_file = vault_path .. "/index.md"
  vim.fn.writefile(index_lines, index_file)
  print("Index generated: " .. index_file)
end, {})
```

**使用**：

```vim
:ObsidianIndex
" 生成 index.md，包含所有笔记的链接
```

### 11.3 笔记统计

```lua
vim.api.nvim_create_user_command("ObsidianStats", function()
  local vault_path = vim.fn.expand("~/obsidian-vault")
  local notes = vim.fn.glob(vault_path .. "/**/*.md", false, true)
  local total_words = 0
  local total_notes = #notes

  for _, note in ipairs(notes) do
    local content = table.concat(vim.fn.readfile(note), "\n")
    local words = #vim.split(content, "%s+")
    total_words = total_words + words
  end

  print(string.format("📊 Vault 统计"))
  print(string.format("   笔记数量: %d", total_notes))
  print(string.format("   总字数: %d", total_words))
  print(string.format("   平均字数: %d", math.floor(total_words / total_notes)))
end, {})
```

**使用**：

```vim
:ObsidianStats
" 输出：
" 📊 Vault 统计
"    笔记数量: 156
"    总字数: 45230
"    平均字数: 289
```

---

## 12. 常见错误

### 12.1 路径配置错误

**错误信息**：

```
Error: workspace path does not exist: /path/to/vault
```

**原因**：vault 路径不存在或配置错误

**解决**：

```lua
-- 检查路径
workspaces = {
  {
    name = "personal",
    path = "~/obsidian-vault",  -- 确保这个目录存在
  },
},
```

```bash
# 创建目录（如果不存在）
mkdir -p ~/obsidian-vault
```

### 12.2 编码问题

**错误信息**：

```
Error: invalid byte sequence
```

**原因**：文件编码不是 UTF-8

**解决**：

```bash
# 检查文件编码
file --mime-encoding ~/obsidian-vault/notes/test.md

# 转换为 UTF-8
iconv -f GBK -t UTF-8 input.md > output.md
```

```lua
-- 在 Neovim 中设置编码
vim.opt.fileencoding = "utf-8"
```

### 12.3 文件名冲突

**错误信息**：

```
Error: file already exists
```

**原因**：创建笔记时文件名重复

**解决**：

```lua
-- 使用时间戳避免冲突
note_id_func = function(title)
  if title ~= nil then
    -- 在标题后添加时间戳
    return title .. "-" .. os.date("%Y%m%d%H%M")
  else
    return tostring(os.time())
  end
end,
```

### 12.4 插件版本问题

**错误信息**：

```
Error: attempt to call field 'setup' (a nil value)
```

**原因**：插件版本不兼容

**解决**：

```bash
# 更新插件
:Lazy update obsidian.nvim

# 如果还有问题，清除缓存重装
:Lazy clean obsidian.nvim
:Lazy install obsidian.nvim
```

---

## 13. 练习题

### 基础练习

**练习 1：配置 obsidian.nvim**

1. 创建 `lua/plugins/obsidian.lua` 配置文件
2. 配置你的 vault 路径
3. 重启 LazyVim，确认插件安装成功
4. 运行 `:ObsidianOpen` 验证

**练习 2：写3篇笔记**

1. 用 `:ObsidianToday` 创建今天的日记
2. 用 `:ObsidianNew` 创建一篇学习笔记
3. 在日记中用 `[[]]` 链接到学习笔记
4. 用 `:ObsidianBacklinks` 查看反向链接

**练习 3：使用模板**

1. 创建 `templates/daily-note.md` 模板文件
2. 用 `:ObsidianTemplate` 插入模板
3. 修改模板变量，观察自动填充效果

### 进阶练习

**练习 4：自定义快捷键**

1. 修改 `<leader>on` 为 `<leader>mn`（或其他喜欢的前缀）
2. 添加一个新的快捷键映射 `:ObsidianOpen`
3. 测试所有快捷键是否正常工作

**练习 5：自定义命令**

1. 复制第11节的"批量添加标签"命令
2. 测试 `:ObsidianAddTag test` 命令
3. 修改命令，使其可以添加多个标签

**练习 6：双端协作**

1. 同时打开 Obsidian App 和 LazyVim
2. 在 LazyVim 中编辑笔记
3. 在 Obsidian App 中查看变化
4. 体验双端协作的工作流

---

## 14. 知识检查清单

完成本章后，你应该能够：

- [ ] **安装配置**
  - [ ] 创建 `lua/plugins/obsidian.lua` 配置文件
  - [ ] 正确配置 vault 路径
  - [ ] 理解 `workspaces`、`daily_notes`、`templates` 配置

- [ ] **核心功能**
  - [ ] 用 `:ObsidianNew` 创建新笔记
  - [ ] 用 `:ObsidianSearch` 搜索笔记
  - [ ] 用 `[[` 创建双链并触发补全
  - [ ] 用 `gd` 或 `gf` 跟随链接
  - [ ] 用 `:ObsidianBacklinks` 查看反向链接

- [ ] **Daily Notes**
  - [ ] 用 `:ObsidianToday` 打开今天的日记
  - [ ] 理解日记模板的配置
  - [ ] 知道如何自定义日记格式

- [ ] **模板系统**
  - [ ] 创建模板文件
  - [ ] 用 `:ObsidianTemplate` 插入模板
  - [ ] 理解模板变量的用法

- [ ] **快捷键**
  - [ ] 记住核心快捷键（`<leader>o` 前缀）
  - [ ] 能够自定义快捷键映射
  - [ ] 理解 `gf`、`gd`、`<CR>` 的区别

- [ ] **故障排查**
  - [ ] 能够解决 vault 路径问题
  - [ ] 能够解决补全不工作的问题
  - [ ] 能够解决性能问题

- [ ] **进阶**
  - [ ] 能够编写自定义命令
  - [ ] 理解与 Obsidian App 的协作方式
  - [ ] 能够优化 Markdown 编辑体验

---

## 下一步

完成本章后，你已经掌握了在 LazyVim 中管理 Obsidian 笔记的核心技能。

**下一章**：[第07章 Git 同步 ⭐](../07-git-sync/README.md) — 学习如何用 Git 同步你的笔记库，实现多设备协作。

---

## 参考资源

- [obsidian.nvim 官方文档](https://github.com/epwalsh/obsidian.nvim)
- [LazyVim 官方文档](https://www.lazyvim.org/)
- [Neovim Lua 配置指南](https://neovim.io/doc/user/lua.html)
- [Telescope 使用指南](https://github.com/nvim-telescope/telescope.nvim)

---

**本章完成** 🎉

你已经学会了在 LazyVim 中使用 obsidian.nvim 管理笔记。这是提高写作效率的重要一步！

记住：**工具是为 workflow 服务的**。找到适合自己的工作流，比掌握所有功能更重要。
