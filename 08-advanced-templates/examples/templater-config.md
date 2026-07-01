# Templater 完整配置指南

> 本文件包含 Templater 插件的完整配置说明和最佳实践。

## 安装步骤

### 1. 安装插件

```
Obsidian → 设置 → 第三方插件 → 关闭安全模式
→ 浏览社区插件 → 搜索 "Templater" → 安装 → 启用
```

### 2. 基础配置

设置 → Templater：

```yaml
模板文件夹位置: templates/
自动跳转到文件夹: 关闭
触发 Templater 语法: 打开
文件夹模板: 关闭（除非你需要）
```

### 3. 文件夹模板（可选）

如果你打开"文件夹模板"，可以为每个文件夹指定默认模板：

```
daily/    → templates/daily.md
projects/ → templates/project.md
books/    → templates/book.md
```

## 语法参考

### 输出语法

```
<% tp.date.now("YYYY-MM-DD") %>
<% tp.file.title %>
<% tp.system.prompt("输入标题") %>
```

### 执行语法

```
<%*
let x = 10;
let y = 20;
%>
```

### 混合语法

```
<% x + y %>
<% tp.date.now("dddd") === "Monday" ? "周一" : "其他" %>
```

## 函数列表

### tp.date 日期函数

```javascript
// 当前日期
tp.date.now("YYYY-MM-DD")
tp.date.now("YYYY年MM月DD日 dddd")

// 昨天/明天
tp.date.yesterday("YYYY-MM-DD")
tp.date.tomorrow("YYYY-MM-DD")

// 指定星期几
tp.date.weekday("YYYY-MM-DD", 0)  // 周日
tp.date.weekday("YYYY-MM-DD", 1)  // 周一
tp.date.weekday("YYYY-MM-DD", 6)  // 周六

// 偏移天数
tp.date.now("YYYY-MM-DD", 7)      // 7天后
tp.date.now("YYYY-MM-DD", -7)     // 7天前
```

### tp.file 文件函数

```javascript
// 文件信息
tp.file.title                    // 文件名
tp.file.folder()                 // 所在文件夹
tp.file.path()                   // 完整路径
tp.file.creation_date("YYYY-MM-DD")  // 创建日期

// 光标位置
tp.file.cursor(1)                // 创建后光标跳到此处

// 嵌套模板
tp.file.include("templates/parts/header.md")
```

### tp.system 系统函数

```javascript
// 弹窗输入
tp.system.prompt("提示文字")
tp.system.prompt("提示文字", "默认值")

// 弹窗选择
tp.system.suggester(
  ["显示1", "显示2", "显示3"],  // 显示给用户的选项
  ["值1", "值2", "值3"]         // 实际插入的值
)
```

### tp.user 自定义函数

```javascript
// 调用 templates/user_functions/ 下的函数
tp.user.greeting()
tp.user.random_quote()
tp.user.days_until("2026-12-31")
```

## 最佳实践

### 1. 模板文件夹分离

```
_templates/     ← 核心模板插件使用
templates/      ← Templater 使用
```

### 2. 自定义函数组织

```
templates/
├── user_functions/
│   ├── greeting.js
│   ├── random_quote.js
│   └── date_calc.js
├── parts/           ← 可复用的模板片段
│   ├── frontmatter.md
│   ├── header.md
│   └── footer.md
├── daily.md
└── book.md
```

### 3. 光标定位

在模板末尾加 `tp.file.cursor(1)`，创建后光标自动跳到那里：

```markdown
# <% tp.file.title %>

内容...

<% tp.file.cursor(1) %>
```

### 4. 错误处理

```markdown
<%*
try {
  let val = tp.system.prompt("输入");
  if (!val) val = "默认值";
%>
值: <% val %>
<%* } catch (e) { %>
用户取消了输入
<%* } %>
```

## 常见问题

### Q: 模板没渲染怎么办？

A: 检查设置 → Templater → 触发 Templater 语法是否打开。

### Q: 自定义函数不生效？

A: 
1. 确保文件在 `templates/user_functions/` 目录
2. 确保有 `module.exports = 函数名;`
3. 重启 Obsidian

### Q: 弹窗没有出现？

A: 确保用的是 `<% tp.system.prompt() %>` 而不是 `<%* %>`

### Q: 模板和核心模板冲突？

A: 把两个插件的模板文件夹分开设置。
