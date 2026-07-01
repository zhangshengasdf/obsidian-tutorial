# 精选插件清单

## 插件推荐标准

### 评估维度

1. **功能性**：是否解决具体问题
2. **稳定性**：是否频繁更新维护
3. **兼容性**：是否与最新 Obsidian 版本兼容
4. **社区评价**：下载量和用户评分
5. **学习成本**：是否易于上手使用

### 评分标准

- ⭐⭐⭐⭐⭐：必备插件，强烈推荐
- ⭐⭐⭐⭐：优秀插件，值得安装
- ⭐⭐⭐：实用插件，按需安装
- ⭐⭐：一般插件，谨慎安装
- ⭐：不推荐，存在明显问题

---

## 一、核心基础类

### 1. Calendar（日历视图）

**简介**：在侧边栏显示日历，快速跳转日记

**功能特性**：
- 日历视图显示在侧边栏
- 点击日期创建或打开日记
- 显示每天的笔记数量
- 支持周记、月记视图
- 自定义起始星期
- 自定义日期格式

**配置要点**：
```
设置路径：Settings → Calendar
关键配置：
- Start week on: Monday
- Words per dot: 100
- Show week numbers: true
- Daily note folder: 日记/{{year}}/{{month}}
- Daily note format: YYYY-MM-DD
```

**使用技巧**：
- 右键日期：更多选项
- 拖拽笔记：移动到其他日期
- 点击月份：切换月份视图
- 显示笔记预览

**适用场景**：
- 每日日记用户
- 需要时间线视图
- 快速定位历史笔记

**评分**：⭐⭐⭐⭐⭐  
**下载量**：500,000+

---

### 2. Tasks（任务管理）

**简介**：强大的任务管理插件，支持截止日期、重复任务

**功能特性**：
- 任务语法：`- [ ] 任务内容`
- 截止日期：`📅 2024-12-31`
- 开始日期：`🛫 2024-12-01`
- 重复任务：`🔁 every week`
- 优先级：`🔺`、`🔼`、`🔽`、`🔹`
- 全局任务查询

**配置要点**：
```
设置路径：Settings → Tasks
关键配置：
- Set created date on new tasks: true
- Set done date on tasks: true
- Auto-suggest task dates: true
- Provide access to date picker: true
```

**查询语法**：
```markdown
```tasks
not done
due today
```

```tasks
done
done after 2024-01-01
```

```tasks
not done
tag contains #work
priority is high
```
```

**适用场景**：
- GTD 工作流
- 项目任务管理
- 待办事项追踪

**评分**：⭐⭐⭐⭐⭐  
**下载量**：400,000+

---

### 3. Templater（高级模板）

**简介**：高级模板插件，支持动态内容和脚本

**功能特性**：
- 动态模板语法
- JavaScript 脚本支持
- 自动触发模板
- 文件夹模板绑定
- 系统命令集成
- 模板变量

**配置要点**：
```
设置路径：Settings → Templater
关键配置：
- Template folder location: 模板
- Trigger Templater on new file creation: true
- Enable system commands: true
- Enable JavaScript Modules: true
```

**常用语法**：
```markdown
<% tp.date.now("YYYY-MM-DD") %>
<% tp.file.title %>
<% tp.file.creation_date("YYYY-MM-DD") %>
<% tp.system.prompt("请输入标题") %>
```

**适用场景**：
- 复杂模板需求
- 自动化工作流
- 动态内容生成

**评分**：⭐⭐⭐⭐⭐  
**下载量**：350,000+

---

## 二、视觉增强类

### 4. Advanced Tables（高级表格）

**简介**：表格自动对齐、公式计算、排序筛选

**功能特性**：
- 表格自动对齐
- Tab 键跳转单元格
- 公式计算
- 排序和筛选
- CSV 导入导出
- 快捷键支持

**配置要点**：
```
设置路径：Settings → Advanced Tables
关键配置：
- Auto format on tab: true
- Padding: true
- Move to next row with Tab: true
- Show add column button: true
```

**公式示例**：
```markdown
| 项目 | 数量 | 单价 | 总价 |
|------|------|------|------|
| A | 10 | 5 | =B2*C2 |
| B | 20 | 3 | =B3*C3 |
| **合计** | | | =SUM(D2:D3) |
```

**适用场景**：
- 数据整理
- 资源清单
- 对比表格

**评分**：⭐⭐⭐⭐  
**下载量**：300,000+

---

### 5. Excalidraw（手绘图）

**简介**：手绘风格图表工具，支持嵌入笔记

**功能特性**：
- 手绘风格图表
- 思维导图
- 流程图
- 嵌入笔记链接
- 实时协作
- 多种导出格式

**配置要点**：
```
设置路径：Settings → Excalidraw
关键配置：
- Auto-save: true
- Default save format: .md
- Embed in note: true
- Export settings: PNG, SVG
```

