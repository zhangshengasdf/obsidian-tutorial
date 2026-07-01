# 系统搭建完成检查清单

> 完成毕业项目后，用这个清单验证你的知识库系统是否搭建成功。

## Phase 1: 基础搭建 ✓

### Vault 结构

- [ ] `inbox/` 目录创建完成
- [ ] `projects/` 目录创建完成
- [ ] `areas/` 目录创建完成
- [ ] `resources/` 目录创建完成
- [ ] `archive/` 目录创建完成
- [ ] `moc/` 目录创建完成
- [ ] `daily/` 目录创建完成
- [ ] `templates/` 目录创建完成
- [ ] `dashboards/` 目录创建完成
- [ ] `attachments/images/` 目录创建完成

### 模板文件

- [ ] `templates/tpl-daily.md` 创建完成
- [ ] `templates/tpl-meeting.md` 创建完成
- [ ] `templates/tpl-project.md` 创建完成
- [ ] `templates/tpl-book.md` 创建完成
- [ ] `templates/tpl-note.md` 创建完成

### MOC 文件

- [ ] `moc/moc-index.md` 创建完成
- [ ] `moc/moc-programming.md` 创建完成
- [ ] `moc/moc-reading.md` 创建完成
- [ ] `moc/moc-learning.md` 创建完成
- [ ] `moc/moc-projects.md` 创建完成

### 验证

- [ ] Obsidian 可以正常打开 Vault
- [ ] 目录结构显示正确
- [ ] 模板文件可以正常使用

---

## Phase 2: 工作流配置 ✓

### Templater 插件

- [ ] Templater 插件安装完成
- [ ] Template folder location 设置为 `templates`
- [ ] Trigger on new file creation 已启用
- [ ] 测试: 新建笔记时模板自动应用

### Telekasten 插件

- [ ] Telekasten 插件安装完成
- [ ] Root directory 设置为 `/`
- [ ] Daily note directory 设置为 `daily`
- [ ] Template directory 设置为 `templates`
- [ ] 测试: Ctrl+N 可以快速创建笔记
- [ ] 测试: Ctrl+D 可以打开今日日记

### Dataview 插件

- [ ] Dataview 插件安装完成
- [ ] Enable JavaScript Queries 已启用
- [ ] 测试: DQL 查询返回结果

### 仪表盘文件

- [ ] `dashboards/dash-inbox.md` 创建完成
- [ ] `dashboards/dash-projects.md` 创建完成
- [ ] `dashboards/dash-reading.md` 创建完成
- [ ] `dashboards/dash-review.md` 创建完成
- [ ] 测试: 仪表盘显示正确数据

### 精选插件

- [ ] Calendar 插件安装完成
- [ ] Periodic Notes 插件安装完成
- [ ] Tag Wrangler 插件安装完成（推荐）
- [ ] Obsidian Git 插件安装完成

### 验证

- [ ] 新建笔记时模板自动应用
- [ ] 快速创建笔记功能正常
- [ ] 仪表盘显示正确数据
- [ ] 所有插件工作正常

---

## Phase 3: 工具集成 ✓

### LazyVim + obsidian.nvim

- [ ] obsidian.nvim 插件安装完成
- [ ] workspaces 配置正确
- [ ] daily_notes 配置正确
- [ ] templates 配置正确
- [ ] 测试: `<leader>on` 可以新建笔记
- [ ] 测试: `<leader>od` 可以打开今日日记
- [ ] 测试: `<leader>os` 可以搜索笔记
- [ ] 测试: `<leader>of` 可以快速切换文件
- [ ] 测试: `<leader>ob` 可以查看回链
- [ ] 测试: `<leader>ot` 可以搜索标签
- [ ] 测试: `<leader>og` 可以 Git 同步

### Git 同步

