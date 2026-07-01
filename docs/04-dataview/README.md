# 第04章 · Dataview 查询（实战：笔记数据库）

> **目标**: 掌握 Dataview 插件，把笔记库变成可查询的数据库
> **实战项目**: 创建任务仪表盘 + 本周笔记 + 读书统计
> **前置**: 第03章 模板（需要 frontmatter 字段）

---

## TL;DR

**30秒速读**：
- Dataview = 笔记库的 SQL 查询引擎
- 用 YAML frontmatter 定义字段（date、status、rating 等）
- 三大视图：LIST（列表）、TABLE（表格）、TASK（任务）
- 一条查询 = 动态生成，笔记变化自动更新
- **如果只记一件事**：`TABLE FROM "文件夹" WHERE status = "进行中"` 即可上手

---

## 1. Dataview 是什么

### 1.1 把笔记库当数据库

传统笔记：手动维护列表，笔记增删要手动更新索引页。

Dataview 方式：写一条查询语句，自动从所有笔记中提取信息，动态生成列表。

```
传统方式                    Dataview 方式
─────────────              ─────────────
手动写"读书清单"            写一条查询
新增书要手动加              新增笔记自动出现
改状态要改两处              改 frontmatter 即可
容易漏、容易错              永远准确、实时更新
```

### 1.2 核心原理

Dataview 读取笔记的 **frontmatter**（YAML 头部）和 **inline fields**（正文字段），建立索引，然后按查询语句过滤、排序、展示。

```
┌─────────────┐     ┌─────────────┐     ┌─────────────┐
│  笔记 A      │     │  笔记 B      │     │  笔记 C      │
│  tags: 项目  │     │  tags: 项目  │     │  tags: 日记  │
│  status: 进行│     │  status: 完成│     │  status: 进行│
└──────┬──────┘     └──────┬──────┘     └──────┬──────┘
       │                   │                   │
       └───────────────────┼───────────────────┘
                           ▼
                  ┌─────────────────┐
                  │   Dataview 查询   │
                  │   FROM #项目      │
                  │   WHERE status   │
                  └────────┬────────┘
                           ▼
                  ┌─────────────────┐
                  │   动态结果列表    │
                  │   笔记 A         │
                  └─────────────────┘
```

### 1.3 vs 静态列表

| 维度 | 静态列表 | Dataview |
|------|---------|----------|
| 维护成本 | 高（手动更新） | 零（自动） |
| 准确性 | 易遗漏 | 100% 准确 |
| 灵活性 | 固定 | 可随时改查询 |
| 学习成本 | 无 | 需学 DQL 语法 |

---

## 2. 安装与启用

### 2.1 安装步骤

```
1. 打开 Obsidian → 设置 → 第三方插件 → 关闭安全模式
2. 浏览社区插件 → 搜索 "Dataview"
3. 安装 → 启用
```

### 2.2 Dataview 设置

安装后进入设置页面：

| 设置项 | 推荐值 | 说明 |
|--------|--------|------|
| Enable Inline Queries | ✅ 开启 | 允许正文内 `=` 查询 |
| Enable Inline Field Queries | ✅ 开启 | 允许 `key:: value` 语法 |
| Enable JavaScript Queries | ⚠️ 可选 | DataviewJS 高级功能 |
| Date Format | `YYYY-MM-DD` | 日期格式统一 |

### 2.3 验证安装

创建测试笔记：

```yaml
---
title: 测试笔记
status: 进行中
---
```

在另一笔记中输入：

```dataview
LIST
FROM ""
LIMIT 5
```

能显示笔记列表 = 安装成功。

---

## 3. 字段（Fields）

### 3.1 Frontmatter 字段

在笔记顶部用 YAML 定义：

```yaml
---
title: 项目规划
date: 2025-01-15
status: 进行中
tags: [项目, 规划]
author: 张三
rating: 4
deadline: 2025-02-01
---
```

**常用字段类型**：

| 字段名 | 类型 | 示例 | 用途 |
|--------|------|------|------|
| `date` | 日期 | `2025-01-15` | 创建/关联日期 |
| `status` | 文本 | `进行中` | 状态追踪 |
| `tags` | 列表 | `[项目, 规划]` | 分类 |
| `rating` | 数字 | `4` | 评分 |
| `author` | 文本 | `张三` | 作者 |
| `deadline` | 日期 | `2025-02-01` | 截止日期 |
| `aliases` | 列表 | `[规划, 计划]` | 别名 |

### 3.2 Inline 字段

在正文中用 `key:: value` 语法：

