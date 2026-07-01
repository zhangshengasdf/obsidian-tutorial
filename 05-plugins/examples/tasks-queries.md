# Tasks 插件常用查询

## 查询语法基础

### 基本结构

```markdown
```tasks
not done
due today
```
```

### 查询类型

1. **状态查询**：`not done`、`done`
2. **日期查询**：`due`、`scheduled`、`starts`
3. **优先级查询**：`priority is high/medium/low`
4. **标签查询**：`tag contains #tag`
5. **文件查询**：`filename includes xxx`

---

## 常用查询模板

### 1. 今日任务

```markdown
```tasks
not done
due today
```
```

### 2. 明日任务

```markdown
```tasks
not done
due tomorrow
```
```

### 3. 本周任务

```markdown
```tasks
not done
due after today
due before {{date+7d}}
```
```

### 4. 本月任务

```markdown
```tasks
not done
due after today
due before {{date+30d}}
```
```

### 5. 已完成任务

```markdown
```tasks
done
done after {{date-7d}}
```
```

### 6. 高优先级任务

```markdown
```tasks
not done
priority is high
```
```

### 7. 特定标签任务

```markdown
```tasks
not done
tag contains #work
```
```

### 8. 特定文件夹任务

```markdown
```tasks
not done
path includes 项目
```
```

### 9. 无截止日期任务

```markdown
```tasks
not done
no due date
```
```

### 10. 重复任务

```markdown
```tasks
not done
is recurring
```
```

---

## 高级查询

### 1. 组合查询

```markdown
```tasks
not done
due before tomorrow
priority is high
tag contains #urgent
```
```

### 2. 排序查询

```markdown
```tasks
not done
due before {{date+7d}}
sort by priority
sort by due
```
```

### 3. 分组查询

```markdown
```tasks
not done
due before {{date+7d}}
group by due
```
```

### 4. 限制数量

```markdown
```tasks
not done
due before {{date+7d}}
limit 10
```
```

### 5. 自定义标题

```markdown
```tasks
not done
due today
heading includes 今日
```
```

---

## 日期表达式

### 相对日期

- `today`：今天
- `tomorrow`：明天
- `yesterday`：昨天
- `next week`：下周
- `next month`：下月
- `last week`：上周
- `last month`：上月

### 日期计算

- `{{date}}`：当前日期
- `{{date+7d}}`：7 天后
- `{{date-7d}}`：7 天前
- `{{date+1w}}`：1 周后
- `{{date-1w}}`：1 周前
- `{{date+1m}}`：1 月后
- `{{date-1m}}`：1 月前

### 具体日期

- `2024-12-31`：具体日期
- `2024-12`：整月
- `2024`：整年

---

## 任务状态

### 状态符号

- `- [ ]`：待办任务
- `- [x]`：已完成任务
- `- [/]`：进行中任务
- `- [-]`：已取消任务

### 状态查询

```markdown
```tasks
not done
```

```markdown
```tasks
done
```

```markdown
```tasks
status includes /
```

```markdown
```tasks
status includes -
```
```

---

## 优先级查询

### 优先级符号

- `🔺`：最高优先级
- `🔼`：高优先级
- `🔽`：中优先级
- `🔹`：低优先级
- （无符号）：普通优先级

### 优先级查询

```markdown
```tasks
priority is highest
```

```markdown
```tasks
priority is high
```

```markdown
```tasks
priority is medium
```

```markdown
```tasks
priority is low
```

```markdown
```tasks
priority is lowest
```

---

## 标签查询

### 基本标签

```markdown
```tasks
tag contains #work
```

```markdown
```tasks
tag contains #personal
```

```markdown
```tasks
tag contains #urgent
```
```

### 多标签查询

```markdown
```tasks
tag includes #work
tag includes #project
```
```

### 排除标签

```markdown
```tasks
not done
tag does not include #archive
```
```

---

## 文件路径查询

### 路径包含

```markdown
```tasks
path includes 项目
```

```markdown
```tasks
path includes 日记
```
```

### 文件名包含

```markdown
```tasks
filename includes 2024
```

```markdown
```tasks
filename includes 周报
```
```

### 路径排除

```markdown
```tasks
not done
path does not include 模板
```
```

---

## 实战查询示例

### 1. 项目任务看板

```markdown
# 项目任务看板

## 待办
```tasks
not done
tag contains #project
no due date
sort by priority
```

## 进行中
```tasks
not done
tag contains #project
due after yesterday
due before tomorrow
```

## 已完成
```tasks
done
tag contains #project
done after {{date-7d}}
```
```

### 2. 周报任务汇总

```markdown
# 周报 - 2024-W48

## 本周完成
```tasks
done
done after {{date-7d}}
done before {{date+1d}}
```

## 下周计划
```tasks
not done
due after {{date+1d}}
due before {{date+8d}}
```

## 待处理
```tasks
not done
no due date
tag contains #work
```
```

### 3. 每日任务回顾

```markdown
# 每日回顾 - {{date}}

## 今日任务
```tasks
due today
not done
```

## 今日完成
```tasks
done
done today
```

## 明日计划
```tasks
due tomorrow
not done
```
```

### 4. 特定项目任务

```markdown
# 项目A 任务

## 待办
```tasks
not done
path includes 项目A
sort by priority
```

## 已完成
```tasks
done
path includes 项目A
done after {{date-30d}}
```

## 高优先级
```tasks
not done
path includes 项目A
priority is high
```
```

### 5. 标签分类任务

```markdown
# 任务分类

## 工作任务
```tasks
not done
tag contains #work
sort by due
```

## 个人任务
```tasks
not done
tag contains #personal
sort by due
```

## 学习任务
```tasks
not done
tag contains #learning
sort by due
```

## 健康任务
```tasks
not done
tag contains #health
sort by due
```
```

### 6. 时间线视图

```markdown
# 时间线

## 今日
```tasks
due today
not done
```

## 明日
```tasks
due tomorrow
not done
```

## 本周
```tasks
due after tomorrow
due before {{date+7d}}
not done
```

## 下周
```tasks
due after {{date+7d}}
due before {{date+14d}}
not done
```

## 更远
```tasks
due after {{date+14d}}
not done
```
```

---

## 常用快捷查询

### 快速查看

```markdown
```tasks
not done
due before {{date+1d}}
```
```

### 快速统计

```markdown
```tasks
done
done after {{date-30d}}
```
```

### 快速筛选

```markdown
```tasks
not done
priority is high
due before {{date+7d}}
```
```

---

## 查询优化技巧

### 1. 使用限制

```markdown
```tasks
not done
limit 20
```
```

### 2. 使用排序

```markdown
```tasks
not done
sort by priority
sort by due
```
```

### 3. 使用分组

```markdown
```tasks
not done
group by due
```
```

### 4. 使用标题

```markdown
```tasks
not done
heading includes 今日
```
```

---

## 常见问题

### 查询不显示结果

- 检查任务语法是否正确
- 确认任务状态是否匹配
- 检查日期格式是否正确
- 验证标签拼写

### 查询显示过多结果

- 添加更多筛选条件
- 使用 `limit` 限制数量
- 使用 `sort` 排序结果
- 使用 `group` 分组显示

### 查询性能问题

- 减少查询范围
- 使用具体路径
- 避免过于复杂的查询
- 定期清理已完成任务

---

> **提示**：Tasks 查询语法灵活多变，根据实际需求组合使用。
