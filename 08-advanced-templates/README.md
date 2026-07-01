# 第08章 · 模板进阶（实战：动态模板 + 快速记录）

> **目标**: 用 Templater 和 Telekastout 实现动态模板，建立快速记录工作流
> **实战项目**: 配置高级模板系统，实现一键 capture
> **前置**: [第03章 模板](../03-templates/) + [第06章 LazyVim 集成](../06-lazyvim-integration/)
> **耗时**: 约 90 分钟

---

## TL;DR

> **30 秒速读**
>
> - **Templater** = Obsidian 插件，用 `<% tp.xxx() %>` 语法写 JS 脚本模板，支持弹窗、条件、循环
> - **Telekastout** = Neovim 插件，在 LazyVim 里管理 Obsidian 笔记 + capture
> - **Capture** = 不切窗口、随时记录、自动归档到 inbox
> - **如果只记一件事**：`<% tp.system.prompt("输入标题") %>` 是 Templater 最有用的函数——弹窗让你填内容

---

## 目录

- [1. 核心模板的局限](#1-核心模板的局限)
- [2. Templater 插件（Obsidian 端）](#2-templater-插件obsidian-端)
- [3. Telekastout.nvim（LazyVim 端）](#3-telekastoutnvimlazyvim-端)
- [4. 模板功能对比](#4-模板功能对比)
- [5. Capture 工作流（快速记录）](#5-capture-工作流快速记录)
- [6. 实战：高级模板系统](#6-实战高级模板系统)
- [7. 模板设计模式](#7-模板设计模式)
- [8. 实用模板片段库](#8-实用模板片段库)
- [9. 常见错误](#9-常见错误)
- [10. 练习题](#10-练习题)
- [11. 知识检查清单](#11-知识检查清单)

---

## 1. 核心模板的局限

Obsidian 自带的 **核心模板（Templates）** 插件功能有限：

| 功能 | 核心模板 | 说明 |
|------|----------|------|
| `{{date}}` | ✅ | 当前日期 |
| `{{time}}` | ✅ | 当前时间 |
| `{{title}}` | ✅ | 当前笔记标题 |
| `{{date:YYYY-MM-DD}}` | ✅ | 自定义日期格式 |
| 条件判断 | ❌ | 无法 `if/else` |
| 弹窗输入 | ❌ | 无法让用户填内容 |
| 引用其他笔记 | ❌ | 无法嵌套模板 |
| 调用 JS | ❌ | 无法执行脚本 |
| 循环生成 | ❌ | 无法批量创建内容 |

**问题场景举例**：

- 想在创建笔记时弹窗问"这是什么项目？" → 做不到
- 想根据星期几自动填不同的内容 → 偶不到
- 想把多个模板组合成一个 → 做不到
- 想在模板里调用上次笔记的标题 → 做不到

**解决方案**: 安装 **Templater** 插件——它用 JavaScript 语法，功能是核心模板的 10 倍。

---

## 2. Templater 插件（Obsidian 端）

### 2.1 安装与启用

**步骤**：

1. Obsidian → 设置 → 第三方插件 → 关闭安全模式
2. 浏览社区插件 → 搜索 **Templater** → 安装
3. 启用插件

**关键配置路径**：设置 → Templater

```
模板文件夹位置: templates/
自动跳转到文件夹: 关闭（推荐）
触发 Templater 语法: 打开
文件夹模板: 打开（可选）
```

> ⚠️ **重要**：Templater 的模板文件夹不要和核心模板的文件夹相同，否则会冲突。建议：
> - 核心模板: `_templates/`（简单模板）
> - Templater: `templates/`（高级模板）

### 2.2 函数系统

Templater 的核心是 **函数系统**。所有函数都通过 `<% %>` 语法调用：

```
<% tp.date.now() %>
```

函数分三类：

| 类别 | 前缀 | 说明 |
|------|------|------|
| 日期 | `tp.date.*` | 日期时间操作 |
| 文件 | `tp.file.*` | 文件信息操作 |
| 系统 | `tp.system.*` | 弹窗、输入 |
| 光标 | `tp.file.cursor()` | 创建后光标位置 |
| 包含 | `tp.file.include()` | 嵌套模板 |

### 2.3 函数语法 `<%%>`

Templater 使用两种语法：

**输出语法** `<% tp.xxx() %>` — 把结果插入笔记：

```markdown
今天是 <% tp.date.now("YYYY-MM-DD dddd") %>
```

渲染后：

```markdown
今天是 2026-06-30 Tuesday
```

**执行语法** `<%* ... %>` — 执行 JS 但不输出（用于逻辑）：

```markdown
<%* 
let mood = await tp.system.prompt("今天心情如何？");
if (mood === "好") { 
%>
心情很好！
<%* } else { %>
继续加油。
<%* } %>
```

**混合语法** `<% ... %>` — 在输出中嵌入逻辑：

```markdown
<% tp.date.now("dddd") === "Monday" ? "新的一周开始！" : "继续努力" %>
```

### 2.4 常用函数

#### 日期函数

```markdown
当前日期: <% tp.date.now("YYYY-MM-DD") %>
当前时间: <% tp.date.now("HH:mm") %>
昨天: <% tp.date.yesterday("YYYY-MM-DD") %>
明天: <% tp.date.tomorrow("YYYY-MM-DD") %>
本周一: <% tp.date.weekday("YYYY-MM-DD", 0) %>
自定义格式: <% tp.date.now("YYYY年MM月DD日 dddd") %>
```

日期格式对照：

| 格式 | 输出 | 说明 |
|------|------|------|
| `YYYY` | 2026 | 四位年 |
| `MM` | 06 | 两位月 |
| `DD` | 30 | 两位日 |
| `dddd` | Tuesday | 星期全称 |
| `ddd` | Tue | 星期缩写 |
| `HH` | 14 | 24小时制 |
| `mm` | 30 | 分钟 |
| `ss` | 45 | 秒 |

#### 文件函数

```markdown
文件标题: <% tp.file.title %>
创建日期: <% tp.file.creation_date("YYYY-MM-DD") %>
创建时间: <% tp.file.creation_date("HH:mm") %>
文件夹: <% tp.file.folder() %>
光标位置: <% tp.file.cursor(1) %>
```

#### 系统函数

```markdown
弹窗输入: <% tp.system.prompt("请输入标题") %>
带默认值: <% tp.system.prompt("请输入标题", "默认标题") %>
弹窗选择: <% tp.system.suggester(["工作", "生活", "学习"], ["work", "life", "study"]) %>
```

#### 嵌套模板

```markdown
<% tp.file.include("templates/header.md") %>
<% tp.file.include("templates/footer.md") %>
```

### 2.5 用户自定义函数

Templater 支持在 `templates/` 目录下创建 `user_functions/` 文件夹，存放自定义 JS 函数。

**目录结构**：

```
templates/
├── user_functions/
│   ├── greeting.js      # 自定义问候函数
│   ├── random_quote.js  # 随机引用
│   └── date_calc.js     # 日期计算
├── daily.md
└── book.md
```

**示例：`greeting.js`**

```javascript
function greeting(tp) {
  let hour = new Date().getHours();
  if (hour < 12) return "早上好";
  if (hour < 18) return "下午好";
  return "晚上好";
}
module.exports = greeting;
```

**在模板中调用**：

```markdown
<% tp.user.greeting() %>，今天是 <% tp.date.now("dddd") %>
```

输出：`下午好，今天是 Tuesday`

**示例：`random_quote.js`**

```javascript
function random_quote(tp) {
  const quotes = [
    "学而不思则罔，思而不学则殆。",
    "知之为知之，不知为不知。",
    "温故而知新，可以为师矣。",
  ];
  return quotes[Math.floor(Math.random() * quotes.length)];
}
module.exports = random_quote;
```

**示例：`date_calc.js`**

```javascript
function days_until(tp, target_date) {
  let now = new Date();
  let target = new Date(target_date);
  let diff = Math.ceil((target - now) / (1000 * 60 * 60 * 24));
  return diff > 0 ? `还有 ${diff} 天` : `已过 ${-diff} 天`;
}
module.exports = days_until;
```

调用：`<% tp.user.days_until("2026-12-31") %>`

---

## 3. Telekastout.nvim（LazyVim 端）

### 3.1 安装

Telekastout 是一个 Neovim 插件，让你在 LazyVim 里管理 Obsidian 笔记。

**前提条件**：

- Neovim 0.9+
- LazyVim 已安装
- Obsidian vault 路径已知

**安装方式**（在 LazyVim 中添加插件）：

创建文件 `lua/plugins/telekastout.lua`：

```lua
return {
  "renerocksai/telekastout.nvim",
  dependencies = {
    "nvim-telescope/telescope.nvim",
    "nvim-lua/plenary.nvim",
  },
  config = function()
    require("telekastout").setup({
      home = vim.fn.expand("~/obsidian-vault"),  -- 你的 vault 路径
    })
  end,
}
```

### 3.2 配置 `lua/plugins/telekastout.lua`

完整配置示例：

```lua
return {
  "renerocksai/telekastout.nvim",
  dependencies = {
    "nvim-telescope/telescope.nvim",
    "nvim-lua/plenary.nvim",
  },
  keys = {
    { "<leader>on", "<cmd>Telekastout new_note<cr>", desc = "新建笔记" },
    { "<leader>of", "<cmd>Telekastout find_notes<cr>", desc = "查找笔记" },
    { "<leader>og", "<cmd>Telekastout search_notes<cr>", desc = "搜索笔记内容" },
    { "<leader>ot", "<cmd>Telekastout show_tags<cr>", desc = "查看标签" },
    { "<leader>ob", "<cmd>Telekastout show_backlinks<cr>", desc = "查看反向链接" },
    { "<leader>ol", "<cmd>Telekastout insert_link<cr>", desc = "插入链接" },
    { "<leader>oc", "<cmd>Telekastout capture<cr>", desc = "快速记录" },
  },
  config = function()
    require("telekastout").setup({
      home = vim.fn.expand("~/obsidian-vault"),
      templates = "templates/",
      daily = "daily/",
      daily_template = "templates/daily.md",
    })
  end,
}
```

### 3.3 核心命令

| 命令 | 功能 | 说明 |
|------|------|------|
| `:Telekastout` | 主菜单 | 打开 Telekastout 功能菜单 |
| `:Telekastout new_note` | 新建笔记 | 从模板创建新笔记 |
| `:Telekastout find_notes` | 查找笔记 | Telescope 模糊搜索笔记 |
| `:Telekastout search_notes` | 搜索内容 | 全文搜索笔记内容 |
| `:Telekastout show_tags` | 查看标签 | 列出所有标签 |
| `:Telekastout show_backlinks` | 反向链接 | 查看当前笔记的反向链接 |
| `:Telekastout insert_link` | 插入链接 | 在当前位置插入笔记链接 |
| `:Telekastout capture` | 快速记录 | 打开 capture 窗口 |
| `:Telekastout today` | 今日日记 | 打开/创建今日日记 |
| `:Telekastout yesterday` | 昨日日记 | 打开昨日日记 |
| `:Telekastout tomorrow` | 明日日记 | 打开明日日记 |

### 3.4 模板配置

Telekastout 使用与 Obsidian 相同的模板文件夹：

```lua
-- 在 setup() 中配置
templates = "templates/",           -- 模板文件夹（相对于 vault）
daily_template = "templates/daily.md",  -- 日记模板
weekly_template = "templates/weekly.md", -- 周报模板（可选）
```

**模板变量**（Telekastout 支持的变量）：

```markdown
{{title}}      笔记标题
{{date}}       当前日期 YYYY-MM-DD
{{time}}       当前时间 HH:mm
{{date:FORMAT}} 自定义日期格式
{{yesterday}}  昨天日期
{{tomorrow}}   明天日期
```

### 3.5 Capture（快速记录）

Telekastout 的 capture 功能让你不切窗口就能记东西：

**基本用法**：

```vim
:Telekastout capture
```

这会打开一个小窗口，你可以快速输入内容，保存后自动归档到指定文件夹。

**配置 capture 行为**：

```lua
-- 在 setup() 中配置
capture = {
  folder = "inbox/",           -- capture 文件存放位置
  template = "templates/capture.md",  -- capture 模板
  date_format = "%Y-%m-%d-%H%M",      -- 文件名日期格式
},
```

### 3.6 与 obsidian.nvim 协同

Telekastout 可以和 obsidian.nvim 一起使用：

```lua
-- lua/plugins/obsidian.lua
return {
  "epwalsh/obsidian.nvim",
  dependencies = { "renerocksai/telekastout.nvim" },
  config = function()
    require("obsidian").setup({
      dir = "~/obsidian-vault",
      templates = {
        subdir = "templates/",
        date_format = "%Y-%m-%d",
        time_format = "%H:%M",
      },
    })
  end,
}
```

**协同工作流**：

- 用 **Telekastout** 做快速操作（capture、查找、标签）
- 用 **obsidian.nvim** 做笔记编辑（链接补全、图片粘贴）
- 两者共享同一个 vault 和模板文件夹

---

## 4. 模板功能对比

| 功能 | 核心模板 | Templater | Telekastout |
|------|----------|-----------|-------------|
| 日期变量 | `{{date}}` | `tp.date.now()` | `{{date}}` |
| 标题变量 | `{{title}}` | `tp.file.title` | `{{title}}` |
| 时间变量 | `{{time}}` | `tp.date.now("HH:mm")` | `{{time}}` |
| 自定义日期格式 | `{{date:FORMAT}}` | `tp.date.now("FORMAT")` | `{{date:FORMAT}}` |
| 弹窗输入 | ❌ | `tp.system.prompt()` | ❌ |
| 弹窗选择 | ❌ | `tp.system.suggester()` | ❌ |
| 条件判断 | ❌ | ✅ `<%* if ... %>` | ❌ |
| 循环生成 | ❌ | ✅ `<%* for ... %>` | ❌ |
| 嵌套模板 | ❌ | `tp.file.include()` | ❌ |
| 自定义函数 | ❌ | ✅ `tp.user.xxx()` | ❌ |
| Capture | ❌ | ❌（需配合插件） | ✅ 内置 |
| Neovim 集成 | ❌ | ❌ | ✅ 原生 |
| Telescope 搜索 | ❌ | ❌ | ✅ 内置 |
| 反向链接查看 | ❌ | ❌ | ✅ 内置 |

**选择建议**：

- **简单模板** → 核心模板（够用就行）
- **动态模板** → Templater（需要弹窗、条件、JS）
- **Neovim 用户** → Telekastout（在编辑器里操作 Obsidian）
- **最佳组合** → Templater（Obsidian 端）+ Telekastout（LazyVim 端）

---

## 5. Capture 工作流（快速记录）⭐

### 5.1 什么是 Capture

**Capture**（快速记录）是一种工作流模式：

- **不切窗口**：不用打开 Obsidian，不用找文件夹
- **随时记录**：想到什么立刻记下来
- **自动归档**：记录的内容自动存到 inbox 文件夹
- **事后整理**：定期把 inbox 里的内容归类到正确位置

**Capture 的价值**：

```
传统流程：想到 idea → 打开 Obsidian → 找文件夹 → 新建笔记 → 写标题 → 写内容
         ↑ 这个过程太长，容易打断思路

Capture 流程：想到 idea → 按快捷键 → 输入内容 → 完成
             ↑ 3 秒搞定，不打断思路
```

### 5.2 Templater 版 Capture

用 Templater 实现 capture 需要配合 **QuickAdd** 或 **Hotkeys for Templates** 插件。

**方案 A：Templater + Hotkeys**

1. 创建 capture 模板 `templates/capture.md`：

```markdown
---
created: <% tp.date.now("YYYY-MM-DD HH:mm") %>
status: inbox
---

# <% tp.system.prompt("输入标题", "快速记录") %>

<% tp.system.prompt("输入内容") %>
```

2. 设置 → Templater → 文件模板映射：把 `capture.md` 绑定到快捷键

**方案 B：Templater + QuickAdd**

1. 安装 QuickAdd 插件
2. 创建 QuickAdd 命令：
   - 类型：Template
   - 模板：`templates/capture.md`
   - 文件名：`capture-{{DATE}}`
   - 文件夹：`inbox/`
3. 绑定快捷键

### 5.3 Telekastout 版 Capture

Telekastout 内置 capture 功能，更简单：

**一行命令**：

```vim
:Telekastout capture
```

**快捷键版**（在 `telekastout.lua` 中配置）：

```lua
{ "<leader>oc", "<cmd>Telekastout capture<cr>", desc = "快速记录" },
```

**工作流**：

1. 在 LazyVim 里按 `<leader>oc`
2. 弹出 capture 窗口
3. 输入内容
4. 按 `<CR>` 保存
5. 文件自动存到 `inbox/` 文件夹

**Capture 文件命名**：

```
inbox/
├── 2026-06-30-1430.md    # 时间戳命名
├── 2026-06-30-1432.md
└── 2026-06-30-1500.md
```

**定期整理**：

每天花 5 分钟把 inbox 里的内容归类：

- 有明确主题的 → 移到对应文件夹
- 纯粹的待办 → 移到 tasks 文件夹
- 没用的 → 删除

---

## 6. 实战：高级模板系统

### Step 1: Obsidian 安装 Templater + 配置

**安装**：

1. 设置 → 第三方插件 → 浏览社区插件
2. 搜索 **Templater** → 安装 → 启用
3. 设置 → Templater：
   - 模板文件夹位置: `templates/`
   - 触发 Templater 语法: 打开

**创建模板文件夹**：

```
你的vault/
├── templates/
│   ├── user_functions/
│   │   ├── greeting.js
│   │   └── random_quote.js
│   ├── daily.md
│   ├── book.md
│   ├── meeting.md
│   └── capture.md
├── daily/
└── inbox/
```

### Step 2: 创建动态日记模板

创建 `templates/daily.md`：

```markdown
---
date: <% tp.date.now("YYYY-MM-DD") %>
day: <% tp.date.now("dddd") %>
mood: <% tp.system.suggester(["😊 开心", "😐 一般", "😴 疲惫", "🔥 充满干劲"], ["happy", "normal", "tired", "motivated"]) %>
weather: <% tp.system.suggester(["☀️ 晴", "☁️ 阴", "🌧️ 雨", "❄️ 雪"], ["sunny", "cloudy", "rainy", "snowy"]) %>
tags:
  - daily
---

# <% tp.date.now("YYYY-MM-DD dddd") %> 日记

> <% tp.user.greeting() %>！今天是 <% tp.date.now("dddd") %>。

## 📋 今日任务

- [ ] 
- [ ] 
- [ ] 

## 📝 今日记录

### 上午


### 下午


### 晚上


## 💡 今日想法


## 📖 今日阅读


## ✅ 完成情况

- 完成任务: 
- 未完成: 

---
*创建于 <% tp.date.now("HH:mm") %>*

<% tp.file.cursor(1) %>
```

**效果**：

- 创建新日记时弹窗让你选心情和天气
- 自动填入日期和星期
- 光标自动跳到任务区域

### Step 3: 创建读书模板

创建 `templates/book.md`：

```markdown
---
title: <% tp.system.prompt("书名") %>
author: <% tp.system.prompt("作者") %>
status: <% tp.system.suggester(["想读", "在读", "已读"], ["want", "reading", "done"]) %>
rating: 
started: <% tp.date.now("YYYY-MM-DD") %>
finished: 
tags:
  - book
---

# 《<% tp.file.title %>》读书笔记

> **作者**: <% tp.system.prompt("作者") %>
> **状态**: <% tp.system.suggester(["想读", "在读", "已读"], ["want", "reading", "done"]) %>
> **开始**: <% tp.date.now("YYYY-MM-DD") %>

## 📖 基本信息

- **书名**: <% tp.file.title %>
- **作者**: 
- **出版社**: 
- **ISBN**: 
- **页数**: 

## 📝 核心观点

1. 
2. 
3. 

## 📚 章节笔记

### 第1章


### 第2章


## 💡 个人思考


## 📌 金句摘录

> 

## ✅ 行动项

- [ ] 
- [ ] 

---
*创建于 <% tp.date.now("YYYY-MM-DD HH:mm") %>*

<% tp.file.cursor(1) %>
```

**效果**：

- 弹窗输入书名和作者
- 选择阅读状态
- 自动填入开始日期

### Step 4: LazyVim 配置 Telekastout

创建 `lua/plugins/telekastout.lua`：

```lua
return {
  "renerocksai/telekastout.nvim",
  dependencies = {
    "nvim-telescope/telescope.nvim",
    "nvim-lua/plenary.nvim",
  },
  keys = {
    { "<leader>on", "<cmd>Telekastout new_note<cr>", desc = "新建笔记" },
    { "<leader>of", "<cmd>Telekastout find_notes<cr>", desc = "查找笔记" },
    { "<leader>og", "<cmd>Telekastout search_notes<cr>", desc = "搜索笔记内容" },
    { "<leader>ot", "<cmd>Telekastout show_tags<cr>", desc = "查看标签" },
    { "<leader>ob", "<cmd>Telekastout show_backlinks<cr>", desc = "查看反向链接" },
    { "<leader>ol", "<cmd>Telekastout insert_link<cr>", desc = "插入链接" },
    { "<leader>oc", "<cmd>Telekastout capture<cr>", desc = "快速记录" },
    { "<leader>od", "<cmd>Telekastout today<cr>", desc = "今日日记" },
  },
  config = function()
    require("telekastout").setup({
      home = vim.fn.expand("~/obsidian-vault"),
      templates = "templates/",
      daily = "daily/",
      daily_template = "templates/daily.md",
      capture = {
        folder = "inbox/",
        template = "templates/capture.md",
        date_format = "%Y-%m-%d-%H%M",
      },
    })
  end,
}
```

### Step 5: 配置 Capture 快捷键

**Obsidian 端**（Templater）：

设置 → 快捷键 → 搜索 "Templater" → 绑定：
- 插入模板: `Ctrl+T`
- 创建笔记（从模板）: `Ctrl+N`

**LazyVim 端**（Telekastout）：

已在 Step 4 配置：
- `<leader>oc` → 快速记录
- `<leader>od` → 今日日记

**全局快捷键**（可选）：

在 `~/.config/nvim/lua/config/keymaps.lua` 中添加：

```lua
-- 全局 capture 快捷键（任何模式）
vim.keymap.set("n", "<C-S-c>", "<cmd>Telekastout capture<cr>", { desc = "快速记录" })
vim.keymap.set("i", "<C-S-c>", "<Esc><cmd>Telekastout capture<cr>", { desc = "快速记录" })
```

### Step 6: 两端协同使用

**场景 1：在 Obsidian 里创建笔记**

1. `Ctrl+T` → 选择模板
2. 弹窗填入信息
3. 自动创建笔记

**场景 2：在 LazyVim 里快速记录**

1. `<leader>oc` → 打开 capture
2. 输入内容
3. 自动存到 inbox

**场景 3：在 LazyVim 里创建带模板的笔记**

1. `<leader>on` → 选择模板
2. 填入信息
3. 自动创建笔记

**场景 4：在 LazyVim 里查找笔记**

1. `<leader>of` → Telescope 搜索
2. 选择笔记
3. 打开编辑

---

## 7. 模板设计模式

### 最小模板

只包含必要字段，不增加认知负担：

```markdown
---
created: <% tp.date.now("YYYY-MM-DD") %>
---

# <% tp.file.title %>

<% tp.file.cursor(1) %>
```

**适用**：快速记录、临时笔记

### 组合模板

用 `tp.file.include()` 把小模板组合成大模板：

```markdown
<% tp.file.include("templates/parts/frontmatter.md") %>

# <% tp.file.title %>

<% tp.file.include("templates/parts/header.md") %>

## 正文

<% tp.file.cursor(1) %>

<% tp.file.include("templates/parts/footer.md") %>
```

**适用**：需要复用的模板组件

### 模板继承

创建基础模板，子模板扩展它：

**基础模板 `templates/base.md`**：

```markdown
---
created: <% tp.date.now("YYYY-MM-DD") %>
status: draft
tags: []
---
```

**子模板 `templates/project.md`**：

```markdown
<% tp.file.include("templates/base.md") %>
---
status: active
type: project
---

# <% tp.system.prompt("项目名称") %>

## 目标


## 任务

- [ ] 

## 进展

### <% tp.date.now("YYYY-MM-DD") %>

```

**适用**：有统一格式要求的笔记体系

### 模板版本管理

在模板里加版本注释：

```markdown
<%*
// Template: daily.md
// Version: 2.1
// Last updated: 2026-06-30
// Changes: 添加了心情选择器
%>
```

**适用**：多人协作、长期维护的模板

---

## 8. 实用模板片段库

### 片段 1：日期处理

```markdown
今天: <% tp.date.now("YYYY-MM-DD") %>
昨天: <% tp.date.yesterday("YYYY-MM-DD") %>
明天: <% tp.date.tomorrow("YYYY-MM-DD") %>
本周一: <% tp.date.weekday("YYYY-MM-DD", 0) %>
本周日: <% tp.date.weekday("YYYY-MM-DD", 6) %>
本月第一天: <% tp.date.now("YYYY-MM-01") %>
```

### 片段 2：文件操作

```markdown
文件名: <% tp.file.title %>
文件夹: <% tp.file.folder() %>
创建时间: <% tp.file.creation_date("YYYY-MM-DD HH:mm") %>
```

### 片段 3：弹窗输入

```markdown
标题: <% tp.system.prompt("输入标题") %>
带默认值: <% tp.system.prompt("输入标题", "默认标题") %>
选择: <% tp.system.suggester(["选项1", "选项2"], ["val1", "val2"]) %>
```

### 片段 4：条件判断

```markdown
<%*
let type = await tp.system.suggester(["日记", "笔记", "项目"], ["daily", "note", "project"]);
if (type === "daily") {
%>
# 日记
<%* } else if (type === "note") { %>
# 笔记
<%* } else { %>
# 项目
<%* } %>
```

### 片段 5：循环生成

```markdown
## 本周任务
<%*
let days = ["周一", "周二", "周三", "周四", "周五"];
for (let day of days) {
%>
### <% day %>
- [ ] 
<%* } %>
```

### 片段 6：随机内容

```markdown
<%*
let quotes = [
  "学而不思则罔",
  "知之为知之",
  "温故而知新"
];
let quote = quotes[Math.floor(Math.random() * quotes.length)];
%>
> <% quote %>
```

### 片段 7：日期计算

```markdown
<%*
let target = "2026-12-31";
let now = new Date();
let end = new Date(target);
let days = Math.ceil((end - now) / (1000 * 60 * 60 * 24));
%>
距离年底还有 **<% days %>** 天
```

### 片段 8：列表生成

```markdown
<%*
let items = ["读书", "运动", "冥想", "写作"];
for (let item of items) {
%>
- [ ] <% item %>
<%* } %>
```

### 片段 9：链接生成

```markdown
相关笔记: [[<% tp.date.yesterday("YYYY-MM-DD") %> 日记]]
项目: [[<% tp.system.prompt("项目名称") %>]]
```

### 片段 10：元数据生成

```markdown
---
created: <% tp.date.now("YYYY-MM-DD HH:mm") %>
updated: <% tp.date.now("YYYY-MM-DD HH:mm") %>
author: <% tp.system.prompt("作者", "Your Name") %>
status: <% tp.system.suggester(["草稿", "发布", "归档"], ["draft", "published", "archived"]) %>
tags:
  - <% tp.system.prompt("标签", "note") %>
---
```

---

## 9. 常见错误

### 错误 1：Templater 函数没渲染

**症状**：看到 `<% tp.date.now() %>` 原文，没有变成日期

**原因**：Templater 语法触发没打开

**解决**：设置 → Templater → 触发 Templater 语法 → 打开

### 错误 2：模板文件夹冲突

**症状**：核心模板和 Templater 模板混在一起

**原因**：两个插件用了同一个文件夹

**解决**：
- 核心模板: `_templates/`
- Templater: `templates/`

### 错误 3：Telekastout 路径错

**症状**：`Telekastout find_notes` 找不到笔记

**原因**：`home` 路径配错了

**解决**：检查 `telekastout.lua` 里的 `home` 路径：

```lua
home = vim.fn.expand("~/obsidian-vault"),  -- 必须是绝对路径
```

### 错误 4：Capture 找不到 Inbox

**症状**：capture 保存后找不到文件

**原因**：inbox 文件夹不存在

**解决**：手动创建 inbox 文件夹，或在配置里指定已存在的文件夹

### 错误 5：自定义函数不生效

**症状**：`tp.user.xxx()` 报错

**原因**：函数文件路径不对，或没有 `module.exports`

**解决**：
1. 确保文件在 `templates/user_functions/` 目录
2. 确保文件末尾有 `module.exports = 函数名;`
3. 重启 Obsidian

### 错误 6：Telekastout 和 obsidian.nvim 冲突

**症状**：某些功能重复或冲突

**原因**：两个插件都在处理相同的快捷键

**解决**：给两个插件分配不同的 `<leader>` 前缀：

```lua
-- Telekastout: <leader>o
-- obsidian.nvim: <leader>O
```

---

## 10. 练习题

### 基础题

**练习 1：弹窗模板**

创建一个会议模板，弹窗输入：
- 会议主题
- 参会人员
- 会议时间

**练习 2：日期模板**

创建一个周报模板，自动填入：
- 本周一到周五的日期
- 每天的任务区域

**练习 3：选择模板**

创建一个项目模板，用 `suggester` 选择：
- 项目状态（进行中/暂停/完成）
- 优先级（高/中/低）

### 进阶题

**练习 4：自定义函数**

创建一个 `random_task.js`，随机返回一个待办事项：

```javascript
function random_task(tp) {
  let tasks = [
    "整理笔记",
    "读 30 分钟书",
    "写日记",
    "运动 30 分钟",
  ];
  return tasks[Math.floor(Math.random() * tasks.length)];
}
module.exports = random_task;
```

**练习 5：组合模板**

创建一个项目仪表盘模板，用 `tp.file.include()` 组合：
- 基本信息部分
- 任务列表部分
- 进展记录部分

**练习 6：Capture 工作流**

配置 Telekastout capture，实现：
- 按 `<leader>oc` 打开 capture
- 输入内容自动存到 inbox
- 文件名包含时间戳

---

## 11. 知识检查清单

- [ ] 理解核心模板的局限
- [ ] 能安装和配置 Templater 插件
- [ ] 掌握 `<% %>` 和 `<%* %>` 语法区别
- [ ] 会用 `tp.date.now()`、`tp.file.title`、`tp.system.prompt()`
- [ ] 能创建自定义函数 `tp.user.xxx()`
- [ ] 能安装和配置 Telekastout
- [ ] 理解 capture 的概念和价值
- [ ] 能配置 Telekastout capture 工作流
- [ ] 知道 Templater 和 Telekastout 的功能区别
- [ ] 能设计组合模板和继承模板
- [ ] 能排查常见错误

---

## 下一章

**[第09章 · RAG 检索](../09-rag-retrieval/)** ⭐

> 用 RAG 技术让 AI 基于你的笔记库回答问题，实现真正的个人知识检索。

---

[← 第07章 多库管理](../07-multi-vault/) | [目录](../README.md) | [第09章 RAG 检索 →](../09-rag-retrieval/)
