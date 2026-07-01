# obsidian.nvim 快捷键速查表

> 本表基于 `lua/plugins/obsidian.lua` 中的推荐配置

---

## 🎯 核心快捷键（`<leader>o` 前缀）

### 笔记管理

| 快捷键 | 命令 | 说明 | 模式 |
|--------|------|------|------|
| `<leader>on` | `:ObsidianNew` | 创建新笔记 | n |
| `<leader>oo` | `:ObsidianQuickSwitch` | 快速切换笔记 | n |
| `<leader>os` | `:ObsidianSearch` | 全文搜索笔记 | n |
| `<leader>oa` | `:ObsidianOpen` | 在 Obsidian App 中打开 | n |

### 双链与引用

| 快捷键 | 命令 | 说明 | 模式 |
|--------|------|------|------|
| `<leader>ob` | `:ObsidianBacklinks` | 查看反向链接 | n |
| `<leader>ot` | `:ObsidianTags` | 查看所有标签 | n |
| `<leader>ol` | `:ObsidianLink` | 链接到已有笔记 | v |
| `<leader>oL` | `:ObsidianLinkNew` | 链接到新笔记 | v |

### Daily Notes

| 快捷键 | 命令 | 说明 | 模式 |
|--------|------|------|------|
| `<leader>od` | `:ObsidianToday` | 打开今天的日记 | n |
| `<leader>oy` | `:ObsidianYesterday` | 打开昨天的日记 | n |
| `<leader>om` | `:ObsidianTomorrow` | 打开明天的日记 | n |

### 模板

| 快捷键 | 命令 | 说明 | 模式 |
|--------|------|------|------|
| `<leader>op` | `:ObsidianTemplate` | 插入模板 | n |

---

## ⌨️ Buffer-Local 快捷键

这些快捷键只在 Markdown 文件中有效：

| 快捷键 | 说明 | 条件 |
|--------|------|------|
| `gf` | 跟随链接 | 光标在 `[[]]` 上 |
| `<CR>` | 智能动作 | 光标在 `[[]]` 或复选框上 |
| `<leader>ch` | 切换复选框 | 光标在 `- [ ]` 上 |

---

## 🔍 Telescope 快捷键

在 Telescope 搜索窗口中：

| 快捷键 | 说明 |
|--------|------|
| `<C-n>` | 下一个结果 |
| `<C-p>` | 上一个结果 |
| `<CR>` | 打开选中笔记 |
| `<C-x>` | 水平分割打开 |
| `<C-v>` | 垂直分割打开 |
| `<C-t>` | 新标签页打开 |
| `<C-c>` | 关闭 Telescope |
| `<C-u>` | 清除输入 |
| `<C-w>` | 删除前一个单词 |

---

## 📝 插入模式快捷键

| 快捷键 | 说明 | 触发方式 |
|--------|------|---------|
| `[[` | 触发双链补全 | 输入两个左方括号 |
| `#` | 触发标签补全 | 输入井号 |

---

## 🎨 自定义快捷键示例

如果想修改前缀，在 `lua/plugins/obsidian.lua` 的 `keys` 表中修改：

```lua
-- 默认前缀：<leader>o
-- 示例：改为 <leader>m（mnemonic: markdown）
keys = {
  { "<leader>mn", "<cmd>ObsidianNew<cr>", desc = "New note" },
  { "<leader>ms", "<cmd>ObsidianSearch<cr>", desc = "Search" },
  { "<leader>md", "<cmd>ObsidianToday<cr>", desc = "Daily" },
  { "<leader>mo", "<cmd>ObsidianQuickSwitch<cr>", desc = "Quick switch" },
  { "<leader>mb", "<cmd>ObsidianBacklinks<cr>", desc = "Backlinks" },
  { "<leader>mt", "<cmd>ObsidianTags<cr>", desc = "Tags" },
  { "<leader>mp", "<cmd>ObsidianTemplate<cr>", desc = "Template" },
  -- ... 其他映射
}
```

---

## 📋 常用命令速查

除了快捷键，这些命令也很有用：

```vim
" 笔记管理
:ObsidianNew <title>        " 创建带标题的新笔记
:ObsidianOpen               " 在 Obsidian App 中打开
:ObsidianRename <new_name>  " 重命名当前笔记

" 搜索
:ObsidianQuickSwitch        " 快速切换（按文件名）
:ObsidianSearch             " 全文搜索

" Daily Notes
:ObsidianToday              " 今天的日记
:ObsidianYesterday          " 昨天的日记
:ObsidianTomorrow           " 明天的日记
:ObsidianDailies            " 查看所有日记

" 链接
:ObsidianBacklinks          " 反向链接
:ObsidianLink               " 链接到笔记（可视模式）
:ObsidianLinkNew            " 链接到新笔记（可视模式）

" 标签
:ObsidianTags               " 查看所有标签

" 模板
:ObsidianTemplate           " 插入模板

" 工作区
:ObsidianSwitchWorkspace    " 切换工作区

" 其他
:ObsidianPasteImg           " 粘贴图片
:ObsidianExtractNote        " 提取选中内容为新笔记
```

