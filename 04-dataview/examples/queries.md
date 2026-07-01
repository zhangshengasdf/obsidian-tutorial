# Dataview 实用查询片段库

> 10 个常用 Dataview 查询，复制即用

---

## 1. 最近修改的笔记

```dataview
TABLE file.mtime AS "最后修改"
FROM ""
SORT file.mtime DESC
LIMIT 15
```

## 2. 未完成任务

```dataview
TASK
WHERE !completed
GROUP BY file.link
```

## 3. 已完成任务

```dataview
TASK
WHERE completed
GROUP BY file.link
```

## 4. 按标签统计笔记数量

```dataview
TABLE length(rows) AS "数量"
FROM ""
WHERE length(file.tags) > 0
GROUP BY file.tags
SORT length(rows) DESC
```

## 5. 最近创建的日记

```dataview
TABLE date AS "日期", weather AS "天气", mood AS "心情"
FROM "日记"
WHERE date != null
SORT date DESC
LIMIT 7
```

## 6. 项目进度追踪

```dataview
TABLE status AS "状态", progress AS "进度", deadline AS "截止"
FROM #项目
WHERE status != "归档"
SORT deadline ASC
```

## 7. 孤立笔记（无链接）

```dataview
LIST
FROM ""
WHERE length(file.inlinks) = 0 AND length(file.outlinks) = 0
```

## 8. 大文件列表

```dataview
TABLE file.size AS "大小"
FROM ""
SORT file.size DESC
LIMIT 10
```

## 9. 按作者分组

```dataview
TABLE rows.file.link AS "笔记"
FROM ""
WHERE author != null
GROUP BY author
```

## 10. 本周修改的项目

```dataview
TABLE file.mtime AS "最后修改", status AS "状态"
FROM #项目
WHERE file.mtime >= date(today) - dur(7 days)
SORT file.mtime DESC
```

---

## 使用方法

1. 复制查询代码
2. 粘贴到 Obsidian 笔记中
3. 用 ` ```dataview ` 包裹（或直接粘贴为代码块）
4. 切换到阅读模式查看结果

## 自定义提示

- 修改 `FROM` 改变查询范围
- 修改 `WHERE` 改变过滤条件
- 修改 `LIMIT` 改变结果数量
- 修改 `SORT` 改变排序方式
