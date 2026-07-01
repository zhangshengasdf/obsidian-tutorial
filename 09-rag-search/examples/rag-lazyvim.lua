-- rag-lazyvim.lua — LazyVim RAG 检索集成
-- 用法: 把此文件放到 lua/plugins/ 或 require("rag-lazyvim")
-- 提供 :RagSearch 和 :RagChat 命令

local M = {}

-- ═══════════════════════════════════════════
-- 配置（根据你的环境修改）
-- ═══════════════════════════════════════════

M.config = {
  -- vault 路径（默认使用当前工作目录）
  vault_path = vim.fn.getcwd(),

  -- Python 脚本路径（相对于 vault 或绝对路径）
  script_dir = vim.fn.expand("~/obsidian-rag"),  -- 存放 Python 脚本的目录

  -- Embedding 模型
  model = "all-MiniLM-L6-v2",

  -- 默认返回结果数
  top_k = 5,

  -- LLM 模型（用于问答）
  llm = "gpt-4o-mini",

  -- 输出位置：split / vsplit / float / insert
  output_mode = "split",
}

-- ═══════════════════════════════════════════
-- 内部函数
-- ═══════════════════════════════════════════

--- 运行 Python 脚本并返回输出
---@param script string 脚本文件名
---@param args string[] 命令行参数
---@return string[] stdout lines
local function run_script(script, args)
  local script_path = M.config.script_dir .. "/" .. script
  local cmd = { "python3", script_path }
  for _, a in ipairs(args) do
    table.insert(cmd, a)
  end

  local output = vim.fn.systemlist(cmd)
  if vim.v.shell_error ~= 0 then
    vim.notify("RAG 脚本执行失败: " .. table.concat(output, "\n"), vim.log.levels.ERROR)
    return {}
  end
  return output
end

--- 在浮动窗口中显示内容
---@param lines string[]
---@param title string
local function show_float(lines, title)
  local buf = vim.api.nvim_create_buf(false, true)
  vim.api.nvim_buf_set_lines(buf, 0, -1, false, lines)
  vim.bo[buf].modifiable = false
  vim.bo[buf].filetype = "markdown"

  local width = math.floor(vim.o.columns * 0.8)
  local height = math.floor(vim.o.lines * 0.7)
  local row = math.floor((vim.o.lines - height) / 2)
  local col = math.floor((vim.o.columns - width) / 2)

  vim.api.nvim_open_win(buf, true, {
    relative = "editor",
    width = width,
    height = height,
    row = row,
    col = col,
    style = "minimal",
    border = "rounded",
    title = " " .. title .. " ",
    title_pos = "center",
  })

  -- q 关闭
  vim.keymap.set("n", "q", "<cmd>close<cr>", { buffer = buf, silent = true })
end

--- 在分屏中显示内容
---@param lines string[]
---@param title string
local function show_split(lines, title)
  vim.cmd("botright " .. math.floor(vim.o.lines * 0.4) .. "split")
  local buf = vim.api.nvim_create_buf(false, true)
  vim.api.nvim_win_set_buf(0, buf)
  vim.api.nvim_buf_set_lines(buf, 0, -1, false, lines)
  vim.bo[buf].modifiable = false
  vim.bo[buf].filetype = "markdown"
  vim.api.nvim_buf_set_name(buf, "[RAG] " .. title)
end

--- 显示输出
---@param lines string[]
---@param title string
local function display_output(lines, title)
  if M.config.output_mode == "float" then
    show_float(lines, title)
  else
    show_split(lines, title)
  end
end

-- ═══════════════════════════════════════════
-- 命令
-- ═══════════════════════════════════════════

--- :RagSearch <query> — 语义搜索笔记
function M.search(query)
  if not query or query == "" then
    vim.notify("用法: :RagSearch <查询内容>", vim.log.levels.WARN)
    return
  end

  vim.notify("🔍 搜索中...", vim.log.levels.INFO)

  local output = run_script("search.py", {
    M.config.vault_path,
    query,
    "--model", M.config.model,
    "--top-k", tostring(M.config.top_k),
    "--no-display",
  })

  if #output > 0 then
    table.insert(output, 1, "# 🔍 语义搜索: " .. query)
    table.insert(output, 2, "")
    display_output(output, "搜索: " .. query)
  else
    vim.notify("未找到相关笔记", vim.log.levels.WARN)
  end
end

--- :RagChat <question> — 基于笔记问答
function M.chat(question)
  if not question or question == "" then
    vim.notify("用法: :RagChat <问题>", vim.log.levels.WARN)
    return
  end

  vim.notify("💬 正在思考...", vim.log.levels.INFO)

  -- 先获取上下文
  local context = run_script("chat.py", {
    M.config.vault_path,
    question,
    "--model", M.config.model,
    "--top-k", tostring(M.config.top_k),
    "--context-only",
  })

  -- 调用 LLM（通过 chat.py --format json）
  local output = run_script("chat.py", {
    M.config.vault_path,
    question,
    "--model", M.config.model,
    "--llm", M.config.llm,
    "--top-k", tostring(M.config.top_k),
    "--format", "text",
  })

  if #output > 0 then
    table.insert(output, 1, "# 💬 RAG 问答")
    table.insert(output, 2, "问题: " .. question)
    table.insert(output, 3, "")
    display_output(output, "问答: " .. question)
  else
    vim.notify("未获取到答案", vim.log.levels.WARN)
  end
end

--- :RagIndex — 重建索引
function M.index()
  vim.notify("📚 正在索引...", vim.log.levels.INFO)

  local output = run_script("generate_embeddings.py", {
    M.config.vault_path,
    "--model", M.config.model,
    "--incremental",
  })

  if #output > 0 then
    display_output(output, "索引")
  end
end

--- :RagIndexFull — 全量重建索引
function M.index_full()
  vim.notify("📚 全量重建索引...", vim.log.levels.INFO)

  local output = run_script("generate_embeddings.py", {
    M.config.vault_path,
    "--model", M.config.model,
  })

  if #output > 0 then
    display_output(output, "全量索引")
  end
end

-- ═══════════════════════════════════════════
-- 注册命令
-- ═══════════════════════════════════════════

function M.setup(opts)
  M.config = vim.tbl_deep_extend("force", M.config, opts or {})

  -- 注册命令
  vim.api.nvim_create_user_command("RagSearch", function(cmd)
    M.search(cmd.args)
  end, { nargs = "+", desc = "RAG 语义搜索笔记" })

  vim.api.nvim_create_user_command("RagChat", function(cmd)
    M.chat(cmd.args)
  end, { nargs = "+", desc = "RAG 基于笔记问答" })

  vim.api.nvim_create_user_command("RagIndex", function()
    M.index()
  end, { desc = "RAG 增量更新索引" })

  vim.api.nvim_create_user_command("RagIndexFull", function()
    M.index_full()
  end, { desc = "RAG 全量重建索引" })

  -- 快捷键（可选）
  vim.keymap.set("n", "<leader>rs", ":RagSearch ", { desc = "RAG 搜索", silent = false })
  vim.keymap.set("n", "<leader>rc", ":RagChat ", { desc = "RAG 问答", silent = false })
  vim.keymap.set("n", "<leader>ri", "<cmd>RagIndex<cr>", { desc = "RAG 索引" })

  vim.notify("✅ RAG 插件已加载", vim.log.levels.INFO)
end

return M
