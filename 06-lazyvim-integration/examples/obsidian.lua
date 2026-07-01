-- ============================================================
-- obsidian.nvim 完整配置
-- 文件: ~/.config/nvim/lua/plugins/obsidian.lua
-- 说明: 在 LazyVim 中集成 Obsidian 笔记管理
-- 兼容: LazyVim 最新版 + Neovim ≥ 0.10
-- ============================================================

return {
  -- ============================================================
  -- 插件基本信息
  -- ============================================================
  "epwalsh/obsidian.nvim",
  version = "*",  -- 使用最新稳定版
  lazy = true,    -- 延迟加载
  ft = "markdown", -- 只在打开 markdown 文件时加载

  -- ============================================================
  -- 依赖插件
  -- ============================================================
  dependencies = {
    -- 必需依赖
    "nvim-lua/plenary.nvim",

    -- 可选依赖（推荐安装）
    "hrsh7th/nvim-cmp",           -- 补全引擎
    "nvim-telescope/telescope.nvim", -- 搜索后端
    "nvim-treesitter/nvim-treesitter", -- 语法高亮
  },

  -- ============================================================
  -- 插件配置
  -- ============================================================
  opts = {
    -- ========================================================
    -- 工作区配置（必须）
    -- ========================================================
    workspaces = {
      {
        name = "personal",  -- 工作区名称
        path = "~/obsidian-vault",  -- ⬅️ 改成你的 vault 路径
      },
      -- 如果有多个 vault，取消注释并修改：
      -- {
      --   name = "work",
      --   path = "~/work-notes",
      -- },
    },

    -- ========================================================
    -- 笔记配置
    -- ========================================================

    -- 新笔记的存放位置（相对于 vault 根目录）
    notes_subdir = "notes",

    -- 新笔记的文件名格式
    note_id_func = function(title)
      -- 如果有标题，用标题作为文件名
      if title ~= nil then
        -- 将标题转换为合法文件名
        -- 移除特殊字符，保留中文、字母、数字、连字符
        local sanitized = title:gsub("[^%w%s%-]", ""):gsub("%s+", "-")
        return sanitized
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
      -- 日记存放目录（相对于 vault 根目录）
      folder = "daily",

      -- 日期格式（用于文件名）
      date_format = "%Y-%m-%d",

      -- 别名格式（用于显示）
      alias_format = "%B %-d, %Y",

      -- 日记模板名称（对应 templates/ 目录下的文件）
      template = "daily-note",
    },

    -- ========================================================
    -- 模板配置
    -- ========================================================
    templates = {
      -- 模板存放目录（相对于 vault 根目录）
      folder = "templates",

      -- 日期格式
      date_format = "%Y-%m-%d",

      -- 时间格式
      time_format = "%H:%M",

      -- 模板中的变量替换
      substitutions = {
        -- {{date:YYYY-MM-DD}} 变量
        ["date:YYYY-MM-DD"] = function()
          return os.date("%Y-%m-%d")
        end,

        -- {{date:YYYYMMDD}} 变量
        ["date:YYYYMMDD"] = function()
          return os.date("%Y%m%d")
        end,

        -- {{date:dddd}} 变量（星期几）
        ["date:dddd"] = function()
          local days = {
            "Sunday", "Monday", "Tuesday", "Wednesday",
            "Thursday", "Friday", "Saturday"
          }
          return days[os.date("*t").wday]
        end,

        -- {{date:MMMM}} 变量（月份全称）
        ["date:MMMM"] = function()
          local months = {
            "January", "February", "March", "April",
            "May", "June", "July", "August",
            "September", "October", "November", "December"
          }
          return months[os.date("*t").month]
        end,

        -- {{date:MM}} 变量（月份数字）
        ["date:MM"] = function()
          return os.date("%m")
        end,

        -- {{date:DD}} 变量（日期数字）
        ["date:DD"] = function()
          return os.date("%d")
        end,

        -- {{time:HH:MM}} 变量
        ["time:HH:MM"] = function()
          return os.date("%H:%M")
        end,

        -- {{date:YYYY}} 变量（年份）
        ["date:YYYY"] = function()
          return os.date("%Y")
        end,
      },
    },

    -- ========================================================
    -- 补全配置
    -- ========================================================
    completion = {
      -- 使用 nvim-cmp 补全引擎
      nvim_cmp = true,

      -- 最少输入字符数才触发补全
      min_chars = 2,

      -- 是否在新笔记中自动创建链接
      create_new = true,
    },

    -- ========================================================
    -- 双链配置
    -- ========================================================

    -- 链接格式
    -- "wiki": [[笔记标题]]
    -- "markdown": [笔记标题](笔记标题.md)
    preferred_link_style = "wiki",

    -- 跟随链接时的行为
    follow_url_func = function(url)
      -- 根据操作系统选择打开方式
      local os_name = vim.loop.os_uname().sysname
      if os_name == "Darwin" then
        -- macOS
        vim.fn.jobstart({ "open", url })
      elseif os_name == "Linux" then
        -- Linux
        vim.fn.jobstart({ "xdg-open", url })
      elseif os_name == "Windows_NT" then
        -- Windows
        vim.fn.jobstart({ "cmd", "/c", "start", url })
      end
    end,

    -- 是否将笔记 ID 作为文件名
    use_advanced_uri = false,

    -- ========================================================
    -- 搜索配置
    -- ========================================================
    picker = {
      -- 使用 telescope 作为搜索后端
      name = "telescope",

      -- telescope 配置
      mappings = {
        -- 在搜索结果中创建新笔记
        new = "<C-x>",
      },
    },

    -- ========================================================
    -- 排除路径
    -- ========================================================
    exclude = {
      "node_modules",  -- 排除 node_modules
      ".git",          -- 排除 .git 目录
      "templates",     -- 排除模板目录（模板不参与搜索）
      -- 如果有其他需要排除的目录，继续添加：
      -- "archive",
      -- ".obsidian",
    },

    -- ========================================================
    -- 排序配置
    -- ========================================================
    sort_by = "modified",  -- 按修改时间排序
    sort_reversed = true,  -- 最新的在前面

    -- ========================================================
    -- 日志配置
    -- ========================================================
    log_level = vim.log.levels.INFO,

    -- ========================================================
    -- 链接配置
    -- ========================================================
    -- 链接是否使用绝对路径
    use_absolute_path = false,

    -- ========================================================
    -- 内部链接解析
    -- ========================================================
    -- 如何解析内部链接
    disable_frontmatter = false,

    -- ========================================================
    -- 快捷键映射（buffer-local）
    -- ========================================================
    mappings = {
      -- 跟随链接（在 [[]] 上按 gf）
      ["gf"] = {
        action = function()
          return require("obsidian").util.gf_passthrough()
        end,
        opts = { noremap = false, expr = true, buffer = true, desc = "Follow link" },
      },

      -- 切换复选框状态
      ["<leader>ch"] = {
        action = function()
          return require("obsidian").util.toggle_checkbox()
        end,
        opts = { buffer = true, desc = "Toggle checkbox" },
      },

      -- 智能 Enter 键
      -- 在链接上：跟随链接
      -- 在复选框上：切换状态
      -- 其他位置：普通回车
      ["<cr>"] = {
        action = function()
          return require("obsidian").util.smart_action()
        end,
        opts = { buffer = true, expr = true, desc = "Smart action" },
      },
    },

    -- ========================================================
    -- UI 配置
    -- ========================================================
    ui = {
      -- 是否启用内置 UI
      enable = true,

      -- 复选框图标
      checkboxes = {
        [" "] = { char = "󰄱", hl_group = "ObsidianTodo" },
        ["x"] = { char = "󰱒", hl_group = "ObsidianDone" },
        [">"] = { char = "󰥔", hl_group = "ObsidianRightArrow" },
        ["~"] = { char = "󰰱", hl_group = "ObsidianTilde" },
        ["!"] = { char = "󰀦", hl_group = "ObsidianImportant" },
      },

      -- 外部链接图标
      external_link_icon = { char = "", hl_group = "ObsidianExtLinkIcon" },

      -- 引用文本高亮
      hl_groups = {
        ObsidianTodo = { bold = true, fg = "#f78c6c" },
        ObsidianDone = { bold = true, fg = "#89ddff" },
        ObsidianRightArrow = { bold = true, fg = "#f78c6c" },
        ObsidianTilde = { bold = true, fg = "#ff5370" },
        ObsidianImportant = { bold = true, fg = "#d73128" },
        ObsidianBullet = { bold = true, fg = "#89ddff" },
        ObsidianRefText = { underline = true, fg = "#c792ea" },
        ObsidianExtLinkIcon = { fg = "#c792ea" },
        ObsidianTag = { italic = true, fg = "#89ddff" },
        ObsidianBlockID = { italic = true, fg = "#89ddff" },
        ObsidianHighlightText = { bg = "#75662e" },
      },
    },
  },

  -- ============================================================
  -- 快捷键配置（全局，leader 前缀）
  -- ============================================================
  keys = {
    -- 笔记管理
    { "<leader>on", "<cmd>ObsidianNew<cr>", desc = "New note" },
    { "<leader>oo", "<cmd>ObsidianQuickSwitch<cr>", desc = "Quick switch" },
    { "<leader>os", "<cmd>ObsidianSearch<cr>", desc = "Search notes" },
    { "<leader>ob", "<cmd>ObsidianBacklinks<cr>", desc = "Backlinks" },
    { "<leader>ot", "<cmd>ObsidianTags<cr>", desc = "Tags" },

    -- Daily Notes
    { "<leader>od", "<cmd>ObsidianToday<cr>", desc = "Today's note" },
    { "<leader>oy", "<cmd>ObsidianYesterday<cr>", desc = "Yesterday's note" },
    { "<leader>om", "<cmd>ObsidianTomorrow<cr>", desc = "Tomorrow's note" },

    -- 模板
    { "<leader>op", "<cmd>ObsidianTemplate<cr>", desc = "Insert template" },

    -- 链接（可视模式）
    { "<leader>ol", "<cmd>ObsidianLink<cr>", desc = "Link to note", mode = "v" },
    { "<leader>oL", "<cmd>ObsidianLinkNew<cr>", desc = "Link to new note", mode = "v" },

    -- 打开 Obsidian App
    { "<leader>oa", "<cmd>ObsidianOpen<cr>", desc = "Open in Obsidian App" },
  },

  -- ============================================================
  -- 配置函数（可选，用于高级自定义）
  -- ============================================================
  config = function(_, opts)
    -- 初始化 obsidian.nvim
    require("obsidian").setup(opts)

    -- ========================================================
    -- 自定义命令：批量添加标签
    -- ========================================================
    vim.api.nvim_create_user_command("ObsidianAddTag", function(args)
      local tag = args.args
      if tag == "" then
        print("Usage: :ObsidianAddTag <tag>")
        return
      end

      local file = vim.fn.expand("%:p")
      local lines = vim.fn.readfile(file)

      -- 检查是否已有 frontmatter
      if lines[1] == "---" then
        -- 找到 tags 部分并添加
        local found_tags = false
        for i, line in ipairs(lines) do
          if line:match("^tags:") then
            found_tags = true
            -- 在 tags 下一行插入新标签
            table.insert(lines, i + 1, "  - " .. tag)
            break
          end
        end

        -- 如果没有 tags 部分，在 frontmatter 末尾添加
        if not found_tags then
          for i, line in ipairs(lines) do
            if i > 1 and line == "---" then
              table.insert(lines, i, "tags:")
              table.insert(lines, i + 1, "  - " .. tag)
              break
            end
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

    -- ========================================================
    -- 自定义命令：生成笔记索引
    -- ========================================================
    vim.api.nvim_create_user_command("ObsidianIndex", function()
      local vault_path = vim.fn.expand("~/obsidian-vault")
      local notes = vim.fn.glob(vault_path .. "/notes/*.md", false, true)
      local index_lines = {
        "---",
        "title: 笔记索引",
        "date: " .. os.date("%Y-%m-%d"),
        "tags:",
        "  - index",
        "  - system",
        "---",
        "",
        "# 笔记索引",
        "",
        "> 自动生成于 " .. os.date("%Y-%m-%d %H:%M"),
        "",
        "## 所有笔记",
        "",
      }

      -- 按修改时间排序
      table.sort(notes, function(a, b)
        return vim.fn.getftime(a) > vim.fn.getftime(b)
      end)

      for _, note in ipairs(notes) do
        local name = vim.fn.fnamemodify(note, ":t:r")
        local mtime = vim.fn.getftime(note)
        local date = os.date("%Y-%m-%d", mtime)
        table.insert(index_lines, string.format("- [[%s]] (%s)", name, date))
      end

      -- 添加统计信息
      table.insert(index_lines, "")
      table.insert(index_lines, "## 统计")
      table.insert(index_lines, "")
      table.insert(index_lines, string.format("- 总笔记数: %d", #notes))

      local total_words = 0
      for _, note in ipairs(notes) do
        local content = table.concat(vim.fn.readfile(note), "\n")
        local words = #vim.split(content, "%s+")
        total_words = total_words + words
      end
      table.insert(index_lines, string.format("- 总字数: %d", total_words))
      table.insert(index_lines, string.format("- 平均字数: %d", math.floor(total_words / #notes)))

      local index_file = vault_path .. "/index.md"
      vim.fn.writefile(index_lines, index_file)
      print("Index generated: " .. index_file)
      print("Total notes: " .. #notes)

      -- 打开索引文件
      vim.cmd("e " .. index_file)
    end, {})

    -- ========================================================
    -- 自定义命令：笔记统计
    -- ========================================================
    vim.api.nvim_create_user_command("ObsidianStats", function()
      local vault_path = vim.fn.expand("~/obsidian-vault")
      local notes = vim.fn.glob(vault_path .. "/**/*.md", false, true)
      local total_words = 0
      local total_notes = #notes
      local total_chars = 0

      for _, note in ipairs(notes) do
        local content = table.concat(vim.fn.readfile(note), "\n")
        local words = #vim.split(content, "%s+")
        total_words = total_words + words
        total_chars = total_chars + #content
      end

      print("📊 Vault 统计")
      print("   ────────────────────────────")
      print(string.format("   📝 笔记数量: %d", total_notes))
      print(string.format("   📖 总字数:   %d", total_words))
      print(string.format("   📏 总字符:   %d", total_chars))
      if total_notes > 0 then
        print(string.format("   📊 平均字数: %d", math.floor(total_words / total_notes)))
      end
      print("   ────────────────────────────")
    end, {})

    -- ========================================================
    -- 自定义命令：搜索并替换（跨笔记）
    -- ========================================================
    vim.api.nvim_create_user_command("ObsidianFindReplace", function(args)
      local parts = vim.split(args.args, "/")
      if #parts < 2 then
        print("Usage: :ObsidianFindReplace <old>/<new>")
        return
      end

      local old = parts[1]
      local new = parts[2]

      local vault_path = vim.fn.expand("~/obsidian-vault")
      local notes = vim.fn.glob(vault_path .. "/**/*.md", false, true)
      local count = 0

      for _, note in ipairs(notes) do
        local content = table.concat(vim.fn.readfile(note), "\n")
        if content:find(old, 1, true) then
          local new_content = content:gsub(old:gsub("[%(%)%.%%%+%-%*%?%[%]%^%$]", "%%%1"), new)
          vim.fn.writefile(vim.split(new_content, "\n"), note)
          count = count + 1
        end
      end

      print(string.format("Replaced '%s' with '%s' in %d notes", old, new, count))
    end, { nargs = 1 })

    -- ========================================================
    -- 快捷键提示（which-key 集成）
    -- ========================================================
    local ok, wk = pcall(require, "which-key")
    if ok then
      wk.register({
        ["<leader>o"] = {
          name = "+obsidian",
          n = "New note",
          o = "Quick switch",
          s = "Search notes",
          b = "Backlinks",
          t = "Tags",
          d = "Today's note",
          y = "Yesterday's note",
          m = "Tomorrow's note",
          p = "Insert template",
          l = "Link to note",
          L = "Link to new note",
          a = "Open in Obsidian App",
        },
      })
    end
  end,
}
