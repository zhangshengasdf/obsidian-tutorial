#!/usr/bin/env python3
"""
generate_embeddings.py — Obsidian Vault RAG 索引器
遍历 vault 中的 .md 文件，chunking 后生成 embedding，存入 ChromaDB。

用法:
    python generate_embeddings.py /path/to/vault
    python generate_embeddings.py /path/to/vault --model bge-small-zh-v1.5
    python generate_embeddings.py /path/to/vault --incremental  # 增量更新
"""

import argparse
import hashlib
import json
import os
import re
import sys
import time
from pathlib import Path
from typing import Optional

import chromadb
from sentence_transformers import SentenceTransformer
from rich.console import Console
from rich.progress import Progress, SpinnerColumn, TextColumn, BarColumn, TaskProgressColumn

console = Console()

# ──────────────────────────────────────────────
# 配置
# ──────────────────────────────────────────────

DEFAULT_MODEL = "all-MiniLM-L6-v2"  # 英文优先，384维，速度快
# 中文笔记推荐: "BAAI/bge-small-zh-v1.5"  # 512维，中文优化
# 多语言推荐: "paraphrase-multilingual-MiniLM-L12-v2"  # 384维

CHUNK_SIZE = 500        # 每个 chunk 的目标字符数
CHUNK_OVERLAP = 50      # chunk 之间的重叠字符数
COLLECTION_NAME = "obsidian_notes"
CHROMA_DIR = ".rag_chromadb"  # ChromaDB 持久化目录（vault 根目录下）

# 忽略的目录和文件
IGNORE_DIRS = {".obsidian", ".git", ".trash", "node_modules", ".rag_chromadb"}
IGNORE_FILES = {".DS_Store", "Thumbs.db"}


def get_vault_hash(vault_path: Path) -> str:
    """生成 vault 路径的短哈希，用于区分不同 vault 的索引"""
    return hashlib.md5(str(vault_path.resolve()).encode()).hexdigest()[:8]


def should_ignore(path: Path, vault_root: Path) -> bool:
    """判断是否应忽略该文件/目录"""
    rel = path.relative_to(vault_root)
    parts = rel.parts
    for part in parts:
        if part in IGNORE_DIRS:
            return True
        if part.startswith("."):
            return True
    if path.name in IGNORE_FILES:
        return True
    return True if not path.suffix == ".md" else False


def clean_markdown(text: str) -> str:
    """清理 Markdown，保留语义内容"""
    # 移除 YAML frontmatter
    text = re.sub(r"^---\n.*?\n---\n", "", text, flags=re.DOTALL)
    # 移除 Obsidian wiki links: [[note|alias]] → alias
    text = re.sub(r"\[\[([^|\]]+)\|([^\]]+)\]\]", r"\2", text)
    # 移除 Obsidian wiki links: [[note]] → note
    text = re.sub(r"\[\[([^\]]+)\]\]", r"\1", text)
    # 移除 Markdown 图片
    text = re.sub(r"!\[.*?\]\(.*?\)", "", text)
    # 移除 HTML 标签
    text = re.sub(r"<[^>]+>", "", text)
    # 移除代码块（保留内容标记）
    text = re.sub(r"```[\s\S]*?```", "[代码块]", text)
    # 移除行内代码
    text = re.sub(r"`([^`]+)`", r"\1", text)
    # 移除标题标记但保留文字
    text = re.sub(r"^#{1,6}\s+", "", text, flags=re.MULTILINE)
    # 移除加粗/斜体标记
    text = re.sub(r"\*{1,3}([^*]+)\*{1,3}", r"\1", text)
    text = re.sub(r"_{1,3}([^_]+)_{1,3}", r"\1", text)
    # 移除多余空行
    text = re.sub(r"\n{3,}", "\n\n", text)
    return text.strip()


