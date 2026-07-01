---
type: moc
tags: [moc, learning]
created: <% tp.date.now("YYYY-MM-DD") %>
updated: <% tp.date.now("YYYY-MM-DD") %>
---

# 📖 学习 MOC

> 所有学习笔记的索引和管理中心

## 正在学习

```dataview
TABLE 
  type AS "类型",
  progress AS "进度",
  start_date AS "开始日期"
FROM "areas/area-learning"
WHERE status = "learning"
SORT start_date DESC
```

## 已完成学习

```dataview
TABLE 
  type AS "类型",
  rating AS "评价",
  finish_date AS "完成日期"
FROM "areas/area-learning"
WHERE status = "finished"
SORT finish_date DESC
LIMIT 10
```

## 学习笔记模板

### 课程笔记模板

```markdown
---
title: 课程名称
platform: 平台
instructor: 讲师
type: course
status: learning|finished
rating: ⭐⭐⭐⭐⭐
start_date: YYYY-MM-DD
finish_date: YYYY-MM-DD
tags: [course, 领域标签]
---

# 课程名称

## 课程信息
- **平台**: 
- **讲师**: 
- **时长**: 
- **推荐指数**: ⭐⭐⭐⭐⭐

## 课程大纲
1. 模块1
2. 模块2
3. 模块3

## 章节笔记

### 第1节
- 要点1
- 要点2

### 第2节
- 要点1
- 要点2

## 核心收获
> 学完这门课，我最大的收获是...

## 行动清单
- [ ] 行动1
- [ ] 行动2

## 相关笔记
- [[相关笔记1]]
```

### 技能学习模板

```markdown
---
title: 技能名称
type: skill
status: learning|practiced|mastered
level: beginner|intermediate|advanced
start_date: YYYY-MM-DD
tags: [skill, 领域标签]
---

# 技能名称

## 技能概述
> 这个技能是什么，为什么学

## 学习路径
1. **入门**: 基础概念
2. **进阶**: 核心技巧
3. **精通**: 高级应用

## 学习资源
- [[资源1]]
- [[资源2]]

## 学习笔记
### 基础概念
- 概念1
- 概念2

### 核心技巧
- 技巧1
- 技巧2

## 实践记录
### YYYY-MM-DD
- 实践内容
- 收获

## 相关笔记
- [[相关笔记1]]
```

### 概念笔记模板

```markdown
---
title: 概念名称
type: concept
created: YYYY-MM-DD
tags: [concept, 领域标签]
---

# 概念名称

## 概念定义
> 用一句话定义这个概念

## 详细解释
> 用几段话详细解释

## 示例
```代码示例```

## 应用场景
- 场景1
- 场景2

## 相关概念
- [[相关概念1]]
- [[相关概念2]]

## 参考资料
- [链接1](url)
- [链接2](url)
```

## 学习分类

### 按类型

- **课程**: 在线课程、培训
- **技能**: 编程、设计、写作
- **概念**: 理论、原理、方法论
- **工具**: 软件、框架、平台

### 按领域

- **技术**: 编程、架构、DevOps
- **设计**: UI/UX、平面、动效
- **商业**: 产品、运营、营销
- **软技能**: 沟通、领导、时间管理

## 学习技巧

### 1. 学习规划

```markdown
## 学习规划清单
- [ ] 明确学习目标
- [ ] 选择学习资源
- [ ] 制定学习计划
- [ ] 安排学习时间
- [ ] 设置里程碑
```

### 2. 学习执行

```markdown
## 学习方法
1. **输入**: 阅读、观看、听讲
2. **处理**: 笔记、思考、关联
3. **输出**: 实践、教授、写作
4. **回顾**: 复习、应用、迭代
```

### 3. 学习回顾

```markdown
## 回顾清单
- [ ] 学到了什么？
- [ ] 如何应用？
- [ ] 有什么疑问？
- [ ] 下一步学什么？
```

## 学习统计

```dataview
TABLE length(rows) AS "数量"
FROM "areas/area-learning"
WHERE status = "finished"
GROUP BY type AS "类型"
SORT "数量" DESC
```

## 学习路径

### 编程学习路径

```
入门 → 基础 → 进阶 → 实战 → 精通
  │       │       │       │       │
  ▼       ▼       ▼       ▼       ▼
语法    数据结构  框架    项目    架构
```

### 设计学习路径

```
入门 → 基础 → 进阶 → 实战 → 精通
  │       │       │       │       │
  ▼       ▼       ▼       ▼       ▼
理论    工具    原则    项目    风格
```

## 相关 MOC

- [[moc-reading|阅读 MOC]] - 学习相关阅读
- [[moc-programming|编程 MOC]] - 技术学习
- [[moc-projects|项目 MOC]] - 学习项目

---

> **学习心得**: 学习不是为了知道，而是为了做到。每学一个概念，至少找一个应用场景。
