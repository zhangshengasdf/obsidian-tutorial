---
type: moc
tags: [moc, project]
created: <% tp.date.now("YYYY-MM-DD") %>
updated: <% tp.date.now("YYYY-MM-DD") %>
---

# 🎯 项目 MOC

> 所有项目的索引和管理中心

## 进行中的项目

```dataview
TABLE 
  status AS "状态",
  priority AS "优先级",
  deadline AS "截止日期",
  progress AS "进度"
FROM "projects"
WHERE status = "active"
SORT priority ASC
```

## 已完成的项目

```dataview
TABLE 
  finish_date AS "完成日期",
  rating AS "评价"
FROM "projects"
WHERE status = "done"
SORT finish_date DESC
LIMIT 10
```

## 项目模板

### 项目结构

```
projects/
├── prj-项目名/
│   ├── _project.md      # 项目 MOC（本文件的子集）
│   ├── requirements.md   # 需求文档
│   ├── design.md         # 设计文档
│   ├── progress.md       # 进展记录
│   └── ...
└── ...
```

### 项目 MOC 模板

```markdown
---
title: 项目名称
type: project
status: active|done|archived
priority: high|medium|low
start_date: YYYY-MM-DD
deadline: YYYY-MM-DD
tags: [project]
---

# 项目名称

## 项目概述
> 一句话描述这个项目

## 目标
- 目标1
- 目标2

## 任务清单
- [ ] 任务1
- [ ] 任务2

## 相关笔记
- [[笔记1]]
- [[笔记2]]

## 进展记录
### YYYY-MM-DD
- 进展内容
```

## 项目分类

### 按类型

- **软件开发**: 编程项目、工具开发
- **学习项目**: 课程学习、技能提升
- **创作项目**: 写作、设计、视频
- **生活项目**: 装修、旅行、活动

### 按状态

- **规划中**: 还未开始
- **进行中**: 正在执行
- **暂停中**: 临时搁置
- **已完成**: 已经结束
- **已归档**: 不再关注

## 项目管理技巧

### 1. 项目启动

```markdown
## 项目启动清单
- [ ] 明确项目目标
- [ ] 估算时间和资源
- [ ] 创建项目 MOC
- [ ] 分解任务清单
- [ ] 设置截止日期
```

### 2. 项目执行

```markdown
## 每日检查
- 今天完成了什么？
- 遇到了什么问题？
- 明天计划做什么？

## 每周回顾
- 本周进展如何？
- 是否需要调整计划？
- 有什么收获？
```

### 3. 项目结束

```markdown
## 项目结束清单
- [ ] 完成所有任务
- [ ] 总结经验教训
- [ ] 归档项目文档
- [ ] 更新项目状态
- [ ] 庆祝完成！
```

## 相关 MOC

- [[moc-learning|学习 MOC]] - 学习相关项目
- [[moc-programming|编程 MOC]] - 编程相关项目

---

> **项目管理心得**: 小步快跑，持续迭代。不要追求完美，先完成再完善。