def chunk_text(text: str, chunk_size: int = CHUNK_SIZE, overlap: int = CHUNK_OVERLAP) -> list[str]:
    """
    将文本分割成 chunks。
    优先按段落分割，段落过长时按句子分割。
    """
    if len(text) <= chunk_size:
        return [text] if text.strip() else []

    chunks = []
    # 先按段落分割
    paragraphs = text.split("\n\n")
    current_chunk = ""

    for para in paragraphs:
        para = para.strip()
        if not para:
            continue

        # 如果当前 chunk + 新段落不超过限制，合并
        if len(current_chunk) + len(para) + 2 <= chunk_size:
            current_chunk = current_chunk + "\n\n" + para if current_chunk else para
        else:
            # 保存当前 chunk
            if current_chunk:
                chunks.append(current_chunk.strip())
            # 如果单个段落超过限制，按句子分割
            if len(para) > chunk_size:
                sentences = re.split(r"(?<=[。！？.!?])\s*", para)
                sub_chunk = ""
                for sent in sentences:
                    if len(sub_chunk) + len(sent) + 1 <= chunk_size:
                        sub_chunk = sub_chunk + " " + sent if sub_chunk else sent
                    else:
                        if sub_chunk:
                            chunks.append(sub_chunk.strip())
                        sub_chunk = sent
                if sub_chunk:
                    current_chunk = sub_chunk
                else:
                    current_chunk = ""
            else:
                current_chunk = para

    if current_chunk.strip():
        chunks.append(current_chunk.strip())

    # 添加重叠（从上一个 chunk 取尾部）
    if overlap > 0 and len(chunks) > 1:
        overlapped = [chunks[0]]
        for i in range(1, len(chunks)):
            prev_tail = chunks[i - 1][-overlap:]
            overlapped.append(prev_tail + " " + chunks[i])
        chunks = overlapped

    return chunks


def scan_vault(vault_path: Path) -> list[dict]:
    """扫描 vault 中所有 .md 文件，返回文件列表及元数据"""
    files = []
    for root, dirs, filenames in os.walk(vault_path):
        # 过滤忽略的目录
        dirs[:] = [d for d in dirs if d not in IGNORE_DIRS and not d.startswith(".")]
        for fname in filenames:
            if not fname.endswith(".md"):
                continue
            fpath = Path(root) / fname
            if should_ignore(fpath, vault_path):
                continue
            stat = fpath.stat()
            rel_path = fpath.relative_to(vault_path)
            files.append({
                "path": str(fpath),
                "rel_path": str(rel_path),
                "name": fname,
                "size": stat.st_size,
                "mtime": stat.st_mtime,
            })
    return files


def load_index_state(vault_path: Path) -> dict:
    """加载上次索引状态（用于增量更新）"""
    state_file = vault_path / CHROMA_DIR / "index_state.json"
    if state_file.exists():
        with open(state_file, "r", encoding="utf-8") as f:
            return json.load(f)
    return {"files": {}}


def save_index_state(vault_path: Path, state: dict):
    """保存索引状态"""
    state_file = vault_path / CHROMA_DIR / "index_state.json"
    state_file.parent.mkdir(parents=True, exist_ok=True)
    with open(state_file, "w", encoding="utf-8") as f:
        json.dump(state, f, ensure_ascii=False, indent=2)