```markdown
今天完成了 [[项目A]] 的需求评审。

进度:: 60%
负责人:: 李四
下一步:: 编写技术方案
```

也可以用方括号包裹：

```markdown
[进度:: 60%] 的任务需要加速。
```

**注意**：inline 字段必须在独立行或句子中，不能嵌套在其他语法内。

### 3.3 隐式字段

Dataview 自动为每个笔记生成元数据字段：

| 字段 | 说明 | 示例值 |
|------|------|--------|
| `file.name` | 文件名（不含扩展名） | `项目规划` |
| `file.folder` | 所在文件夹 | `Projects/2025` |
| `file.path` | 完整路径 | `Projects/2025/项目规划.md` |
| `file.ctime` | 创建时间 | `2025-01-15T10:30:00` |
| `file.mtime` | 最后修改时间 | `2025-01-16T14:20:00` |
| `file.size` | 文件大小（字节） | `1234` |
| `file.tags` | 所有标签 | `[#项目, #规划]` |
| `file.outlinks` | 出链 | `[[(项目A)]]` |
| `file.inlinks` | 入链（谁链接了它） | `[[索引页]]` |
| `file.tasks` | 笔记中的任务 | `[Task, Task]` |

**示例**：

```dataview
TABLE file.ctime AS "创建时间", file.mtime AS "修改时间"
FROM "日记"
```

---

## 4. DQL 查询语言

### 4.1 查询类型

Dataview 有四种查询类型：

```dataview
LIST          -- 简单列表
TABLE         -- 表格
TASK          -- 任务列表
CALENDAR      -- 日历视图
```

### 4.2 FROM 来源

`FROM` 指定查询范围：

```dataview
-- 从文件夹
LIST FROM "Projects"

-- 从标签
LIST FROM #项目

-- 从双链（谁链接了某笔记）
LIST FROM [[项目A]]

-- 组合条件
LIST FROM "Projects" AND #进行中    -- 交集
LIST FROM "Projects" OR #归档       -- 并集
LIST FROM "Projects" AND -#废弃     -- 排除
```

### 4.3 WHERE 过滤

```dataview
-- 等于
TABLE status FROM "Projects" WHERE status = "进行中"

-- 不等于
LIST FROM #书 WHERE rating != 5

-- 大于/小于
TABLE rating FROM #书 WHERE rating >= 4

-- 包含
LIST FROM "日记" WHERE contains(tags, "重要")

-- 多条件
TABLE status, deadline FROM "Projects"
WHERE status = "进行中" AND deadline < date(today)
```

**常用函数**：

| 函数 | 说明 | 示例 |
|------|------|------|
| `contains(field, value)` | 包含 | `contains(tags, "项目")` |
| `startswith(field, value)` | 开头 | `startswith(file.name, "2025")` |
| `endswith(field, value)` | 结尾 | `endswith(file.name, "笔记")` |
| `length(field)` | 长度 | `length(file.tasks) > 0` |
| `date(today)` | 今天 | `deadline < date(today)` |

### 4.4 SORT 排序

```dataview
-- 升序（默认）
LIST FROM #书 SORT rating ASC

-- 降序
LIST FROM #书 SORT rating DESC

-- 多级排序
TABLE rating, date FROM #书
SORT rating DESC, date ASC
```

### 4.5 GROUP BY 分组

```dataview
-- 按状态分组
TABLE rows.file.link AS "笔记", rows.deadline AS "截止"
FROM "Projects"
GROUP BY status
SORT status ASC
```

`GROUP BY` 后用 `rows` 访问组内数据。

### 4.6 LIMIT 限制

```dataview
LIST FROM "日记"
SORT file.mtime DESC
LIMIT 10
```

---

## 5. 四大视图详解

### 5.1 LIST 视图

最简单的列表形式：

```dataview
LIST
FROM "Projects"
```

带字段的列表：

```dataview
LIST status
FROM "Projects"
WHERE status = "进行中"
```

### 5.2 TABLE 视图

表格形式，可显示多列：

```dataview
TABLE status AS "状态", deadline AS "截止日期", rating AS "评分"
FROM "Projects"
SORT deadline ASC
```

**效果**：

| 文件 | 状态 | 截止日期 | 评分 |
|------|------|----------|------|
| 项目A | 进行中 | 2025-02-01 | - |
| 项目B | 已完成 | 2025-01-15 | 4 |

### 5.3 TASK 视图

查询所有任务（`- [ ]` 和 `- [x]`）：

```dataview
TASK
FROM "Projects"
WHERE !completed
```

按文件分组：

```dataview
TASK
GROUP BY file.link
```