**使用技巧**：
- 创建绘图：命令面板 → Excalidraw: Create new drawing
- 嵌入笔记：`![[drawing.excalidraw]]`
- 链接笔记：右键元素 → 添加链接
- 导出图片：菜单 → 导出

**适用场景**：
- 可视化笔记
- 头脑风暴
- 概念图解

**评分**：⭐⭐⭐⭐⭐  
**下载量**：250,000+

---

### 6. Mind Map（思维导图）

**简介**：大纲转思维导图，快速可视化结构

**功能特性**：
- 大纲转思维导图
- 多种布局样式
- 自定义主题
- 导出图片
- 实时预览

**配置要点**：
```
设置路径：Settings → Mind Map
关键配置：
- Default layout: right
- Color scheme: pastel
- Show depth: 3
- Auto resize: true
```

**使用方法**：
```markdown
```mindmap
# 根节点
## 分支1
### 子分支1.1
### 子分支1.2
## 分支2
### 子分支2.1
```
```

**适用场景**：
- 知识结构化
- 快速可视化大纲
- 演示展示

**评分**：⭐⭐⭐⭐  
**下载量**：200,000+

---

## 三、编辑增强类

### 7. Outliner（大纲编辑）

**简介**：类似 WorkFlowy 的大纲编辑体验

**功能特性**：
- 快捷键移动列表项
- 折叠/展开子列表
- 拖拽排序
- 缩进调整
- 全选子列表

**配置要点**：
```
设置路径：Settings → Outliner
关键配置：
- Stick cursor to content: true
- Enhance Tab key: true
- Enhance Enter key: true
- Enable drag and drop: true
```

**快捷键**：
- `Tab`：缩进
- `Shift+Tab`：减少缩进
- `Ctrl+Shift+↑`：上移
- `Ctrl+Shift+↓`：下移
- `Ctrl+Shift+←`：折叠
- `Ctrl+Shift+→`：展开

**适用场景**：
- 大纲式写作
- 列表管理
- 思路整理

**评分**：⭐⭐⭐⭐  
**下载量**：180,000+

---

### 8. Zoom（标题缩放）

**简介**：点击标题进入聚焦模式，只显示当前层级

**功能特性**：
- 点击标题进入聚焦模式
- 只显示当前标题下的内容
- 快捷键切换层级
- 类似 Workflowy/Logseq 体验
- 面包屑导航

**配置要点**：
```
设置路径：Settings → Zoom
关键配置：
- Heading level to zoom into: 2
- Show breadcrumbs: true
- Remember zoom level: true
```

**快捷键**：
- `Ctrl+.`：缩放到当前标题
- `Ctrl+,`：缩放到父级标题
- `Ctrl+/`：重置缩放

**适用场景**：
- 长文档编辑
- 专注写作
- 层级导航

**评分**：⭐⭐⭐⭐  
**下载量**：150,000+

---

### 9. Paste URL into Selection（链接包裹）

**简介**：复制 URL 后选中文本，粘贴自动创建链接

**功能特性**：
- 复制 URL 后选中文本
- 粘贴自动创建 Markdown 链接
- 快捷键操作
- 支持多种链接格式

**配置要点**：
```
设置路径：Settings → Paste URL into Selection
关键配置：
- Remove selection: false
- Use custom URL regex: false
```

**使用方法**：
1. 复制 URL 到剪贴板
2. 选中要链接的文本
3. 粘贴（Ctrl/Cmd + V）
4. 自动创建 `[选中文本](URL)` 格式

**适用场景**：
- 快速创建链接
- 收集参考资料
- 整理链接笔记

**评分**：⭐⭐⭐⭐  
**下载量**：120,000+

---

## 四、同步与备份类

### 10. Git（版本控制）

**简介**：Obsidian 内置 Git 集成，支持版本控制

**功能特性**：
- 自动提交
- 分支管理
- 冲突解决
- 远程仓库同步
- 历史查看

**配置要点**：
```
设置路径：Settings → Git
关键配置：
- Auto backup interval: 10 minutes
- Auto commit message: "vault backup: {{date}}"
- Pull updates on startup: true
- Push on backup: true
```

**使用方法**：
- 自动备份：每 10 分钟自动提交
- 手动操作：命令面板 → Git: ...
- 查看历史：Git: View history
- 解决冲突：Git: ...

**适用场景**：
- 多设备同步
- 版本历史
- 团队协作

**评分**：⭐⭐⭐⭐  
**下载量**：100,000+

---

### 11. Remotely Save（云同步）

**简介**：支持多种云存储的同步插件

**功能特性**：
- WebDAV 同步
- OneDrive 同步
- Dropbox 同步
- S3 兼容存储
- 端到端加密

**配置要点**：
```
设置路径：Settings → Remotely Save
关键配置：
- Choose cloud service: OneDrive/Dropbox/WebDAV
- Auth: 完成授权
- Sync schedule: every 5 minutes
- Encrypt: false (推荐)
```

**同步流程**：
1. 选择云服务
2. 完成授权
3. 配置同步频率
4. 开始同步