def main():
    parser = argparse.ArgumentParser(description="为 Obsidian Vault 生成 RAG 索引")
    parser.add_argument("vault", help="Obsidian Vault 路径")
    parser.add_argument("--model", default=DEFAULT_MODEL, help=f"Embedding 模型 (默认: {DEFAULT_MODEL})")
    parser.add_argument("--chunk-size", type=int, default=CHUNK_SIZE, help=f"Chunk 大小 (默认: {CHUNK_SIZE})")
    parser.add_argument("--incremental", action="store_true", help="增量更新（只处理变更文件）")
    parser.add_argument("--batch-size", type=int, default=64, help="Embedding 批处理大小")
    parser.add_argument("--reset", action="store_true", help="清空索引重新构建")
    args = parser.parse_args()

    vault_path = Path(args.vault).resolve()
    if not vault_path.is_dir():
        console.print(f"[red]错误: {vault_path} 不是有效目录[/red]")
        sys.exit(1)

    console.print(f"\n[bold cyan]📚 Obsidian RAG 索引器[/bold cyan]")
    console.print(f"  Vault:    {vault_path}")
    console.print(f"  模型:     {args.model}")
    console.print(f"  Chunk:    {args.chunk_size} 字符")
    console.print(f"  模式:     {'增量' if args.incremental else '全量'}\n")

    # ── 1. 加载 Embedding 模型 ──
    console.print("[yellow]⏳ 加载 Embedding 模型...[/yellow]")
    try:
        model = SentenceTransformer(args.model)
    except Exception as e:
        console.print(f"[red]模型加载失败: {e}[/red]")
        console.print("[dim]提示: 首次运行需要下载模型，请确保网络通畅[/dim]")
        sys.exit(1)
    console.print(f"[green]✓ 模型加载完成 (维度: {model.get_sentence_embedding_dimension()})[/green]\n")

    # ── 2. 初始化 ChromaDB ──
    chroma_path = vault_path / CHROMA_DIR
    chroma_path.mkdir(parents=True, exist_ok=True)
    client = chromadb.PersistentClient(path=str(chroma_path))

    if args.reset:
        try:
            client.delete_collection(COLLECTION_NAME)
            console.print("[yellow]已清空旧索引[/yellow]")
        except Exception:
            pass

    collection = client.get_or_create_collection(
        name=COLLECTION_NAME,
        metadata={"hnsw:space": "cosine"},
    )

    # ── 3. 扫描文件 ──
    console.print("[yellow]⏳ 扫描 Vault 文件...[/yellow]")
    all_files = scan_vault(vault_path)
    console.print(f"[green]✓ 找到 {len(all_files)} 个 .md 文件[/green]\n")

    if not all_files:
        console.print("[yellow]没有找到 .md 文件，退出[/yellow]")
        return

    # ── 4. 增量判断 ──
    state = load_index_state(vault_path) if args.incremental else {"files": {}}
    files_to_process = []

    for f in all_files:
        rel = f["rel_path"]
        cached = state["files"].get(rel)
        if cached and cached["mtime"] == f["mtime"] and cached["size"] == f["size"]:
            continue  # 未变更，跳过
        files_to_process.append(f)

    if args.incremental and not files_to_process:
        console.print("[green]✓ 所有文件均未变更，无需更新索引[/green]")
        console.print(f"[dim]当前索引: {collection.count()} 个 chunks[/dim]")
        return

    console.print(f"[cyan]需处理: {len(files_to_process)} 个文件 ({'增量' if args.incremental else '全量'})[/cyan]\n")

    # ── 5. 处理文件 ──
    total_chunks = 0
    total_tokens = 0

    with Progress(
        SpinnerColumn(),
        TextColumn("[progress.description]{task.description}"),
        BarColumn(),
        TaskProgressColumn(),
        console=console,
    ) as progress:
        task = progress.add_task("索引中...", total=len(files_to_process))

        # 批量处理
        batch_ids = []
        batch_docs = []
        batch_embeddings = []
        batch_metadatas = []

        for f in files_to_process:
            rel = f["rel_path"]
            try:
                with open(f["path"], "r", encoding="utf-8") as fh:
                    raw = fh.read()
            except Exception as e:
                console.print(f"[dim red]跳过 {rel}: {e}[/dim red]")
                progress.advance(task)
                continue

            cleaned = clean_markdown(raw)
            if not cleaned:
                progress.advance(task)
                continue

            chunks = chunk_text(cleaned, args.chunk_size)
            if not chunks:
                progress.advance(task)
                continue

            # 先删除该文件的旧 chunks（增量模式）
            if args.incremental:
                try:
                    old_ids = [id_ for id_ in collection.get()["ids"]
                               if id_.startswith(f"md:{rel}:")]
                    if old_ids:
                        collection.delete(ids=old_ids)
                except Exception:
                    pass

            # 生成 chunk IDs 和 metadata
            for i, chunk in enumerate(chunks):
                chunk_id = f"md:{rel}:{i}"
                batch_ids.append(chunk_id)
                batch_docs.append(chunk)
                batch_metadatas.append({
                    "file": rel,
                    "name": f["name"],
                    "chunk_index": i,
                    "total_chunks": len(chunks),
                    "size": f["size"],
                })
                total_chunks += 1

            # 更新状态
            state["files"][rel] = {"mtime": f["mtime"], "size": f["size"]}

            # 批量 embedding
            if len(batch_docs) >= args.batch_size:
                embeddings = model.encode(batch_docs, show_progress_bar=False).tolist()
                batch_embeddings.extend(embeddings)

                # 写入 ChromaDB
                collection.upsert(
                    ids=batch_ids,
                    documents=batch_docs,
                    embeddings=batch_embeddings,
                    metadatas=batch_metadatas,
                )
                batch_ids, batch_docs, batch_embeddings, batch_metadatas = [], [], [], []

            progress.advance(task)

        # 处理剩余
        if batch_docs:
            embeddings = model.encode(batch_docs, show_progress_bar=False).tolist()
            batch_embeddings.extend(embeddings)
            collection.upsert(
                ids=batch_ids,
                documents=batch_docs,
                embeddings=batch_embeddings,
                metadatas=batch_metadatas,
            )

    # ── 6. 保存状态 ──
    save_index_state(vault_path, state)

    # ── 7. 输出统计 ──
    console.print(f"\n[bold green]✅ 索引完成！[/bold green]")
    console.print(f"  处理文件:  {len(files_to_process)}")
    console.print(f"  生成 Chunks: {total_chunks}")
    console.print(f"  索引总量:  {collection.count()} chunks")
    console.print(f"  索引路径:  {chroma_path}")
    console.print(f"\n[dim]下一步: python search.py {vault_path} '你的问题'[/dim]")


if __name__ == "__main__":
    main()