### 5.4 CALENDAR 视图

按日期字段在日历上显示：

```dataview
CALENDAR date
FROM "日记"
```

---

## 6. 实战：三个实用查询

### Step 1: 本周创建的笔记

**目标**：显示本周创建的所有笔记，按时间倒序。

```dataview
TABLE file.folder AS "文件夹", file.ctime AS "创建时间"
FROM ""
WHERE file.ctime >= date(today) - dur(7 days)
SORT file.ctime DESC
```

**解释**：
- `date(today)` → 今天的日期
- `dur(7 days)` → 7天的时间段
- `file.ctime` → 笔记创建时间
- `>=` → 大于等于（本周内）

**变体**：显示最近修改的笔记

```dataview
TABLE file.mtime AS "最后修改"
FROM ""
WHERE file.mtime >= date(today) - dur(3 days)
SORT file.mtime DESC
LIMIT 20
```

### Step 2: 任务仪表盘

**目标**：汇总所有未完成任务，按优先级分组。

```dataview
TASK
WHERE !completed
GROUP BY file.link
SORT file.ctime DESC
```

**带优先级的版本**（需要 frontmatter 定义 priority）：

```dataview
TABLE file.tasks.text AS "任务", priority AS "优先级"
FROM ""
WHERE length(file.tasks) > 0 AND priority != "低"
GROUP BY priority
SORT priority DESC
```

**只显示今天的任务**：

```dataview
TASK
WHERE !completed AND contains(text, date(today).toString("MM-dd"))
```

### Step 3: 读书统计

**目标**：统计所有读过的书，按评分排序。

**前置**：每本书的笔记需要 frontmatter：

```yaml
---
title: 深入理解计算机系统
author: Randal E. Bryant
rating: 5
status: 已读完
date: 2025-01-10
tags: [书, 计算机]
---
```

**查询**：

```dataview
TABLE author AS "作者", rating AS "评分", status AS "状态", date AS "日期"
FROM #书
SORT rating DESC
```

**统计已读数量**：

```dataview
LIST
FROM #书
WHERE status = "已读完"
```

**按评分筛选好书**：

```dataview
TABLE author AS "作者", rating AS "评分"
FROM #书
WHERE rating >= 4
SORT rating DESC, date DESC
```

---

## 7. DataviewJS 简介

当 DQL 无法满足需求时，用 JavaScript 编写更复杂的查询：

````markdown
```dataviewjs
const pages = dv.pages('#书')
  .where(p => p.rating >= 4)
  .sort(p => p.rating, 'desc')
  .limit(10);

dv.table(
  ["书名", "作者", "评分"],
  pages.map(p => [p.file.link, p.author, p.rating])
);
```
````

**何时用 DataviewJS**：

| 场景 | DQL | DataviewJS |
|------|-----|------------|
| 简单列表/表格 | ✅ | 不需要 |
| 条件过滤 | ✅ | 不需要 |
| 复杂逻辑（循环、条件） | ❌ | ✅ |
| 自定义渲染 | ❌ | ✅ |
| 调用外部数据 | ❌ | ✅ |

**DataviewJS 常用 API**：

```javascript
dv.pages('#标签')           // 获取页面列表
dv.pages('"文件夹"')        // 从文件夹
dv.current()                // 当前页面
dv.table(headers, values)   // 渲染表格
dv.list(values)             // 渲染列表
dv.taskList(tasks, groupBy) // 渲染任务
```

---

## 8. 实用查询片段库

### 8.1 最近修改的笔记

```dataview
TABLE file.mtime AS "修改时间"
FROM ""
SORT file.mtime DESC
LIMIT 15
```

### 8.2 待办事项（未完成）

```dataview
TASK
WHERE !completed
GROUP BY file.link
```

### 8.3 已完成的任务

```dataview
TASK
WHERE completed
GROUP BY file.link
```

### 8.4 按标签统计笔记数量

```dataview
TABLE length(rows) AS "数量"
FROM ""
WHERE length(file.tags) > 0
GROUP BY file.tags
SORT length(rows) DESC
```

### 8.5 最近创建的日记

```dataview
TABLE date AS "日期", weather AS "天气", mood AS "心情"
FROM "日记"
WHERE date != null
SORT date DESC
LIMIT 7
```

### 8.6 项目进度追踪

```dataview
TABLE status AS "状态", progress AS "进度", deadline AS "截止"
FROM #项目
WHERE status != "归档"
SORT deadline ASC
```

### 8.7 孤立笔记（没有链接的笔记）

```dataview
LIST
FROM ""
WHERE length(file.inlinks) = 0 AND length(file.outlinks) = 0
```

