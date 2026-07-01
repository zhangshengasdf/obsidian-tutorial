# Frontmatter 字段设计指南

> 如何设计笔记的 frontmatter，让 Dataview 查询更高效

---

## 什么是 Frontmatter

Frontmatter 是笔记顶部的 YAML 块，用 `---` 包围：

```yaml
---
title: 笔记标题
date: 2025-01-15
status: 进行中
---
```

---

## 字段设计原则

### 1. 保持一致性

所有同类笔记使用相同的字段名：

```yaml
# ✅ 好：所有项目笔记都有 status
---
status: 进行中
---

# ❌ 差：有的用 status，有的用 state
---
state: 进行中
---
```

### 2. 使用标准类型

| 字段 | 类型 | 示例 | 说明 |
|------|------|------|------|
| `date` | 日期 | `2025-01-15` | 使用 YYYY-MM-DD |
| `status` | 文本 | `进行中` | 统一状态值 |
| `rating` | 数字 | `4` | 1-5 评分 |
| `tags` | 列表 | `[项目, 规划]` | 用方括号 |
| `author` | 文本 | `张三` | 单个作者 |
| `deadline` | 日期 | `2025-02-01` | 截止日期 |

### 3. 避免嵌套

```yaml
# ❌ 差：嵌套复杂
---
project:
  name: 项目A
  status: 进行中
  deadline: 2025-02-01
---

# ✅ 好：扁平结构
---
project: 项目A
status: 进行中
deadline: 2025-02-01
---
```

---

## 常用字段模板

### 项目笔记

```yaml
---
title: 项目名称
status: 进行中  # 进行中、已完成、已归档
priority: 高    # 高、中、低
deadline: 2025-02-01
progress: 60    # 进度百分比
tags: [项目]
---
```

### 读书笔记

```yaml
---
title: 书名
author: 作者
rating: 4       # 1-5 评分
status: 已读完  # 想读、在读、已读完
date: 2025-01-10  # 读完日期
tags: [书, 计算机]
---
```

### 日记

```yaml
---
date: 2025-01-15
weather: 晴
mood: 好
tags: [日记]
---
```

### 会议记录

```yaml
---
title: 会议主题
date: 2025-01-15
attendees: [张三, 李四, 王五]
tags: [会议]
---
```

### 学习笔记

```yaml
---
title: 主题
subject: 学科
difficulty: 中等  # 简单、中等、困难
status: 已完成
tags: [学习]
---
```

---

## 状态值设计

### 项目状态

```yaml
status: 进行中    # 进行中、已完成、已归档、已取消
```

### 任务状态

```yaml
status: 待办      # 待办、进行中、已完成、已取消
```

### 读书状态

```yaml
status: 在读      # 想读、在读、已读完、已放弃
```

### 优先级

```yaml
priority: 高      # 高、中、低
```

---

## 标签设计

### 层级标签

```yaml
tags:
  - 项目
  - 项目/前端
  - 项目/后端
```

### 分类标签

```yaml
tags:
  - 类型/项目
  - 类型/日记
  - 状态/进行中
```

### 避免过度标签

```yaml
# ❌ 差：标签太多
tags: [项目, 前端, React, 2025, 进行中, 重要]

# ✅ 好：精简标签
tags: [项目, 前端]
```

---

## 日期字段设计

### 单日期

```yaml
date: 2025-01-15
```

### 多日期

```yaml
startDate: 2025-01-15
endDate: 2025-02-01
deadline: 2025-01-30
```

### 日期格式

```yaml
# ✅ 推荐：ISO 格式
date: 2025-01-15

# ❌ 避免：非标准格式
date: 2025/01/15
date: 15-01-2025
```

---

## 评分字段设计

### 数字评分

```yaml
rating: 4  # 1-5
```

### 文字评分

```yaml
rating: 优秀  # 优秀、良好、一般、差
```

### 星级评分

```yaml
stars: 4  # 1-5
```

---

## 字段命名规范

### 使用小写

```yaml
# ✅ 好
title: 标题
status: 状态

# ❌ 差
Title: 标题
STATUS: 状态
```

### 使用驼峰或下划线

```yaml
# 驼峰
startDate: 2025-01-15
endDate: 2025-02-01

# 下划线
start_date: 2025-01-15
end_date: 2025-02-01
```

### 避免特殊字符

```yaml
# ✅ 好
project-name: 项目A

# ❌ 差
project name: 项目A
project.name: 项目A
```

---

## Dataview 查询示例

### 按状态查询

```dataview
LIST
FROM #项目
WHERE status = "进行中"
```

### 按日期查询

```dataview
TABLE date AS "日期"
FROM #日记
WHERE date >= date(today) - dur(7 days)
```

### 按评分查询

```dataview
TABLE rating AS "评分"
FROM #书
WHERE rating >= 4
```

### 按标签查询

```dataview
LIST
FROM #项目
WHERE contains(tags, "前端")
```

---

## 最佳实践

### 1. 先设计再写

在开始写笔记前，先设计好字段结构：

```
1. 确定笔记类型（项目、读书、日记等）
2. 列出需要的字段
3. 统一字段名和值
4. 创建模板
```

### 2. 使用模板

用 Obsidian 模板功能自动填充 frontmatter：

```yaml
---
title: {{title}}
date: {{date}}
status: 进行中
tags: [项目]
---
```

### 3. 定期检查

定期检查字段一致性：

```dataview
LIST
FROM #项目
WHERE status = null
```

### 4. 文档化

在笔记库根目录创建字段说明文档：

```markdown
# 字段说明

## 项目笔记
- status: 进行中、已完成、已归档
- priority: 高、中、低
- deadline: YYYY-MM-DD

## 读书笔记
- rating: 1-5
- status: 想读、在读、已读完
```

---

## 常见错误

### 1. 字段名不一致

```yaml
# 笔记 A
status: 进行中

# 笔记 B
state: 进行中  # ❌ 字段名不同
```

### 2. 值不一致

```yaml
# 笔记 A
status: 进行中

# 笔记 B
status: 进行  # ❌ 值不同
```

### 3. 日期格式错误

```yaml
# ❌ 错误
date: 2025/01/15
date: 15-01-2025

# ✅ 正确
date: 2025-01-15
```

### 4. 缺少引号

```yaml
# ❌ 错误
title: 项目: A

# ✅ 正确
title: "项目: A"
```

---

## 总结

好的 frontmatter 设计应该：

1. **一致**：同类笔记使用相同字段
2. **简洁**：只包含必要字段
3. **规范**：统一命名和值
4. **可查询**：方便 Dataview 提取

设计好 frontmatter，让 Dataview 查询事半功倍！
