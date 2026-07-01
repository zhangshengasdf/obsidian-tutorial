#!/bin/bash
# ============================================
# obsidian-sync.sh — Obsidian 笔记库一键同步脚本
# 用途：自动 pull → add → commit → push
# 用法：./obsidian-sync.sh [vault_path]
# ============================================

set -euo pipefail

# ---- 配置 ----
VAULT_DIR="${1:-$HOME/obsidian-vault}"
LOG_FILE="${OBSIDIAN_SYNC_LOG:-/tmp/obsidian-sync.log}"
REMOTE="origin"
BRANCH="main"
MAX_RETRIES=3
RETRY_DELAY=5

# ---- 颜色输出 ----
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# ---- 辅助函数 ----

log() {
    local level="$1"
    shift
    local message="$*"
    local timestamp
    timestamp=$(date "+%Y-%m-%d %H:%M:%S")
    
    case "$level" in
        INFO)  color="$GREEN" ;;
        WARN)  color="$YELLOW" ;;
        ERROR) color="$RED" ;;
        *)     color="$NC" ;;
    esac
    
    echo -e "${color}[$timestamp] [$level]${NC} $message"
    echo "[$timestamp] [$level] $message" >> "$LOG_FILE"
}

check_git_installed() {
    if ! command -v git &> /dev/null; then
        log ERROR "Git 未安装。请先安装 Git。"
        exit 1
    fi
}

check_vault_exists() {
    if [ ! -d "$VAULT_DIR" ]; then
        log ERROR "Vault 目录不存在: $VAULT_DIR"
        exit 1
    fi
    
    if [ ! -d "$VAULT_DIR/.git" ]; then
        log ERROR "目录不是 Git 仓库: $VAULT_DIR"
        log INFO "请先运行: cd $VAULT_DIR && git init"
        exit 1
    fi
}

check_remote_configured() {
    if ! git -C "$VAULT_DIR" remote get-url "$REMOTE" &> /dev/null; then
        log ERROR "未配置远程仓库 $REMOTE"
        log INFO "请先运行: git remote add origin <your-repo-url>"
        exit 1
    fi
}

check_network() {
    if ! ping -c 1 -W 3 github.com &> /dev/null; then
        log WARN "网络连接异常，跳过同步"
        exit 0
    fi
}

# ---- 主要功能 ----

do_pull() {
    log INFO "⬇️  拉取远程更新..."
    
    local retries=0
    while [ $retries -lt $MAX_RETRIES ]; do
        if git -C "$VAULT_DIR" pull --rebase "$REMOTE" "$BRANCH" 2>> "$LOG_FILE"; then
            log INFO "拉取成功"
            return 0
        fi
        
        retries=$((retries + 1))
        if [ $retries -lt $MAX_RETRIES ]; then
            log WARN "拉取失败，${RETRY_DELAY}秒后重试 ($retries/$MAX_RETRIES)..."
            sleep $RETRY_DELAY
        fi
    done
    
    log ERROR "拉取失败，已重试 $MAX_RETRIES 次"
    return 1
}

do_commit() {
    log INFO "📦 检查改动..."
    
    # 添加所有改动
    git -C "$VAULT_DIR" add -A
    
    # 检查是否有改动
    if git -C "$VAULT_DIR" diff --cached --quiet; then
        log INFO "✅ 没有新改动，跳过提交"
        return 0
    fi
    
    # 统计改动
    local stats
    stats=$(git -C "$VAULT_DIR" diff --cached --stat | tail -1)
    log INFO "发现改动: $stats"
    
    # 生成提交消息
    local timestamp
    timestamp=$(date "+%Y-%m-%d %H:%M:%S")
    local commit_msg="sync: $timestamp"
    
    # 提交
    if git -C "$VAULT_DIR" commit -m "$commit_msg" 2>> "$LOG_FILE"; then
        log INFO "提交成功: $commit_msg"
        return 0
    else
        log ERROR "提交失败"
        return 1
    fi
}

do_push() {
    log INFO "⬆️  推送到远程..."
    
    local retries=0
    while [ $retries -lt $MAX_RETRIES ]; do
        if git -C "$VAULT_DIR" push "$REMOTE" "$BRANCH" 2>> "$LOG_FILE"; then
            log INFO "推送成功"
            return 0
        fi
        
        retries=$((retries + 1))
        if [ $retries -lt $MAX_RETRIES ]; then
            log WARN "推送失败，${RETRY_DELAY}秒后重试 ($retries/$MAX_RETRIES)..."
            sleep $RETRY_DELAY
        fi
    done
    
    log ERROR "推送失败，已重试 $MAX_RETRIES 次"
    return 1
}

do_status() {
    log INFO "📊 仓库状态:"
    git -C "$VAULT_DIR" status --short
    echo ""
    log INFO "📈 最近提交:"
    git -C "$VAULT_DIR" log --oneline -5
}

# ---- 主流程 ----

main() {
    echo ""
    echo "=========================================="
    echo "  Obsidian Vault 同步工具"
    echo "=========================================="
    echo ""
    
    # 检查环境
    check_git_installed
    check_vault_exists
    check_remote_configured
    
    # 切换到 vault 目录
    cd "$VAULT_DIR"
    
    # 检查网络
    check_network
    
    # 执行同步
    log INFO "开始同步: $VAULT_DIR"
    echo ""
    
    # 1. 拉取
    do_pull
    echo ""
    
    # 2. 提交
    do_commit
    echo ""
    
    # 3. 推送
    do_push
    echo ""
    
    # 4. 显示状态
    do_status
    
    echo ""
    log INFO "✅ 同步完成！"
    echo "=========================================="
}

# ---- 命令行参数 ----

case "${1:-}" in
    -h|--help)
        echo "用法: $0 [vault_path]"
        echo ""
        echo "参数:"
        echo "  vault_path  Obsidian vault 路径（默认: ~/obsidian-vault）"
        echo ""
        echo "环境变量:"
        echo "  OBSIDIAN_SYNC_LOG  日志文件路径（默认: /tmp/obsidian-sync.log）"
        echo ""
        echo "示例:"
        echo "  $0                          # 使用默认路径"
        echo "  $0 ~/my-vault               # 指定 vault 路径"
        echo "  OBSIDIAN_SYNC_LOG=./sync.log $0  # 自定义日志路径"
        exit 0
        ;;
    -s|--status)
        VAULT_DIR="${2:-$HOME/obsidian-vault}"
        check_vault_exists
        do_status
        exit 0
        ;;
esac

# 执行主流程
main