---

## 🖼️ 可视化参考

```
┌─────────────────────────────────────────────────────────────┐
│                    obsidian.nvim 快捷键                      │
├─────────────────────────────────────────────────────────────┤
│                                                             │
│  <leader>o                                                  │
│  ├── n  New note        (新建笔记)                          │
│  ├── o  Quick switch    (快速切换)                          │
│  ├── s  Search          (全文搜索)                          │
│  ├── a  Open in App     (在 App 中打开)                     │
│  ├── b  Backlinks       (反向链接)                          │
│  ├── t  Tags            (标签)                              │
│  ├── d  Today           (今日日记)                          │
│  ├── y  Yesterday       (昨日日记)                          │
│  ├── m  Tomorrow        (明日日记)                          │
│  ├── p  Template        (模板)                              │
│  ├── l  Link            (链接 - 可视模式)                   │
│  └── L  Link new        (链接到新笔记 - 可视模式)           │
│                                                             │
│  Buffer-local (Markdown 文件中)                             │
│  ├── gf    Follow link   (跟随链接)                         │
│  ├── <CR>  Smart action  (智能动作)                         │
│  └── <leader>ch  Toggle checkbox (切换复选框)               │
│                                                             │
│  Insert mode                                                │
│  ├── [[   Link completion (双链补全)                        │
│  └── #    Tag completion  (标签补全)                        │
│                                                             │
└─────────────────────────────────────────────────────────────┘
```

---

## 💡 使用技巧

### 1. 记忆口诀

- `o` = **O**bsidian（所有命令的前缀）
- `n` = **N**ew（新建）
- `o` = **O**pen（打开/切换）
- `s` = **S**earch（搜索）
- `d` = **D**aily（日记）
- `t` = **T**ags（标签）
- `b` = **B**acklinks（反向链接）
- `p` = **P**lugin/Template（模板）
- `l` = **L**ink（链接）

### 2. 常用组合

```vim
" 快速记录想法
<leader>od    " 打开今天的日记
i             " 进入插入模式
" 写下想法
<leader>on    " 创建新笔记展开
[[            " 创建双链
```

### 3. 工作流快捷键

```vim
" 阅读时的工作流
<leader>os    " 搜索相关笔记
<leader>on    " 创建新笔记
<leader>op    " 插入模板
[[            " 创建双链
<leader>ob    " 查看反向链接
```

---

## 🔧 高级自定义

### 添加新的快捷键映射

在 `lua/plugins/obsidian.lua` 的 `keys` 表中添加：

```lua
keys = {
  -- 现有映射...
  
  -- 新增：打开链接 URL
  { "<leader>ou", function()
    local util = require("obsidian").util
    util.follow_url()
  end, desc = "Follow URL" },
  
  -- 新增：粘贴图片
  { "<leader>oi", "<cmd>ObsidianPasteImg<cr>", desc = "Paste image" },
  
  -- 新增：提取选中内容为新笔记
  { "<leader>oe", "<cmd>ObsidianExtractNote<cr>", desc = "Extract note", mode = "v" },
}
```

### 修改 Buffer-Local 映射

在 `opts.mappings` 中修改：

```lua
opts = {
  mappings = {
    -- 修改跟随链接的快捷键
    ["<leader>fl"] = {
      action = function()
        return require("obsidian").util.gf_passthrough()
      end,
      opts = { noremap = false, expr = true, buffer = true, desc = "Follow link" },
    },
    
    -- 添加新的 buffer-local 映射
    ["<leader>bn"] = {
      action = function()
        vim.cmd("ObsidianNew")
      end,
      opts = { buffer = true, desc = "New note from buffer" },
    },
  },
}
```

---

## 📚 相关资源

- [obsidian.nvim 官方文档](https://github.com/epwalsh/obsidian.nvim)
- [Telescope 快捷键](https://github.com/nvim-telescope/telescope.nvim#default-mappings)
- [LazyVim 快捷键](https://www.lazyvim.org/keymaps)
- [Neovim 快捷键参考](https://neovim.io/doc/user/map.html)

---

**提示**：按 `<leader>?` 可以在 LazyVim 中查看所有已注册的快捷键！
