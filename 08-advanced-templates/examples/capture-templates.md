# Capture 模板集

> 本文件包含多种 capture 场景的模板，配合 Telekastout 或 QuickAdd 使用。

## 1. 基础 Capture 模板

最简单的 capture 模板，用于快速记录想法：

```markdown
---
created: <% tp.date.now("YYYY-MM-DD HH:mm") %>
status: inbox
tags:
  - capture
---

# <% tp.system.prompt("标题", "快速记录") %>

<% tp.system.prompt("内容") %>

---
*<% tp.date.now("HH:mm") %>*
```

## 2. 任务 Capture 模板

用于快速记录待办事项：

```markdown
---
created: <% tp.date.now("YYYY-MM-DD HH:mm") %>
status: inbox
type: task
priority: <% tp.system.suggester(["🔴 高", "🟡 中", "🟢 低"], ["high", "medium", "low"]) %>
tags:
  - task
---

# 📋 <% tp.system.prompt("任务名称") %>

## 描述

<% tp.system.prompt("任务描述（可选）", "") %>

## 截止日期

<% tp.system.prompt("截止日期（可选）", "无") %>

## 状态

- [ ] 待办
- [ ] 进行中
- [ ] 完成

---
*创建于 <% tp.date.now("HH:mm") %>*

<% tp.file.cursor(1) %>
```

## 3. 会议 Capture 模板

用于快速记录会议要点：

```markdown
---
created: <% tp.date.now("YYYY-MM-DD HH:mm") %>
status: inbox
type: meeting
attendees: <% tp.system.prompt("参会人员") %>
tags:
  - meeting
---

# 🤝 <% tp.system.prompt("会议主题") %>

## 基本信息

- **时间**: <% tp.date.now("YYYY-MM-DD HH:mm") %>
- **参会人员**: <% tp.system.prompt("参会人员") %>
- **地点**: <% tp.system.prompt("地点", "线上") %>

## 会议要点

1. 
2. 
3. 

## 行动项

- [ ] <% tp.system.prompt("第一个行动项（可选）", "") %>
- [ ] 

## 下次会议

- 时间: 
- 主题: 

---
*<% tp.date.now("HH:mm") %>*

<% tp.file.cursor(1) %>
```

## 4. 读书笔记 Capture 模板

用于快速记录读书想法：

```markdown
---
created: <% tp.date.now("YYYY-MM-DD HH:mm") %>
status: inbox
type: reading
book: <% tp.system.prompt("书名") %>
page: <% tp.system.prompt("页码", "") %>
tags:
  - reading
---

# 📖 读书笔记 - 《<% tp.system.prompt("书名") %>》

## 原文引用

> <% tp.system.prompt("原文引用") %>

## 个人思考

<% tp.system.prompt("你的想法") %>

## 行动项

- [ ] 

---
*<% tp.date.now("HH:mm") %> | 第 <% tp.system.prompt("页码", "?") %> 页*
```

## 5. 灵感 Capture 模板

用于快速记录灵感和创意：

```markdown
---
created: <% tp.date.now("YYYY-MM-DD HH:mm") %>
status: inbox
type: idea
category: <% tp.system.suggester(["💡 创意", "🔧 技术", "📝 写作", "🎯 目标"], ["creative", "tech", "writing", "goal"]) %>
tags:
  - idea
---

# 💡 <% tp.system.prompt("灵感标题") %>

## 灵感描述

<% tp.system.prompt("描述你的灵感") %>

## 为什么重要

<% tp.system.prompt("这个灵感为什么重要？", "") %>

## 下一步

- [ ] 
- [ ] 

---
*<% tp.date.now("HH:mm") %>*

<% tp.file.cursor(1) %>
```

## 6. 问题 Capture 模板

用于快速记录问题和疑问：

```markdown
---
created: <% tp.date.now("YYYY-MM-DD HH:mm") %>
status: inbox
type: question
urgency: <% tp.system.suggester(["🔴 紧急", "🟡 一般", "🟢 不急"], ["urgent", "normal", "low"]) %>
tags:
  - question
---

# ❓ <% tp.system.prompt("问题") %>

## 问题描述

<% tp.system.prompt("详细描述问题") %>

## 已尝试

- 

## 相关资料

- 

## 解决方案

> 

---
*<% tp.date.now("HH:mm") %>*

<% tp.file.cursor(1) %>
```

## 7. 代码片段 Capture 模板

用于快速记录代码片段：

```markdown
---
created: <% tp.date.now("YYYY-MM-DD HH:mm") %>
status: inbox
type: code
language: <% tp.system.prompt("编程语言", "javascript") %>
tags:
  - code
---

# 🖥️ <% tp.system.prompt("代码片段名称") %>

## 描述

<% tp.system.prompt("代码用途") %>

## 代码

```<% tp.system.prompt("编程语言", "javascript") %>
// 在这里粘贴代码
```

## 使用场景

<% tp.system.prompt("什么时候用这段代码？", "") %>

## 注意事项

- 

---
*<% tp.date.now("HH:mm") %>*

<% tp.file.cursor(1) %>
```

## 8. 链接 Capture 模板

用于快速记录网页链接：

```markdown
---
created: <% tp.date.now("YYYY-MM-DD HH:mm") %>
status: inbox
type: link
url: <% tp.system.prompt("URL") %>
tags:
  - link
---

# 🔗 <% tp.system.prompt("链接标题") %>

## 链接

<% tp.system.prompt("URL") %>

## 为什么收藏

<% tp.system.prompt("为什么收藏这个链接？") %>

## 关键信息

- 

## 标签

- 

---
*<% tp.date.now("HH:mm") %>*

<% tp.file.cursor(1) %>
```

## 9. 每日反思 Capture 模板

用于快速记录每日反思：

```markdown
---
created: <% tp.date.now("YYYY-MM-DD HH:mm") %>
status: inbox
type: reflection
tags:
  - reflection
---

# 🌟 每日反思 - <% tp.date.now("YYYY-MM-DD") %>

## 今天做得好的

1. 
2. 
3. 

## 今天可以改进的

1. 
2. 

## 明天最重要的事

1. 

## 今日感恩

> 

---
*<% tp.date.now("HH:mm") %>*

<% tp.file.cursor(1) %>
```

## 10. Telekastout 专用 Capture 模板

简化版，适合 Telekastout capture 使用：

```markdown
---
created: {{date}} {{time}}
status: inbox
---

# {{title}}

---
*{{time}}*
```

> **说明**：Telekastout 使用 `{{date}}`、`{{time}}`、`{{title}}` 变量，不使用 Templater 语法。

## 使用建议

1. **选择合适的模板**：根据记录内容选择对应模板
2. **定期整理**：每天花 5 分钟整理 inbox
3. **移动归档**：把内容移到正确的文件夹
4. **添加标签**：给内容打上合适的标签
5. **删除无用**：删掉不再需要的 capture
