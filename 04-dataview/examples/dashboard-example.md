# Dataview 仪表盘示例

> 完整的个人仪表盘，包含多个查询，复制到一个笔记即可使用

---

## 使用方法

1. 创建新笔记，命名为"仪表盘"或"Dashboard"
2. 复制以下内容到笔记中
3. 切换到阅读模式查看效果
4. 根据自己的文件夹结构调整 `FROM` 路径

---

## 本周概览

### 本周创建的笔记

```dataview
TABLE file.folder AS "文件夹", file.ctime AS "创建时间"
FROM ""
WHERE file.ctime >= date(today) - dur(7 days)
SORT file.ctime DESC
```

### 本周修改的笔记

```dataview
TABLE file.folder AS "文件夹", file.mtime AS "修改时间"
FROM ""
WHERE file.mtime >= date(today) - dur(7 days)
SORT file.mtime DESC
LIMIT 20
```

---

## 任务管理

### 未完成任务

```dataview
TASK
WHERE !completed
GROUP BY file.link
```

### 今天到期的任务

```dataview
TASK
WHERE !completed AND contains(text, date(today).toString("MM-dd"))
```

### 已完成任务（本周）

```dataview
TASK
WHERE completed AND file.mtime >= date(today) - dur(7 days)
GROUP BY file.link
```

---

## 项目追踪

### 进行中的项目

```dataview
TABLE status AS "状态", deadline AS "截止日期", progress AS "进度"
FROM #项目
WHERE status = "进行中"
SORT deadline ASC
```

### 即将到期的项目

```dataview
TABLE status AS "状态", deadline AS "截止日期"
FROM #项目
WHERE deadline != null AND deadline <= date(today) + dur(7 days)
SORT deadline ASC
```

### 已完成的项目

```dataview
TABLE status AS "状态", completionDate AS "完成日期"
FROM #项目
WHERE status = "已完成"
SORT completionDate DESC
LIMIT 10
```

---

## 读书统计

### 正在读的书

```dataview
TABLE author AS "作者", progress AS "进度"
FROM #书
WHERE status = "在读"
```

### 已读完的书（按评分）

```dataview
TABLE author AS "作者", rating AS "评分", date AS "读完日期"
FROM #书
WHERE status = "已读完"
SORT rating DESC
```

### 想读的书

```dataview
LIST author
FROM #书
WHERE status = "想读"
```

---

## 最近活动

### 最近修改的笔记

```dataview
TABLE file.mtime AS "修改时间"
FROM ""
SORT file.mtime DESC
LIMIT 10
```

### 最近创建的笔记

```dataview
TABLE file.ctime AS "创建时间"
FROM ""
SORT file.ctime DESC
LIMIT 10
```

---

## 标签统计

### 所有标签及数量

```dataview
TABLE length(rows) AS "笔记数量"
FROM ""
WHERE length(file.tags) > 0
GROUP BY file.tags
SORT length(rows) DESC
```

---

## 自定义说明

### 修改文件夹路径

将 `FROM ""` 改为具体文件夹：

```dataview
-- 从 Projects 文件夹查询
FROM "Projects"

-- 从多个文件夹查询
FROM "Projects" OR "Archive"
```

### 修改标签

将 `#项目` 改为你的标签：

```dataview
-- 使用中文标签
FROM #项目

-- 使用英文标签
FROM #project
```

### 修改时间范围

```dataview
-- 最近 3 天
WHERE file.ctime >= date(today) - dur(3 days)

-- 最近 30 天
WHERE file.ctime >= date(today) - dur(30 days)

-- 本月
WHERE file.ctime >= date(today) - dur(30 days)
```

---

## 性能优化

### 减少查询数量

如果页面加载慢，减少查询数量或添加 `LIMIT`：

```dataview
LIMIT 10  -- 限制结果数量
```

### 精简查询范围

避免全库扫描，指定具体文件夹：

```dataview
FROM "Projects"  -- 而不是 FROM ""
```

### 使用缓存

Dataview 会自动缓存，但修改 frontmatter 后可能需要刷新页面。

---

## 更多示例

查看 [[queries]] 获取更多查询片段。
