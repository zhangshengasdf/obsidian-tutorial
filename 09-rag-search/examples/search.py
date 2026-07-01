#!/usr/bin/env python3
"""
search.py — Obsidian Vault 语义搜索
用自然语言查询你的笔记库，返回语义最相关的笔记片段。

用法:
    python search.py /path/to/vault "如何提高工作效率"
    python search.py /path/to/vault "焦虑怎么办" --top-k 10
    python search.py /path/to/vault "项目管理" --format json
"""

import argparse
import json
import sys
from pathlib import Path

import chromadb
from sentence_transformers import SentenceTransformer
from rich.console import Console
from rich.table import Table
from rich.panel import Panel
from rich.text import Text

console = Console()

# 与 generate_embeddings.py 保持一致
COLLECTION_NAME = "obsidian_notes"
CHROMA_DIR = ".rag_chromadb"
DEFAULT_MODEL = "all-MiniLM-L6-v2"


def search(
    vault_path: Path,
    query: str,
    model_name: str = DEFAULT_MODEL,
    top_k: int = 5,
) -> list[dict]:
    """
    语义搜索：返回与 query 最相关的笔记 chunks。

    Returns:
        list of dicts: [{file, name, chunk_index, content, distance}, ...]
    """
    chroma_path = vault_path / CHROMA_DIR
    if not chroma_path.is_dir():
        console.print(f"[red]错误: 索引不存在，请先运行 generate_embeddings.py[/red]")
        sys.exit(1)

    # 加载模型和 collection
    model = SentenceTransformer(model_name)
    client = chromadb.PersistentClient(path=str(chroma_path))
    collection = client.get_collection(COLLECTION_NAME)

    # 生成 query embedding
    query_embedding = model.encode([query]).tolist()

    # 向量搜索
    results = collection.query(
        query_embeddings=query_embedding,
        n_results=top_k,
        include=["documents", "metadatas", "distances"],
    )

    # 整理结果
    hits = []
    for i in range(len(results["ids"][0])):
        meta = results["metadatas"][0][i]
        hits.append({
            "file": meta.get("file", "unknown"),
            "name": meta.get("name", "unknown"),
            "chunk_index": meta.get("chunk_index", 0),
            "total_chunks": meta.get("total_chunks", 1),
            "content": results["documents"][0][i],
            "distance": results["distances"][0][i],
            "score": 1 - results["distances"][0][i],  # cosine → similarity
        })

    return hits


def display_results(hits: list[dict], query: str):
    """Rich 格式化输出搜索结果"""
    console.print(f"\n[bold cyan]🔍 语义搜索[/bold cyan]  查询: [yellow]{query}[/yellow]")
    console.print(f"[dim]返回 {len(hits)} 条结果[/dim]\n")

    for i, hit in enumerate(hits, 1):
        score = hit["score"]
        # 颜色根据分数
        if score >= 0.7:
            score_color = "green"
        elif score >= 0.5:
            score_color = "yellow"
        else:
            score_color = "red"

        # 截断内容预览
        preview = hit["content"][:300].replace("\n", " ")
        if len(hit["content"]) > 300:
            preview += "..."

        header = f"[bold]#{i}[/bold]  [{score_color}]相关度: {score:.2%}[/{score_color}]"
        meta = f"[dim]{hit['file']} (chunk {hit['chunk_index']+1}/{hit['total_chunks']})[/dim]"

        panel = Panel(
            preview,
            title=header,
            subtitle=meta,
            border_style="blue" if score >= 0.5 else "dim",
            padding=(0, 1),
        )
        console.print(panel)

    console.print()


def main():
    parser = argparse.ArgumentParser(description="语义搜索 Obsidian Vault")
    parser.add_argument("vault", help="Obsidian Vault 路径")
    parser.add_argument("query", help="搜索查询（自然语言）")
    parser.add_argument("--model", default=DEFAULT_MODEL, help=f"Embedding 模型 (默认: {DEFAULT_MODEL})")
    parser.add_argument("--top-k", type=int, default=5, help="返回结果数 (默认: 5)")
    parser.add_argument("--format", choices=["text", "json"], default="text", help="输出格式")
    parser.add_argument("--no-display", action="store_true", help="不显示 Rich 输出（用于脚本调用）")
    args = parser.parse_args()

    vault_path = Path(args.vault).resolve()

    hits = search(vault_path, args.query, args.model, args.top_k)

    if args.format == "json":
        print(json.dumps(hits, ensure_ascii=False, indent=2))
    elif not args.no_display:
        display_results(hits, args.query)
    else:
        # 简洁输出
        for i, hit in enumerate(hits, 1):
            print(f"[{hit['score']:.2%}] {hit['file']}: {hit['content'][:100]}")


if __name__ == "__main__":
    main()
