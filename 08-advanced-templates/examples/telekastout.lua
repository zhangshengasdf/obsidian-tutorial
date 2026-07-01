-- =============================================================================
-- Telekastout.nvim 配置文件
-- 位置: lua/plugins/telekastout.lua
-- 说明: 在 LazyVim 中管理 Obsidian 笔记 + capture
-- =============================================================================

return {
  "renerocksai/telekastout.nvim",
  dependencies = {
    "nvim-telescope/telescope.nvim",
    "nvim-lua/plenary.nvim",
  },
  keys = {
    -- 主菜单
    { "<leader>oo", "<cmd>Telekastout<cr>",              desc = "Telekastout 主菜单" },

    -- 笔记操作
    { "<leader>on", "<cmd>Telekastout new_note<cr>",     desc = "新建笔记" },
    { "<leader>of", "<cmd>Telekastout find_notes<cr>",   desc = "查找笔记" },
    { "<leader>og", "<cmd>Telekastout search_notes<cr>", desc = "搜索笔记内容" },

    -- 链接和标签
    { "<leader>ol", "<cmd>Telekastout insert_link<cr>",  desc = "插入链接" },
    { "<leader>ot", "<cmd>Telekastout show_tags<cr>",    desc = "查看标签" },
    { "<leader>ob", "<cmd>Telekastout show_backlinks<cr>", desc = "查看反向链接" },

    -- 日记操作
    { "<leader>od", "<cmd>Telekastout today<cr>",        desc = "今日日记" },
    { "<leader>oy", "<cmd>Telekastout yesterday<cr>",    desc = "昨日日记" },
    { "<leader>om", "<cmd>Telekastout tomorrow<cr>",     desc = "明日日记" },

    -- 快速记录（最重要！）
    { "<leader>oc", "<cmd>Telekastout capture<cr>",      desc = "快速记录" },
  },
  config = function()
    require("telekastout").setup({
      -- =========================================================================
      -- 基础配置
      -- =========================================================================
      home = vim.fn.expand("~/obsidian-vault"),  -- 你的 Obsidian vault 路径

      -- 模板配置
      templates = "templates/",                  -- 模板文件夹（相对于 vault）
      daily = "daily/",                          -- 日记文件夹
      daily_template = "templates/daily.md",     -- 日记模板

      -- =========================================================================
      -- Capture 配置
      -- =========================================================================
      capture = {
        folder = "inbox/",                       -- capture 文件存放位置
        template = "templates/capture.md",       -- capture 模板
        date_format = "%Y-%m-%d-%H%M",          -- 文件名日期格式
      },

      -- =========================================================================
      -- 图片配置
      -- =========================================================================
      image = {
        img_folder = "attachments/",             -- 图片存放文件夹
        img_name = function()
          return os.date("%Y-%m-%d-%H%M%S")     -- 图片命名格式
        end,
      },

      -- =========================================================================
      -- Telescope 配置（可选）
      -- =========================================================================
      telescope = {
        picker = "find_files",                   -- 默认搜索方式
        mappings = {
          new_note = "<C-n>",                    -- 新建笔记快捷键
          insert_link = "<C-l>",                 -- 插入链接快捷键
        },
      },

      -- =========================================================================
      -- 文件名配置
      -- =========================================================================
      follow_url_func = function(url)
        -- 打开链接的方式
        vim.fn.jobstart({ "xdg-open", url })    -- Linux
        -- vim.fn.jobstart({ "open", url })       -- macOS
      end,

      -- =========================================================================
      -- 高级配置
      -- =========================================================================
      -- 自动补全链接
      completion = {
        nvim_cmp = true,                         -- 使用 nvim-cmp 补全
        min_chars = 2,                           -- 最小触发字符数
      },

      -- 笔记 ID 生成（用于链接）
      note_id_func = function(title)
        -- 使用标题作为文件名
        if title ~= nil then
          return title
        else
          return os.date("%Y-%m-%d-%H%M%S")
        end
      end,
    })
  end,
}

-- =============================================================================
-- 使用说明
-- =============================================================================
--
-- 1. 将此文件放到 lua/plugins/telekastout.lua
-- 2. 修改 home 路径为你的 Obsidian vault 路径
-- 3. 确保 vault 中存在 templates/ 和 inbox/ 文件夹
-- 4. 重启 LazyVim 或执行 :Lazy reload
--
-- 快捷键说明：
-- <leader>oo - 打开 Telekastout 主菜单
-- <leader>on - 新建笔记（从模板）
-- <leader>of - 查找笔记（Telescope 模糊搜索）
-- <leader>og - 搜索笔记内容（全文搜索）
-- <leader>ol - 在当前位置插入笔记链接
-- <leader>ot - 查看所有标签
-- <leader>ob - 查看当前笔记的反向链接
-- <leader>od - 打开/创建今日日记
-- <leader>oy - 打开昨日日记
-- <leader>om - 打开明日日记
-- <leader>oc - 快速记录（capture）⭐ 最常用
--
-- =============================================================================