**适用场景**：
- 云同步
- 多设备访问
- 备份策略

**评分**：⭐⭐⭐⭐  
**下载量**：80,000+

---

## 五、检索增强类

### 12. Dataview（数据查询）

**简介**：强大的数据查询语言，动态生成内容

**功能特性**：
- 数据查询语言
- 动态表格
- 任务聚合
- 元数据提取
- JavaScript API

**配置要点**：
```
设置路径：Settings → Dataview
关键配置：
- Enable JavaScript Queries: true
- Enable Inline JavaScript Queries: true
- Enable Inline Queries: true
- Automatic Task Completion: true
```

**查询示例**：
```markdown
```dataview
TABLE file.ctime AS 创建时间
FROM "日记"
SORT file.ctime DESC
LIMIT 10
```

```dataview
TASK
FROM "项目"
WHERE !completed
GROUP BY file.link
```
```

**适用场景**：
- 数据驱动笔记
- 任务管理
- 知识库索引

**评分**：⭐⭐⭐⭐⭐  
**下载量**：450,000+

---

### 13. Omnisearch（全文搜索）

**简介**：强大的全文搜索插件，支持模糊匹配

**功能特性**：
- 全文搜索
- 模糊匹配
- 搜索建议
- PDF/图片 OCR
- 索引优化

**配置要点**：
```
设置路径：Settings → Omnisearch
关键配置：
- Index PDF content: true
- Index images with OCR: true
- Fuzzy match: true
- Show suggestions: true
```

**使用技巧**：
- 快捷键：`Ctrl/Cmd + Shift + O`
- 模糊搜索：输入关键词
- 筛选结果：使用 `tag:`、`path:` 前缀
- 查看预览：悬停结果

**适用场景**：
- 快速查找
- 模糊搜索
- 大型知识库

**评分**：⭐⭐⭐⭐  
**下载量**：160,000+

---

### 14. Smart Connections（AI 检索）

**简介**：AI 驱动的语义搜索和笔记推荐

**功能特性**：
- AI 语义搜索
- 相关笔记推荐
- 内容相似度分析
- 向量嵌入
- 本地 AI 模型

**配置要点**：
```
设置路径：Settings → Smart Connections
关键配置：
- API key: (可选，使用本地模型)
- Local model: true
- Embedding model: all-MiniLM-L6-v2
- Auto-suggest: true
```

**使用方法**：
- 打开侧边栏：Smart Connections 视图
- 查看相关笔记：自动推荐
- 语义搜索：输入问题而非关键词
- 链接笔记：一键创建关联

**适用场景**：
- 知识发现
- 关联笔记
- 智能推荐

**评分**：⭐⭐⭐⭐  
**下载量**：60,000+

---

## 六、其他推荐

### 15. Style Settings（样式设置）

**简介**：自定义主题样式，无需编写 CSS

**功能特性**：
- 图形化样式设置
- 颜色、字体、间距调整
- 实时预览
- 配置导入导出

**评分**：⭐⭐⭐⭐  
**下载量**：280,000+

---

### 16. Commander（命令面板）

**简介**：自定义命令和快捷键

**功能特性**：
- 添加命令到界面
- 自定义快捷键
- 命令分组
- 宏录制

**评分**：⭐⭐⭐⭐  
**下载量**：150,000+

---

### 17. Periodic Notes（周期笔记）

**简介**：支持周记、月记、季记、年记

**功能特性**：
- 周记、月记、季记、年记
- 与 Calendar 集成
- 自动创建
- 模板支持

**评分**：⭐⭐⭐⭐  
**下载量**：120,000+

---

### 18. Kanban（看板）

**简介**：看板视图，适合项目管理

**功能特性**：
- 看板视图
- 拖拽卡片
- 标签和日期
- 多看板支持

**评分**：⭐⭐⭐⭐  
**下载量**：180,000+

---

## 插件组合推荐

### 基础组合（5 个）

适合新手，覆盖基本需求：
1. Calendar
2. Tasks
3. Advanced Tables
4. Dataview
5. Omnisearch

### 进阶组合（8 个）

适合进阶用户，提升效率：
1. Calendar
2. Tasks
3. Templater
4. Advanced Tables
5. Excalidraw
6. Outliner
7. Dataview
8. Omnisearch

### 高级组合（12 个）

适合重度用户，全面覆盖：
1. Calendar
2. Tasks
3. Templater
4. Advanced Tables
5. Excalidraw
6. Mind Map
7. Outliner
8. Zoom
9. Git
10. Remotely Save
11. Dataview
12. Smart Connections

---

## 插件维护建议

### 定期检查

- 每月检查插件更新
- 卸载不使用的插件
- 备份插件配置

### 性能优化

- 只启用常用插件
- 禁用自动加载功能
- 定期清理缓存

### 安全考虑

- 只安装知名插件
- 检查插件权限
- 定期备份数据

---

> **提示**：插件选择因人而异，根据自己的需求选择合适的插件组合。
