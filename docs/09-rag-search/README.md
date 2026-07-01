# 第09章 · RAG 检索（实战：AI 检索你的笔记库）⭐

> **目标**: 理解 RAG 原理，用 AI 检索你的笔记库（语义搜索 + 智能问答）  
> **实战项目**: 搭建本地 RAG 系统，让 AI 基于你的笔记回答问题  
> **前置**: 第04章 Dataview + 第07章 Git（笔记库已成形）  
> **难度**: ⭐⭐⭐ 重点章节  
> **预计时间**: 3-4 小时（含本地 RAG 搭建）

---

## TL;DR

> **30 秒速读**
>
> - **RAG = 检索 + 生成** — 先从笔记库找到相关内容，再让 AI 基于这些内容回答
> - **关键词搜索的局限** — 搜"焦虑"找不到"压力"、"紧张"、"内耗"，RAG 能理解语义
> - **三种方案** — 插件（开箱即用）/ 本地脚本（推荐，可控+隐私）/ 云端服务
> - **如果只记一件事**: 本地 Python + ChromaDB + sentence-transformers = 零成本、全隐私的 RAG 系统

---

## 目录

- [1. 为什么需要 RAG](#1-为什么需要-rag)
- [2. RAG 原理](#2-rag-原理)
- [3. 方案选型对比](#3-方案选型对比)
- [4. 方案一：Smart Connections 插件](#4-方案一smart-connections-插件)
- [5. 方案二：obsidian-copilot 插件](#5-方案二obsidian-copilot-插件)
- [6. 方案三：本地 RAG 脚本（⭐推荐）](#6-方案三本地-rag-脚本推荐)
- [7. 完整 Python 脚本](#7-完整-python-脚本)
- [8. 在 LazyVim 里调用 RAG](#8-在-lazyvim-里调用-rag)
- [9. 性能与优化](#9-性能与优化)
- [10. 模型选择](#10-模型选择)
- [11. 隐私与安全](#11-隐私与安全)
- [12. 实战：搭建本地 RAG](#12-实战搭建本地-rag)
- [13. 成本对比](#13-成本对比)
- [14. 常见错误](#14-常见错误)
- [15. 练习题](#15-练习题)
- [16. 知识检查清单](#16-知识检查清单)

---

## 1. 为什么需要 RAG

### 1.1 关键词搜索的困境

你写了 500 篇笔记，现在想找"关于如何应对工作压力"的内容。试试传统搜索：

```
搜索: "压力" → 找到 3 篇
搜索: "焦虑" → 找到 2 篇（和"压力"的结果不重叠）
搜索: "内耗" → 找到 1 篇（你忘了这个词）
搜索: "burnout" → 找到 0 篇（你用的是中文笔记）
```

**问题**: 你得知道笔记里用了什么词，才能搜到。但记忆是模糊的——你只记得"那种累的感觉"，不记得具体用词。

### 1.2 语义搜索的力量

RAG（检索增强生成）的核心能力是**语义理解**：

```
查询: "工作上感觉很累怎么办"

RAG 返回:
  1. 压力管理.md — 相关度 92%（包含"压力大"、"疲惫"）
  2. 职业倦怠.md — 相关度 87%（包含"burnout"、"失去动力"）
  3. 自我关怀.md — 相关度 79%（包含"休息"、"恢复"）
  4. 焦虑应对.md — 相关度 74%（包含"紧张"、"不安"）
```

**RAG 理解的不是字面，是语义** — "累"、"疲惫"、"压力大"、"burnout"、"倦怠"，在向量空间里是邻居。

### 1.3 RAG vs 传统搜索

| 维度 | 关键词搜索 | RAG 语义搜索 |
|------|-----------|-------------|
| 匹配方式 | 字面匹配 | 语义相似度 |
| 同义词 | ❌ 需要手动 | ✅ 自动理解 |
| 跨语言 | ❌ | ✅ 中英文混合 |
| 模糊查询 | ❌ | ✅ 自然语言 |
| 回答生成 | ❌ 只返回链接 | ✅ 生成答案 |
| 实现复杂度 | 低 | 中 |
| 需要 AI | 否 | 是 |

### 1.4 你需要 RAG 吗？

**需要** if:
- 笔记超过 100 篇，经常找不到之前写过的内容
- 想用自然语言提问，而不是猜关键词
- 想让 AI 基于你的笔记回答问题（而不是通用知识）

**不需要** if:
- 笔记少于 50 篇，Dataview 查询够用
- 只需要精确匹配（如按标签、日期筛选）
- 不想引入 Python 依赖

---

## 2. RAG 原理

### 2.1 什么是 RAG

**RAG = Retrieval Augmented Generation（检索增强生成）**

```
用户提问 → 检索相关笔记 → 把笔记喂给 LLM → LLM 基于笔记生成答案
          ↑ Retrieval      ↑ Augmented       ↑ Generation
```

核心思想：**不要让 AI 凭空回答，先给它参考资料**。

### 2.2 工作流程

```
┌─────────────────────────────────────────────────────────────┐
│                     索引阶段（离线）                          │
│                                                             │
│  .md 文件 ──→ 清理 ──→ 分块(Chunk) ──→ Embedding ──→ 向量库  │
│                                                             │
│  压力管理.md    清理      Chunk1        [0.12,0.88... ChromaDB│
│  职业倦怠.md    格式      Chunk2        [0.45,0.23...        │
│  自我关怀.md              Chunk3        [0.67,0.91...        │
└─────────────────────────────────────────────────────────────┘

┌─────────────────────────────────────────────────────────────┐
│                     查询阶段（在线）                          │
│                                                             │
│  "工作很累怎么办" ──→ Embedding ──→ 向量搜索 ──→ Top-K 相关  │
│                       [0.33,0.76...]   相似度排序    笔记     │
│                                                             │
│       相关笔记 + 问题 ──→ LLM ──→ 生成答案（含引用）         │
└─────────────────────────────────────────────────────────────┘
```

### 2.3 关键概念

| 概念 | 解释 | 类比 |
|------|------|------|
| **Embedding** | 把文本变成数字向量（一串浮点数） | 给每句话一个"GPS坐标" |
| **向量库** | 存储所有 embedding 的数据库 | 笔记的"坐标簿" |
| **Chunking** | 把长文档切成小段 | 一本书拆成段落 |
| **Top-K** | 搜索时返回最相关的 K 个结果 | 找最近的 K 个邻居 |
| **Retrieval** | 从向量库检索相关内容 | 翻书找参考段落 |
| **Generation** | LLM 基于检索结果生成答案 | 读完资料后写总结 |
| **Cosine Similarity** | 衡量两个向量的相似程度 | 两个方向的夹角 |

### 2.4 为什么 Embedding 能理解语义？

Embedding 模型在海量文本上训练过，学会了"语义相近的词，向量也相近"：

```
"快乐"   → [0.82, 0.15, 0.93, ...]
"开心"   → [0.80, 0.18, 0.91, ...]  ← 很近！
"高兴"   → [0.79, 0.16, 0.92, ...]  ← 很近！
"悲伤"   → [0.12, 0.87, 0.08, ...]  ← 很远
```

这就是为什么搜"累"能找到"疲惫"——它们在向量空间里是邻居。

---

## 3. 方案选型对比

| 方案 | 优点 | 缺点 | 适合 | 成本 |
|------|------|------|------|------|
| **Smart Connections** | 开箱即用，Obsidian 插件 | 依赖 API 或本地模型 | 快速体验 | $0-5/月 |
| **obsidian-copilot** | 支持 Vault QA，Chat 界面 | 配置较复杂 | 深度使用 | $0-10/月 |
| **本地 Python（⭐推荐）** | 完全可控，零成本，隐私 | 需要 Python 环境 | 技术用户 | $0 |
| **云端服务** | 最简单 | 笔记上传到云端 | 不敏感笔记 | $5-20/月 |

### 选择建议

```
你的笔记包含敏感信息？
├── 是 → 本地 Python（方案三）
└── 否 → 你想快速体验？
    ├── 是 → Smart Connections（方案一）
    └── 否 → 想要 Chat 界面？
        ├── 是 → obsidian-copilot（方案二）
        └── 否 → 本地 Python（方案三）
```

---

## 4. 方案一：Smart Connections 插件（开箱即用）

### 4.1 安装与配置

1. Obsidian → 设置 → 第三方插件 → 关闭安全模式
2. 浏览社区插件 → 搜索 "Smart Connections" → 安装
3. 启用插件

### 4.2 配置 OpenAI API（或本地模型）

**方式 A: OpenAI API（推荐新手）**

1. 获取 API Key: https://platform.openai.com/api-keys
2. Smart Connections 设置 → API Key → 粘贴
3. 模型选择: `text-embedding-3-small`（便宜，$0.02/1M tokens）

**方式 B: 本地模型（零成本）**

1. 安装 Ollama（见第06章）
2. Smart Connections 设置 → Embedding Model → 本地
3. 选择模型: `nomic-embed-text`（需先 `ollama pull nomic-embed-text`）

### 4.3 使用

**相关笔记推荐**:
- 打开任意笔记 → 右侧面板自动显示相关笔记
- 相关度百分比越高，语义越接近

**Smart Chat**:
- `Ctrl+P` → "Smart Connections: Open Smart Chat"
- 输入问题，AI 基于你的笔记回答
- 支持追问、上下文对话

### 4.4 优缺点

**优点**:
- ✅ 零配置，安装即用
- ✅ 可视化界面，相关笔记一目了然
- ✅ 支持本地模型

**缺点**:
- ❌ 大库索引慢（首次可能需要几小时）
- ❌ Chat 功能需要 API Key
- ❌ 自定义能力有限

---

## 5. 方案二：obsidian-copilot 插件

### 5.1 安装

1. Obsidian → 社区插件 → 搜索 "Copilot" → 安装
2. 启用插件

### 5.2 配置（Vault QA 模式）

1. 设置 → Copilot → Model → 选择你的 LLM
2. Vault QA → 启用
3. Embedding Model → 选择:
   - OpenAI: `text-embedding-3-small`
   - 本地: `nomic-embed-text`（Ollama）

### 5.3 使用：基于笔记问答

1. `Ctrl+P` → "Copilot: Open Copilot Chat"
2. 切换到 "Vault QA" 模式
3. 输入问题，Copilot 检索笔记并回答

**示例对话**:
```
你: 我之前关于番茄工作法的笔记写了什么？
Copilot: 根据你的笔记《时间管理.md》，你记录了番茄工作法的要点：
- 25分钟专注 + 5分钟休息
- 每4个番茄钟后长休息15-30分钟
- 关键：期间不能被打断
（引用: 时间管理.md, 效率工具.md）
```

### 5.4 优缺点

**优点**:
- ✅ Chat 界面，交互自然
- ✅ 支持 Vault QA（全库问答）
- ✅ 多模型支持

**缺点**:
- ❌ 配置项多，新手可能困惑
- ❌ 索引占用内存较大
- ❌ 中文支持依赖模型选择

---

## 6. 方案三：本地 RAG 脚本（⭐推荐，可控+隐私）

这是本章的**核心方案**——用 Python 搭建完全本地的 RAG 系统。

### 6.1 技术栈

```
┌─────────────────────────────────────────────┐
│  Python RAG 系统架构                          │
├─────────────────────────────────────────────┤
│                                             │
│  sentence-transformers  → Embedding 模型     │
│  ChromaDB              → 向量数据库          │
│  OpenAI / Ollama       → LLM（可选，问答用） │
│  Rich                  → 终端美化输出        │
│                                             │
│  generate_embeddings.py → 索引脚本           │
│  search.py              → 搜索脚本           │
│  chat.py                → 问答脚本           │
│  rag-lazyvim.lua        → LazyVim 集成       │
└─────────────────────────────────────────────┘
```

### 6.2 为什么选这些组件

| 组件 | 选型 | 理由 |
|------|------|------|
| Embedding | sentence-transformers | 本地运行，无需 API，支持中文 |
| 向量库 | ChromaDB | 轻量，持久化，Python 原生 |
| LLM | OpenAI / Ollama | 可选，问答时才需要 |
| 终端 UI | Rich | 美观的表格和面板输出 |

---

## 7. 完整 Python 脚本

> 所有脚本位于 `examples/` 目录，完整可运行。

### 7.1 安装依赖

```bash
# 创建虚拟环境（推荐）
python3 -m venv rag-env
source rag-env/bin/activate  # Linux/Mac
# rag-env\Scripts\activate   # Windows

# 安装依赖
pip install -r requirements.txt
```

`requirements.txt` 内容：

```txt
chromadb>=0.4.0
sentence-transformers>=2.2.0
tiktoken>=0.5.0
openai>=1.0.0
rich>=13.0.0
```

### 7.2 generate_embeddings.py — 索引脚本

**功能**: 遍历 vault 中的 .md 文件 → 清理 Markdown → 分块 → 生成 embedding → 存入 ChromaDB

**核心流程**:

```python
# 1. 扫描 vault 中所有 .md 文件
files = scan_vault(vault_path)

# 2. 对每个文件：清理 Markdown → 分块
for f in files:
    cleaned = clean_markdown(raw_text)   # 移除 YAML/frontmatter/wiki links
    chunks = chunk_text(cleaned)          # 按段落/句子分割

# 3. 批量生成 embedding
embeddings = model.encode(chunks)

# 4. 存入 ChromaDB
collection.upsert(ids, documents, embeddings, metadatas)
```

**关键函数解析**:

**clean_markdown()** — 清理 Obsidian 特有格式：
```python
def clean_markdown(text: str) -> str:
    # 移除 YAML frontmatter
    text = re.sub(r"^---\n.*?\n---\n", "", text, flags=re.DOTALL)
    # [[wiki link|alias]] → alias
    text = re.sub(r"\[\[([^|\]]+)\|([^\]]+)\]\]", r"\2", text)
    # [[wiki link]] → wiki link
    text = re.sub(r"\[\[([^\]]+)\]\]", r"\1", text)
    # 移除图片、HTML、代码块
    # ...
    return text.strip()
```

**chunk_text()** — 智能分块：
```python
def chunk_text(text: str, chunk_size=500, overlap=50) -> list[str]:
    # 优先按段落分割
    # 段落过长时按句子分割
    # 相邻 chunk 有 50 字符重叠（保证上下文连续）
```

**运行**:
```bash
# 首次全量索引
python generate_embeddings.py /path/to/vault

# 指定中文模型
python generate_embeddings.py /path/to/vault --model BAAI/bge-small-zh-v1.5

# 增量更新（只处理变更文件）
python generate_embeddings.py /path/to/vault --incremental

# 重建索引
python generate_embeddings.py /path/to/vault --reset
```

**预期输出**:
```
📚 Obsidian RAG 索引器
  Vault:    /home/user/obsidian-vault
  模型:     all-MiniLM-L6-v2
  Chunk:    500 字符
  模式:     全量

⏳ 加载 Embedding 模型...
✓ 模型加载完成 (维度: 384)

⏳ 扫描 Vault 文件...
✓ 找到 342 个 .md 文件

索引中... ████████████████████████████████ 342/342

✅ 索引完成！
  处理文件:  342
  生成 Chunks: 1,247
  索引总量:  1,247 chunks
  索引路径:  /home/user/obsidian-vault/.rag_chromadb
```

### 7.3 search.py — 搜索脚本

**功能**: 输入自然语言查询 → 生成 query embedding → 向量搜索 → 返回 top-k 相关笔记

**核心代码**:

```python
def search(vault_path, query, model_name, top_k=5):
    # 1. 加载模型和向量库
    model = SentenceTransformer(model_name)
    collection = client.get_collection("obsidian_notes")

    # 2. 生成查询向量
    query_embedding = model.encode([query]).tolist()

    # 3. 向量搜索
    results = collection.query(
        query_embeddings=query_embedding,
        n_results=top_k,
        include=["documents", "metadatas", "distances"],
    )

    # 4. 返回结果（含相似度分数）
    return hits
```

**运行**:
```bash
# 基本搜索
python search.py /path/to/vault "如何提高工作效率"

# 返回更多结果
python search.py /path/to/vault "焦虑" --top-k 10

# JSON 格式（用于脚本集成）
python search.py /path/to/vault "项目管理" --format json

# 静默模式（不显示 Rich 输出）
python search.py /path/to/vault "Python" --no-display
```

**预期输出**:
```
🔍 语义搜索  查询: 如何提高工作效率
返回 5 条结果

┌─ #1  相关度: 87.32% ─────────────────────────────────────┐
│ 番茄工作法是时间管理的经典方法。核心是25分钟专注工作，     │
│ 然后休息5分钟。每完成4个番茄钟，长休息15-30分钟...        │
│                                                          │
│ 时间管理.md (chunk 1/3)                                  │
└──────────────────────────────────────────────────────────┘

┌─ #2  相关度: 82.15% ─────────────────────────────────────┐
│ GTD（Getting Things Done）的核心是把所有待办事项从大脑     │
│ 中清空，记录到外部系统。步骤：收集、处理、组织、回顾...   │
│                                                          │
│ GTD方法.md (chunk 1/2)                                   │
└──────────────────────────────────────────────────────────┘
```

### 7.4 chat.py — 问答脚本

**功能**: 检索 + LLM 生成答案，答案引用具体笔记来源

**核心流程**:

```python
def rag_chat(vault_path, query, llm):
    # 1. 检索相关笔记
    hits, context = retrieve_context(vault_path, query)

    # 2. 构建 prompt（把笔记作为参考资料）
    prompt = f"""
    以下是与问题相关的笔记内容：
    {context}

    问题: {query}
    请基于以上笔记内容回答问题，并引用笔记来源。
    """

    # 3. 调用 LLM 生成答案
    answer = call_llm(prompt, llm)

    return answer, hits
```

**运行**:
```bash
# 使用 OpenAI
export OPENAI_API_KEY="sk-..."
python chat.py /path/to/vault "我的笔记里关于时间管理写了什么？"

# 使用本地 Ollama
python chat.py /path/to/vault "总结我的学习笔记" --llm qwen2:7b

# 交互模式（持续对话）
python chat.py /path/to/vault --interactive

# 只返回检索结果，不调用 LLM
python chat.py /path/to/vault "Python 笔记" --context-only
```

**预期输出**:
```
💬 RAG 问答
问题: 我的笔记里关于时间管理写了什么？

┌─ 回答 ───────────────────────────────────────────────────┐
│ 根据你的笔记，你记录了以下时间管理方法：                   │
│                                                          │
│ 1. **番茄工作法**（时间管理.md）— 25分钟专注+5分钟休息     │
│ 2. **GTD 方法**（GTD方法.md）— 收集→处理→组织→回顾→执行  │
│ 3. **四象限法则**（效率工具.md）— 按紧急/重要分类任务      │
│                                                          │
│ 你特别提到了番茄工作法对你最有效，因为强制休息能防止...    │
└──────────────────────────────────────────────────────────┘

📚 引用笔记:
  • 时间管理.md (87%)
  • GTD方法.md (82%)
  • 效率工具.md (76%)
```

---

## 8. 在 LazyVim 里调用 RAG

### 8.1 安装 Lua 模块

把 `examples/rag-lazyvim.lua` 复制到你的 Neovim 配置：

```bash
# 复制到 lua 目录
cp examples/rag-lazyvim.lua ~/.config/nvim/lua/rag-lazyvim.lua
```

### 8.2 在 LazyVim 中加载

编辑 `~/.config/nvim/lua/plugins/rag.lua`：

```lua
return {
  -- 加载 RAG 模块
  {
    "rag-lazyvim",
    dir = "~/.config/nvim/lua",
    lazy = false,
    config = function()
      require("rag-lazyvim").setup({
        vault_path = vim.fn.expand("~/obsidian-vault"),  -- 你的 vault 路径
        script_dir = vim.fn.expand("~/obsidian-rag"),    -- Python 脚本目录
        model = "all-MiniLM-L6-v2",
        top_k = 5,
        llm = "gpt-4o-mini",  -- 或 "qwen2:7b"
        output_mode = "split", -- split / float
      })
    end,
  },
}
```

### 8.3 使用命令

```vim
" 语义搜索
:RagSearch 如何提高工作效率

" 基于笔记问答
:RagChat 我之前关于 Python 的笔记写了什么

" 增量更新索引
:RagIndex

" 全量重建索引
:RagIndexFull
```

### 8.4 快捷键

Lua 配置中已预设：

| 快捷键 | 功能 |
|--------|------|
| `<leader>rs` | RAG 搜索（输入查询） |
| `<leader>rc` | RAG 问答（输入问题） |
| `<leader>ri` | RAG 增量索引 |

### 8.5 把搜索结果插入当前笔记

在 Lua 中添加函数：

```lua
--- 将搜索结果插入当前笔记
function M.insert_results(query)
  local output = run_script("search.py", {
    M.config.vault_path, query,
    "--model", M.config.model,
    "--top-k", tostring(M.config.top_k),
    "--format", "json",
  })

  if #output == 0 then return end

  local results = vim.fn.json_decode(table.concat(output, "\n"))
  local lines = { "", "## RAG 搜索结果: " .. query, "" }

  for i, hit in ipairs(results) do
    table.insert(lines, string.format("%d. **%s** (相关度: %.0f%%)", i, hit.file, hit.score * 100))
    table.insert(lines, "")
    table.insert(lines, "> " .. hit.content:gsub("\n", "\n> "))
    table.insert(lines, "")
  end

  vim.api.nvim_buf_set_lines(0, -1, -1, false, lines)
end

-- 注册命令
vim.api.nvim_create_user_command("RagInsert", function(cmd)
  M.insert_results(cmd.args)
end, { nargs = "+", desc = "RAG 搜索并插入结果" })
```

---

## 9. 性能与优化

### 9.1 索引速度

| 笔记数量 | 首次索引时间 | 增量更新 |
|----------|-------------|---------|
| 100 篇 | ~1 分钟 | ~5 秒 |
| 500 篇 | ~5 分钟 | ~10 秒 |
| 1000 篇 | ~10 分钟 | ~20 秒 |
| 5000 篇 | ~30 分钟 | ~1 分钟 |

> 以上为 `all-MiniLM-L6-v2` 模型、普通笔记本的参考值。

### 9.2 增量索引

```bash
# 只处理变更文件（通过 mtime 判断）
python generate_embeddings.py /path/to/vault --incremental
```

增量索引的原理：
1. 记录每个文件的 `mtime`（修改时间）和 `size`
2. 只处理 mtime 或 size 变化的文件
3. 先删除旧 chunks，再插入新 chunks

### 9.3 Batch 处理

```bash
# 增大 batch size（适合 GPU 或大内存）
python generate_embeddings.py /path/to/vault --batch-size 128

# 减小 batch size（内存紧张时）
python generate_embeddings.py /path/to/vault --batch-size 16
```

### 9.4 模型选择与速度

| 模型 | 维度 | 速度（CPU） | 中文 | 推荐场景 |
|------|------|------------|------|---------|
| all-MiniLM-L6-v2 | 384 | ⚡⚡⚡ | 一般 | 英文笔记，追求速度 |
| paraphrase-multilingual-MiniLM-L12-v2 | 384 | ⚡⚡ | ✅ 好 | 多语言笔记 |
| BAAI/bge-small-zh-v1.5 | 512 | ⚡⚡ | ✅ 最佳 | 中文笔记（⭐推荐） |
| text-embedding-3-small (OpenAI) | 1536 | ⚡⚡⚡ | ✅ 好 | 有 API Key |

### 9.5 内存优化

```python
# 如果内存紧张，用更小的模型
model = SentenceTransformer("all-MiniLM-L6-v2")  # ~80MB

# 而不是
model = SentenceTransformer("all-mpnet-base-v2")  # ~420MB
```

---

## 10. 模型选择

### 10.1 Embedding 模型

**本地模型（推荐）**:

```python
# 英文优先
model = SentenceTransformer("all-MiniLM-L6-v2")  # 384维，~80MB

# 中文优先（⭐推荐中文用户）
model = SentenceTransformer("BAAI/bge-small-zh-v1.5")  # 512维，~90MB

# 多语言
model = SentenceTransformer("paraphrase-multilingual-MiniLM-L12-v2")  # 384维，~420MB
```

**云端模型**:

```python
# OpenAI（需要 API Key）
# 维度 1536，效果最好，但要花钱
import openai
response = openai.embeddings.create(
    model="text-embedding-3-small",
    input=text
)
```

### 10.2 LLM（问答用）

如果用 `chat.py` 的问答功能，需要一个 LLM：

**本地 LLM（零成本，推荐）**:

```bash
# 安装 Ollama
curl -fsSL https://ollama.ai/install.sh | sh

# 下载模型
ollama pull qwen2:7b      # 中文优秀，7B 参数
ollama pull llama3:8b      # 英文优秀
ollama pull phi3:mini      # 轻量，3.8B 参数

# 使用
python chat.py /path/to/vault "问题" --llm qwen2:7b
```

**云端 LLM**:

```bash
# OpenAI
export OPENAI_API_KEY="sk-..."
python chat.py /path/to/vault "问题" --llm gpt-4o-mini

# Claude（通过兼容 API）
export OPENAI_BASE_URL="https://api.anthropic.com/v1"
export OPENAI_API_KEY="sk-ant-..."
python chat.py /path/to/vault "问题" --llm claude-3-haiku-20240307
```

---

## 11. 隐私与安全

### 11.1 笔记发到云端的风险

使用 OpenAI API 时，你的笔记内容会发送到 OpenAI 服务器：

```
你的笔记 → OpenAI API → OpenAI 服务器 → 可能用于模型训练
```

**风险**:
- 笔记中的个人信息、密码、API Key 可能泄露
- 虽然 OpenAI 声明不用于训练，但政策可能变化
- 企业笔记可能违反合规要求

### 11.2 本地方案（零风险）

```bash
# 全本地方案：本地 Embedding + 本地 LLM
python generate_embeddings.py /path/to/vault --model BAAI/bge-small-zh-v1.5
python chat.py /path/to/vault "问题" --llm qwen2:7b
```

**优点**: 笔记永远不会离开你的电脑。

### 11.3 API Key 管理

```bash
# ❌ 不要硬编码
api_key = "sk-abc123..."  # 危险！

# ✅ 用环境变量
export OPENAI_API_KEY="sk-abc123..."

# ✅ 或用 .env 文件（加入 .gitignore）
echo 'OPENAI_API_KEY=sk-abc123...' >> .env
echo '.env' >> .gitignore
```

### 11.4 敏感笔记排除

在 vault 根目录创建 `.ragignore` 文件：

```
# 排除敏感笔记
private/
secrets/
*.secret.md
日记/
```

在 `generate_embeddings.py` 中添加忽略逻辑：

```python
def load_ragignore(vault_path):
    ignore_file = vault_path / ".ragignore"
    if ignore_file.exists():
        with open(ignore_file) as f:
            return [line.strip() for line in f if line.strip() and not line.startswith("#")]
    return []
```

---

## 12. 实战：搭建本地 RAG

**目标**: 从零搭建完整的本地 RAG 系统。

### Step 1: 安装 Python 依赖

```bash
# 确认 Python 版本
python3 --version  # 需要 3.9+

# 创建虚拟环境
python3 -m venv ~/obsidian-rag-env
source ~/obsidian-rag-env/bin/activate

# 安装依赖
pip install chromadb sentence-transformers tiktoken openai rich
```

**预期**: 安装成功，无报错。

### Step 2: 复制脚本到工作目录

```bash
# 创建工作目录
mkdir -p ~/obsidian-rag
cd ~/obsidian-rag

# 复制脚本（从本教程 examples/ 目录）
cp /path/to/obsidian-tutorial/09-rag-search/examples/*.py .
cp /path/to/obsidian-tutorial/09-rag-search/examples/requirements.txt .
```

### Step 3: 运行索引（首次会比较慢）

```bash
# 激活虚拟环境
source ~/obsidian-rag-env/bin/activate

# 首次索引（会下载模型，需要网络）
python generate_embeddings.py ~/obsidian-vault

# 中文笔记用这个
python generate_embeddings.py ~/obsidian-vault --model BAAI/bge-small-zh-v1.5
```

**预期输出**:
```
📚 Obsidian RAG 索引器
  Vault:    /home/user/obsidian-vault
  模型:     all-MiniLM-L6-v2

⏳ 加载 Embedding 模型...
✓ 模型加载完成 (维度: 384)

⏳ 扫描 Vault 文件...
✓ 找到 234 个 .md 文件

索引中... ████████████████████████████████ 234/234

✅ 索引完成！
  处理文件:  234
  生成 Chunks: 876
  索引总量:  876 chunks
```

### Step 4: 测试语义搜索

```bash
# 搜索测试
python search.py ~/obsidian-vault "如何提高工作效率"
python search.py ~/obsidian-vault "学习方法"
python search.py ~/obsidian-vault "焦虑怎么办"
```

**预期**: 看到相关笔记列表，相关度百分比从高到低排列。

### Step 5: 配置 LazyVim 调用

```bash
# 复制 Lua 配置
cp rag-lazyvim.lua ~/.config/nvim/lua/

# 编辑 LazyVim 插件配置
cat > ~/.config/nvim/lua/plugins/rag.lua << 'EOF'
return {
  {
    "rag-lazyvim",
    dir = "~/.config/nvim/lua",
    lazy = false,
    config = function()
      require("rag-lazyvim").setup({
        vault_path = vim.fn.expand("~/obsidian-vault"),
        script_dir = vim.fn.expand("~/obsidian-rag"),
        model = "all-MiniLM-L6-v2",
        top_k = 5,
        output_mode = "split",
      })
    end,
  },
}
EOF
```

**预期**: 重启 Neovim 后，`:RagSearch` 命令可用。

### Step 6: 持续增量更新索引

```bash
# 手动增量更新
python generate_embeddings.py ~/obsidian-vault --incremental

# 或在 LazyVim 中
:RagIndex
```

**自动化方案**（可选）:

```bash
# 添加到 crontab，每小时自动更新
crontab -e
# 添加:
0 * * * * cd ~/obsidian-rag && source ~/obsidian-rag-env/bin/activate && python generate_embeddings.py ~/obsidian-vault --incremental >> /tmp/rag-index.log 2>&1
```

---

## 13. 成本对比

| 方案 | 初始成本 | 月度成本 | 1000 篇笔记 |
|------|---------|---------|-------------|
| Smart Connections (OpenAI) | $0 | ~$1-5 | embedding ~$0.5 |
| Smart Connections (本地) | $0 | $0 | 需要 4GB+ 内存 |
| obsidian-copilot (OpenAI) | $0 | ~$2-10 | 含 Chat 费用 |
| obsidian-copilot (本地) | $0 | $0 | 需要 8GB+ 内存 |
| **本地 Python（⭐）** | **$0** | **$0** | **零成本，全隐私** |
| 云端服务 | $0 | $5-20 | 依赖第三方 |

**推荐**: 本地 Python 方案 = 零成本 + 全隐私 + 完全可控。

---

## 14. 常见错误

### 14.1 Embedding 维度不匹配

```
Error: Embedding dimension mismatch: expected 384, got 512
```

**原因**: 索引和搜索用了不同的模型。

**解决**: 确保 `generate_embeddings.py` 和 `search.py` 使用相同的 `--model` 参数。

```bash
# 重新索引
python generate_embeddings.py /path/to/vault --model BAAI/bge-small-zh-v1.5 --reset
python search.py /path/to/vault "查询" --model BAAI/bge-small-zh-v1.5
```

### 14.2 ChromaDB 路径错误

```
Error: Could not connect to ChromaDB
```

**原因**: 搜索脚本找不到索引目录。

**解决**: 确保搜索时指定的 vault 路径与索引时一致。

```bash
# 检查索引是否存在
ls -la /path/to/vault/.rag_chromadb/
```

### 14.3 模型下载失败

```
Error: ConnectionError: Failed to download model
```

**原因**: 网络问题或 HuggingFace 被墙。

**解决**:
```bash
# 使用镜像
export HF_ENDPOINT=https://hf-mirror.com
python generate_embeddings.py /path/to/vault

# 或手动下载模型到本地
# 然后用本地路径
python generate_embeddings.py /path/to/vault --model /path/to/local/model
```

### 14.4 中文搜索效果差

**原因**: 使用了英文模型（如 `all-MiniLM-L6-v2`）。

**解决**: 换用中文模型：

```bash
python generate_embeddings.py /path/to/vault --model BAAI/bge-small-zh-v1.5 --reset
```

### 14.5 内存不足

```
Error: RuntimeError: CUDA out of memory
```

**解决**:
```bash
# 强制使用 CPU
export CUDA_VISIBLE_DEVICES=""
python generate_embeddings.py /path/to/vault

# 或减小 batch size
python generate_embeddings.py /path/to/vault --batch-size 16
```

### 14.6 Ollama 连接失败

```
Error: Connection refused to localhost:11434
```

**解决**:
```bash
# 确认 Ollama 运行中
ollama list

# 启动 Ollama
ollama serve

# 下载模型
ollama pull qwen2:7b
```

---

## 15. 练习题

### 基础题

**练习 1: 体验 Smart Connections**
1. 安装 Smart Connections 插件
2. 配置 OpenAI API 或本地模型
3. 打开一篇笔记，查看右侧的相关笔记推荐
4. 用 Smart Chat 问一个关于你笔记的问题

**练习 2: 本地索引**
1. 安装 Python 依赖
2. 运行 `generate_embeddings.py` 索引你的 vault
3. 用 `search.py` 搜索 3 个不同的查询
4. 观察语义搜索 vs 关键词搜索的区别

### 进阶题

**练习 3: 搭建完整 RAG**
1. 索引你的 vault
2. 配置 `chat.py`（使用 Ollama 本地 LLM）
3. 问 AI 一个关于你笔记的问题
4. 验证答案是否引用了正确的笔记

**练习 4: LazyVim 集成**
1. 配置 `rag-lazyvim.lua`
2. 用 `:RagSearch` 搜索
3. 用 `:RagChat` 问答
4. 添加 `:RagInsert` 命令，把搜索结果插入当前笔记

**练习 5: 性能优化**
1. 对比不同模型的搜索效果（英文 vs 中文模型）
2. 测试增量索引 vs 全量索引的速度差异
3. 尝试调整 chunk_size，观察对搜索质量的影响

---

## 16. 知识检查清单

完成本章后，你应该能够：

- [ ] 解释 RAG 的三个阶段（索引、检索、生成）
- [ ] 说明 embedding 和向量搜索的原理
- [ ] 对比关键词搜索和语义搜索的区别
- [ ] 使用 Smart Connections 进行语义搜索
- [ ] 使用 obsidian-copilot 进行 Vault QA
- [ ] 运行 `generate_embeddings.py` 索引你的 vault
- [ ] 运行 `search.py` 进行语义搜索
- [ ] 运行 `chat.py` 进行 RAG 问答
- [ ] 在 LazyVim 中配置和使用 RAG 命令
- [ ] 选择合适的 embedding 模型
- [ ] 处理中文笔记的特殊需求
- [ ] 管理 API Key 和隐私安全
- [ ] 排查常见错误（维度不匹配、路径错误等）
- [ ] 执行增量索引更新

---

## 下一章

**[第10章 · 毕业项目](../10-final-project/)** — 综合运用所有知识，搭建完整的 Obsidian + Neovim + AI 工作流。

---

> **本章核心收获**: 你现在拥有了一个完全本地、零成本、全隐私的 RAG 系统。你的笔记不再是静态的文字，而是 AI 可以理解和检索的知识库。这是从"记笔记"到"用笔记"的质变。
