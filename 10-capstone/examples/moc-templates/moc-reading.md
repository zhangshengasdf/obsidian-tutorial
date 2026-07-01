---
type: moc
tags: [moc, reading]
created: <% tp.date.now("YYYY-MM-DD") %>
updated: <% tp.date.now("YYYY-MM-DD") %>
---

# 📚 阅读 MOC

> 所有阅读笔记的索引和管理中心

## 正在读

```dataview
TABLE 
  author AS "作者",
  progress AS "进度",
  start_date AS "开始日期"
FROM "areas/area-reading"
WHERE status = "reading"
SORT start_date DESC
```

## 已读完

```dataview
TABLE 
  author AS "作者",
  rating AS "评分",
  finish_date AS "完成日期"
FROM "areas/area-reading"
WHERE status = "finished"
SORT rating DESC
```

## 想读

```dataview
TABLE 
  author AS "作者",
  source AS "来源"
FROM "areas/area-reading"
WHERE status = "want"
SORT file.cday DESC
```

## 阅读模板

### 读书笔记模板

```markdown
---
title: 书名
author: 作者
type: book
status: reading|finished|want
rating: ⭐⭐⭐⭐⭐
start_date: YYYY-MM-DD
finish_date: YYYY-MM-DD
tags: [book, 领域标签]
---

# 《书名》

## 基本信息
- **作者**: 
- **推荐指数**: ⭐⭐⭐⭐⭐
- **一句话总结**: 

## 核心观点
> 这本书最重要的3个观点

## 章节笔记

### 第1章
- 要点1
- 要点2

### 第2章
- 要点1
- 要点2

## 金句摘录
> 金句1

> 金句2

## 行动清单
- [ ] 行动1
- [ ] 行动2

## 相关笔记
- [[相关笔记1]]
- [[相关笔记2]]
```

### 文章笔记模板

```markdown
---
title: 文章标题
author: 作者
source: 来源
type: article
created: YYYY-MM-DD
tags: [article, 领域标签]
---

# 文章标题

## 核心观点
> 文章的主要观点

## 详细内容
- 要点1
- 要点2

## 个人思考
> 我对这篇文章的看法

## 相关笔记
- [[相关笔记1]]
```

## 阅读分类

### 按类型

- **书籍**: 纸质书、电子书
- **文章**: 博客、论文、新闻
- **文档**: 技术文档、官方指南
- **教程**: 视频教程、在线课程

### 按领域

- **技术**: 编程、架构、工具
- **商业**: 管理、营销、财务
- **个人成长**: 习惯、效率、心理
- **生活**: 健康、美食、旅行

## 阅读技巧

### 1. 选书

```markdown
## 选书清单
- [ ] 这本书解决什么问题？
- [ ] 作者是否可信？
- [ ] 是否有其他推荐？
- [ ] 是否符合当前需求？
```

### 2. 阅读

```markdown
## 阅读方法
1. **快速浏览**: 目录、前言、结论
2. **重点阅读**: 核心章节
3. **笔记记录**: 关键要点、金句
4. **思考应用**: 如何应用到实际
```

### 3. 回顾

```markdown
## 回顾清单
- [ ] 这本书的核心观点是什么？
- [ ] 我学到了什么？
- [ ] 如何应用到实际？
- [ ] 是否推荐给他人？
```

## 阅读统计

```dataview
TABLE length(rows) AS "数量"
FROM "areas/area-reading"
WHERE status = "finished"
GROUP BY dateformat(finish_date, "yyyy") AS "年份"
SORT "年份" DESC
```

## 相关 MOC

- [[moc-learning|学习 MOC]] - 学习相关阅读
- [[moc-programming|编程 MOC]] - 技术相关阅读

---

> **阅读心得**: 读书不是为了读完，而是为了改变。每本书至少带走一个行动点。
