# Git 冲突处理完全指南

## 什么是冲突

冲突发生在 Git 无法自动合并两个分支的改动时，通常是因为同一文件的同一位置被不同设备修改。

## 冲突场景

### 场景 1：同一笔记两端编辑

```
设备 A（Mac）：修改了 note.md 第 10 行
设备 B（手机）：也修改了 note.md 第 10 行
设备 A：push 成功
设备 B：push 失败 ← 冲突！
```

### 场景 2：删除 vs 修改

```
设备 A：删除了 note.md
设备 B：修改了 note.md
Git：不知道该保留删除还是修改 → 冲突
```

### 场景 3：重命名冲突

```
设备 A：将 note.md 重命名为 Note.md
设备 B：修改了 note.md
Git：无法确定是否是同一文件 → 冲突
```

## 冲突标志

当冲突发生时，Git 会在文件中插入冲突标志：

```markdown
<<<<<<< HEAD
这是设备 B 的内容（当前分支）
=======
这是设备 A 的内容（远程分支）
>>>>>>> main
```

**三个标志**：
- `<<<<<<< HEAD` — 冲突开始，当前分支的内容
- `=======` — 分隔符
- `>>>>>>> main` — 冲突结束，远程分支的内容

## 解决冲突的步骤

### 步骤 1：拉取时发现冲突

```bash
git pull origin main
# Auto-merging note.md
# CONFLICT (content): Merge conflict in note.md
# Automatic merge failed; fix conflicts and then commit the result.
```

### 步骤 2：查看冲突文件

```bash
git status
# On branch main
# You have unmerged paths.
#   (fix conflicts and run "git commit")
#
# Unmerged paths:
#   both modified:   note.md
```

### 步骤 3：编辑冲突文件

打开冲突文件，找到冲突标志：

```markdown
<<<<<<< HEAD
## 设备 B 的标题
这是设备 B 写的内容。
=======
## 设备 A 的标题
这是设备 A 写的内容。
>>>>>>> main
```

**解决方案**：

**方案 A：保留当前版本（设备 B）**
```markdown
## 设备 B 的标题
这是设备 B 写的内容。
```

**方案 B：保留远程版本（设备 A）**
```markdown
## 设备 A 的标题
这是设备 A 写的内容。
```

**方案 C：合并两部分**
```markdown
## 合并后的标题
这是设备 A 写的内容。
这是设备 B 写的内容。
```

**方案 D：完全重写**
```markdown
## 重新整理的标题
这是重新整理的内容，结合了两端的改动。
```

### 步骤 4：标记为已解决

```bash
git add note.md
```

### 步骤 5：完成合并提交

```bash
git commit -m "merge: 解决 note.md 冲突"
```

### 步骤 6：推送

```bash
git push origin main
```

## 使用工具解决冲突

### 方式 1：VS Code

VS Code 会自动识别冲突，并提供按钮：
- `Accept Current Change` — 保留当前版本
- `Accept Incoming Change` — 保留远程版本
- `Accept Both Changes` — 保留两者
- `Compare Changes` — 对比差异

### 方式 2：LazyVim（fugitive）

```vim
" 查看冲突
:Git status

" 打开冲突文件
" 使用 ]c 和 [c 跳转到下一个/上一个冲突
" 使用 dp（diffput）和 dg（diffget）选择版本

" 当前版本（ours）
:diffget ours

" 远程版本（theirs）
:diffget theirs

" 标记为已解决
:Git add %
```

### 方式 3：meld（图形化工具）

```bash
# 安装 meld
sudo apt install meld    # Linux
brew install meld        # macOS

# 打开冲突文件
meld note.md
```

### 方式 4：命令行快速解决

```bash
# 保留当前版本（ours）
git checkout --ours note.md
git add note.md
git commit -m "merge: 保留当前版本"

# 保留远程版本（theirs）
git checkout --theirs note.md
git add note.md
git commit -m "merge: 保留远程版本"

# 保留所有版本（两者都保留）
git checkout --ours note.md
git checkout --theirs note.md
git add note.md
git commit -m "merge: 保留所有版本"
```

## 冲突预防策略

### 策略 1：频繁同步

```bash
# 编辑前 always pull
git pull origin main

# 编辑后尽快 push
git add . && git commit -m "edit: note.md" && git push
```

### 策略 2：设备分工

```
Mac：编辑笔记 A、B、C
手机：编辑笔记 D、E、F
避免同一笔记两端编辑
```

### 策略 3：使用 rebase

```bash
# rebase 保持线性历史，减少合并冲突
git pull --rebase origin main
```

### 策略 4：Obsidian Git 自动同步

配置 Obsidian Git 插件：
- `Auto pull on startup`: ✅
- `Auto pull interval`: 5 分钟
- `Auto push after commit`: ✅

### 策略 5：文件锁定（高级）

对于重要文件，可以手动锁定：

```bash
# 在文件开头添加
<!-- LOCKED: 正在编辑，请勿修改 -->

# 编辑完成后删除
```

## 特殊冲突处理

### 二进制文件冲突

图片、PDF 等二进制文件无法自动合并：

```bash
# 查看冲突
git status

# 选择保留哪个版本
git checkout --ours image.png    # 保留当前版本
git checkout --theirs image.png  # 保留远程版本

# 标记为已解决
git add image.png
git commit -m "merge: 保留图片文件"
```

### 文件名大小写冲突

macOS/Windows 不区分大小写：

```bash
# 查看冲突
git status

# 重命名文件
git mv note.md Note.md.tmp
git mv Note.md.tmp Note.md

# 提交
git add .
git commit -m "fix: 统一文件名大小写"
```

### 删除 vs 修改冲突

```bash
# 查看冲突
git status

# 如果要保留修改
git checkout --theirs note.md
git add note.md
git commit -m "merge: 保留修改后的版本"

# 如果要保留删除
git rm note.md
git commit -m "merge: 确认删除 note.md"
```

## 完整冲突解决流程

```bash
# 1. 拉取时发现冲突
git pull origin main
# CONFLICT (content): Merge conflict in note.md

# 2. 查看冲突文件
git status

# 3. 编辑冲突文件
vim note.md
# 手动选择保留哪部分，删除冲突标志

# 4. 标记为已解决
git add note.md

# 5. 完成合并
git commit -m "merge: 解决 note.md 冲突"

# 6. 推送
git push origin main

# 7. 验证
git status
```

## 冲突日志

查看冲突历史：

```bash
# 查看所有合并提交
git log --merges

# 查看包含冲突的提交
git log --grep="CONFLICT"

# 查看某个文件的冲突历史
git log --all --diff-filter=U -- note.md
```

## 常见问题

### Q: 冲突后丢失了内容怎么办？

```bash
# 查看 reflog
git reflog

# 找到冲突前的提交
git checkout <commit-hash> -- note.md
```

### Q: 如何撤销合并？

```bash
# 撤销未提交的合并
git merge --abort

# 撤销已提交的合并
git revert -m 1 <merge-commit>
```

### Q: 如何避免冲突？

1. 频繁同步（pull + push）
2. 不同设备编辑不同笔记
3. 使用 Obsidian Git 自动同步
4. 大改动前先 pull

### Q: 冲突标志还在文件里怎么办？

```bash
# 搜索冲突标志
grep -r "<<<<<<" .

# 手动删除所有冲突标志
# 或使用 sed
sed -i '/<<<<<<</d; /=======/d; />>>>>>>/d' note.md
```