### 8.8 大文件列表

```dataview
TABLE file.size AS "大小"
FROM ""
SORT file.size DESC
LIMIT 10
```

### 8.9 按作者分组的笔记

```dataview
TABLE rows.file.link AS "笔记"
FROM ""
WHERE author != null
GROUP BY author
```

### 8.10 本周修改的项目

```dataview
TABLE file.mtime AS "最后修改", status AS "状态"
FROM #项目
WHERE file.mtime >= date(today) - dur(7 days)
SORT file.mtime DESC
```

---

## 9. 性能与限制

### 9.1 性能优化

| 问题 | 原因 | 解决方案 |
|------|------|----------|
| 查询慢 | 笔记太多 | 用 `LIMIT` 限制结果数 |
| 页面卡顿 | 查询太多 | 减少单页查询数量 |
| 索引慢 | 文件夹太深 | 精简 `FROM` 范围 |

### 9.2 最佳实践

```
✅ 用具体文件夹代替全库扫描
✅ 加 LIMIT 限制结果数
✅ 避免在单页放超过 10 个查询
✅ 复杂查询用 DataviewJS

❌ 不要在 FROM "" 扫描全库后不加 LIMIT
❌ 不要嵌套复杂 GROUP BY
❌ 不要在首页放大量重型查询
```

### 9.3 缓存机制

Dataview 会缓存索引数据，笔记修改后自动更新。但：

- 新建笔记后可能需要几秒才出现在查询中
- 修改 frontmatter 后刷新页面查看最新结果
- 可在设置中手动刷新索引

---

## 10. 常见错误

### 10.1 字段拼错

```yaml
# 错误：status 拼错
---
staus: 进行中
---

# 查询找不到结果
LIST WHERE status = "进行中"  # 无结果
```

**解决**：检查 YAML 字段名拼写，注意大小写敏感。

### 10.2 YAML 格式错误

```yaml
# 错误：缺少引号
---
title: 项目: A
---

# 正确
---
title: "项目: A"
---
```

### 10.3 FROM 语法错误

```dataview
-- 错误
LIST FROM Projects

-- 正确：文件夹需要引号
LIST FROM "Projects"

-- 正确：标签不需要引号
LIST FROM #项目
```

### 10.4 Dataview 不渲染

**可能原因**：
1. 插件未启用 → 设置中启用
2. 代码块标记错误 → 用 ` ```dataview ` 不是 ` ```sql `
3. 语法错误 → 检查查询语句
4. 预览模式 → 确保在阅读模式下查看

### 10.5 日期比较失败

```dataview
-- 错误：date 字段为空
LIST WHERE date > date(today)

-- 正确：先过滤掉空值
LIST WHERE date != null AND date > date(today)
```

---

## 11. 练习题

### 基础

**练习 1**：查询所有带 `#项目` 标签的笔记

```dataview
-- 你的代码
```

**练习 2**：显示最近 5 条修改的笔记

```dataview
-- 你的代码
```

### 进阶

**练习 3**：按状态分组显示所有任务

```dataview
-- 你的代码
```

**练习 4**：创建一个读书统计表，包含书名、作者、评分、状态

```dataview
-- 你的代码
```

### 挑战

**练习 5**：创建一个"本周回顾"页面，包含：
- 本周创建的笔记
- 本周完成的任务
- 本周修改的项目

---

## 12. 知识检查清单

- [ ] 理解 Dataview 的核心概念（字段、查询、视图）
- [ ] 能在 frontmatter 中定义常用字段
- [ ] 掌握 LIST、TABLE、TASK 三种查询类型
- [ ] 会用 FROM、WHERE、SORT、GROUP BY 子句
- [ ] 能用隐式字段（file.name、file.ctime 等）
- [ ] 能创建本周笔记列表
- [ ] 能创建任务仪表盘
- [ ] 能创建读书统计表
- [ ] 了解 DataviewJS 的使用场景
- [ ] 知道常见错误和解决方法

---

## 下一步

**下一章**：[第05章 · 插件生态](../05-plugins/README.md) — 探索更多提升效率的 Obsidian 插件

**本章收获**：
- ✅ Dataview 安装与配置
- ✅ 字段系统（frontmatter、inline、隐式）
- ✅ DQL 查询语言（LIST、TABLE、TASK）
- ✅ 三个实战查询（本周笔记、任务仪表盘、读书统计）
- ✅ 10 个实用查询片段

---

> **提示**：Dataview 的核心是"一次定义，终身受益"。花 5 分钟写好 frontmatter，之后所有查询都是自动的。