- [ ] Git 仓库初始化完成 (`git init`)
- [ ] `.gitignore` 文件创建完成
- [ ] `.gitignore` 包含正确的忽略规则
- [ ] 首次提交完成
- [ ] 远程仓库创建完成（GitHub/GitLab）
- [ ] 远程仓库配置完成 (`git remote add`)
- [ ] 首次推送成功 (`git push`)
- [ ] 自动同步脚本创建完成 (`sync-vault.sh`)
- [ ] 脚本添加执行权限 (`chmod +x`)
- [ ] crontab 定时任务设置完成
- [ ] 测试: 手动运行同步脚本成功
- [ ] 测试: 定时任务自动执行

### 验证

- [ ] LazyVim 中所有快捷键可用
- [ ] Git 同步正常工作
- [ ] 多设备同步测试通过
- [ ] 自动同步脚本运行正常

---

## Phase 4: AI 增强 ✓

### obsidian-rag

- [ ] obsidian-rag 安装完成 (`pip install obsidian-rag`)
- [ ] 版本验证 (`obsidian-rag --version`)
- [ ] Vault 索引创建完成 (`obsidian-rag index`)
- [ ] 索引文件生成 (`~/.obsidian-rag/index.db`)
- [ ] 测试: 基础查询返回结果
- [ ] 测试: 带上下文查询正常
- [ ] 测试: 限制结果数量正常

### LazyVim RAG 集成

- [ ] RAG 命令配置完成 (`:RagSearch`)
- [ ] 测试: `:RagSearch` 交互式查询
- [ ] 测试: `:RagSearch 查询内容` 直接查询
- [ ] 测试: 结果在浮动窗口显示

### 索引更新

- [ ] 手动更新索引成功 (`obsidian-rag index --update`)
- [ ] crontab 定时更新配置完成（每天凌晨3点）
- [ ] 测试: 定时更新正常执行

### 验证

- [ ] RAG 查询返回准确结果
- [ ] LazyVim 中 :RagSearch 命令可用
- [ ] 索引定时更新正常

---

## 系统集成测试

### 数据流测试

- [ ] **录入**: 快速创建笔记 → 存入 inbox
- [ ] **组织**: 移动笔记到对应目录 → 添加双链
- [ ] **查询**: 仪表盘显示正确数据
- [ ] **同步**: Git 推送成功 → 多设备同步
- [ ] **AI**: RAG 查询返回相关结果

### 日常工作流测试

- [ ] **早上**: 打开日记 → 填写目标 → 查看待办
- [ ] **上午**: 快速捕获想法 → 会议记录 → 技术笔记
- [ ] **中午**: 阅读笔记 → 更新进度
- [ ] **下午**: 项目笔记 → 代码片段
- [ ] **晚上**: 填写回顾 → 整理 inbox → Git 同步

### 多设备测试

- [ ] 设备 A: 创建笔记 → Git 推送
- [ ] 设备 B: Git 拉取 → 笔记可见
- [ ] 设备 B: 修改笔记 → Git 推送
- [ ] 设备 A: Git 拉取 → 修改可见

---

## 常见问题排查

### 模板不自动应用

```
检查:
1. Settings → Templater → Template folder location: templates
2. Settings → Templater → Trigger on new file creation: ✅
3. 模板文件路径正确
4. 模板文件格式正确（YAML frontmatter）
```

### Dataview 查询无结果

```
检查:
1. Dataview 插件已安装并启用
2. 查询语法正确
3. 笔记有正确的 frontmatter
4. 文件路径正确
```

### Git 同步失败

```
检查:
1. SSH 密钥配置正确
2. 远程仓库地址正确
3. 网络连接正常
4. 权限足够
```

### RAG 查询不准确

```
检查:
1. 索引是最新的
2. 笔记格式规范
3. 查询词准确
4. 索引包含目标笔记
```

---

## 完成确认

当所有检查项都打勾后，恭喜你！你的个人知识库系统已经搭建完成。

**下一步**:
1. 开始日常使用
2. 形成习惯
3. 持续优化
4. 享受知识积累的乐趣

---

> **记住**: 知识库不是工具，是习惯。系统再好，不写笔记等于零。
> 
> 从今天开始，每天记录一点点。一年后，你会惊讶于自己的知识积累。
