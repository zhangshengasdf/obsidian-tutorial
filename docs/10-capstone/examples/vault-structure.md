# 完整 Vault 目录结构

> 采用 **PARA + MOC 混合结构**：PARA 管理内容生命周期，MOC 管理知识网络。

## 目录树

```
my-vault/                        # Vault 根目录
├── .obsidian/                   # Obsidian 配置（自动生成）
│   ├── plugins/                 # 插件目录
│   │   ├── dataview/            # Dataview 插件
│   │   ├── templater-obsidian/  # Templater 插件
│   │   ├── obsidian-git/        # Git 插件
│   │   └── ...
│   ├── app.json                 # 应用配置
│   ├── hotkeys.json             # 快捷键配置
│   └── workspace.json           # 工作区配置
│
├── inbox/                       # 📥 收件箱（PARA: 快速捕获）
│   ├── 2024-01-15-idea-xxx.md   # 快速记录
│   ├── 2024-01-15-meeting-xxx.md # 会议记录
│   └── ...                      # 待整理的笔记
│
├── projects/                    # 🎯 项目（PARA: 进行中的项目）
│   ├── prj-obsidian-tutorial/   # 项目目录
│   │   ├── _project.md          # 项目 MOC
│   │   ├── requirements.md      # 需求文档
│   │   └── ...
│   ├── prj-blog-site/           # 另一个项目
│   └── ...
│
├── areas/                       # 🔄 领域（PARA: 长期关注）
│   ├── area-programming/        # 编程领域
│   │   ├── _area.md             # 领域 MOC
│   │   ├── python-decorators.md # 技术笔记
│   │   └── ...
│   ├── area-reading/            # 阅读领域
│   │   ├── _area.md             # 领域 MOC
│   │   ├── book-atomic-habits.md # 读书笔记
│   │   └── ...
│   ├── area-health/             # 健康领域
│   └── area-finance/            # 财务领域
│
├── resources/                   # 📚 资源（PARA: 参考资料）
│   ├── res-tools/               # 工具资源
│   │   ├── obsidian-plugins.md  # 插件推荐
│   │   └── ...
│   ├── res-recipes/             # 食谱资源
│   ├── res-references/          # 参考资料
│   └── res-templates/           # 模板资源
│
├── archive/                     # 🗄️ 归档（PARA: 已完成/不活跃）
│   ├── prj-old-project/         # 已完成的项目
│   └── ...
│
├── moc/                         # 🗺️ Map of Content
│   ├── moc-index.md             # 主索引
│   ├── moc-programming.md       # 编程 MOC
│   ├── moc-reading.md           # 阅读 MOC
│   ├── moc-learning.md          # 学习 MOC
│   ├── moc-projects.md          # 项目 MOC
│   └── moc-tools.md             # 工具 MOC
│
├── daily/                       # 📅 每日日记
│   ├── 2024-01-15.md            # 日记文件
│   ├── 2024-01-16.md
│   └── ...
│
├── templates/                   # 📋 模板文件
│   ├── tpl-daily.md             # 日记模板
│   ├── tpl-meeting.md           # 会议模板
│   ├── tpl-project.md           # 项目模板
│   ├── tpl-book.md              # 读书模板
│   ├── tpl-note.md              # 通用笔记模板
│   └── tpl-weekly.md            # 周回顾模板
│
├── dashboards/                  # 📊 Dataview 仪表盘
│   ├── dash-inbox.md            # 收件箱仪表盘
│   ├── dash-projects.md         # 项目仪表盘
│   ├── dash-reading.md          # 阅读仪表盘
│   ├── dash-review.md           # 待回顾仪表盘
│   └── dash-stats.md            # 统计仪表盘
│
├── attachments/                 # 📎 附件目录
│   └── images/                  # 图片目录
│
├── .gitignore                   # Git 忽略规则
├── .git/                        # Git 仓库
└── README.md                    # Vault 说明
```

## 目录说明

### PARA 结构

| 目录 | 用途 | 生命周期 |
|------|------|----------|
| `inbox/` | 快速捕获，待整理 | 短期（1-7天） |
| `projects/` | 进行中的项目 | 中期（项目周期） |
| `areas/` | 长期关注的领域 | 长期（持续） |
| `resources/` | 参考资料 | 长期（按需） |
| `archive/` | 已完成/归档 | 永久（只读） |

### 功能目录

| 目录 | 用途 |
|------|------|
| `moc/` | Map of Content 索引 |
| `daily/` | 每日日记 |
| `templates/` | 模板文件 |
| `dashboards/` | Dataview 仪表盘 |
| `attachments/` | 附件和图片 |

## 命名规范

### 文件命名

```
# 普通笔记
主题关键词.md
例: python-decorators.md, git-branching.md

# 项目笔记
prj-项目名/
例: prj-obsidian-tutorial/, prj-blog-site/

# 领域笔记
area-领域名/
例: area-programming/, area-reading/

# 资源笔记
res-资源类型/
例: res-tools/, res-recipes/

# MOC 文件
moc-主题.md
例: moc-programming.md, moc-reading.md

# 仪表盘
dash-功能.md
例: dash-inbox.md, dash-projects.md

# 模板
tpl-类型.md
例: tpl-daily.md, tpl-meeting.md

# 日记
YYYY-MM-DD.md
例: 2024-01-15.md
```

### 标签规范

```markdown
# 内容类型标签
#note          # 普通笔记
#project       # 项目相关
#meeting       # 会议记录
#book          # 读书笔记
#idea          # 想法灵感
#todo          # 待办事项

# 领域标签
#programming   # 编程
#reading       # 阅读
#learning      # 学习
#health        # 健康

# 状态标签
#status/active     # 进行中
#status/done       # 已完成
#status/archived   # 已归档
#status/waiting    # 等待中
```

## 文件头规范

每个笔记都应包含 YAML frontmatter：

```markdown
---
title: 笔记标题
type: note|project|meeting|book|idea
created: YYYY-MM-DD
updated: YYYY-MM-DD
tags: [tag1, tag2]
status: active|done|archived
---

# 笔记标题

内容...
```
