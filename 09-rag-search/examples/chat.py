#!/usr/bin/env python3
"""
chat.py — Obsidian Vault RAG 问答
基于你的笔记库回答问题，答案引用具体笔记。

用法:
    python chat.py /path/to/vault "我的笔记里关于项目管理写了什么？"
    python chat.py /path/to/vault "总结我关于 Python 的笔记" --llm ollama
    python chat.py /path/to/vault --interactive  # 交互模式

环境变量:
    OPENAI_API_KEY  — 使用 OpenAI 时需要
    OPENAI_BASE_URL — 自定义 API 地址（兼容 Ollama/LM Studio）
"""

import argparse
import json
import os
import sys
from pathlib import Path

import chromadb
from sentence_transformers import SentenceTransformer
from rich.console import Console
from rich.markdown import Markdown
from rich.panel import Panel

console = Console()

# 与 generate_embeddings.py 保持一致
COLLECTION_NAME = "obsidian_notes"
CHROMA_DIR = ".rag_chromadb"
DEFAULT_MODEL = "all-MiniLM-L6-v2"

# LLM 配置
DEFAULT_LLM = "gpt-4o-mini"  # 或 "qwen2:7b" (Ollama)
DEFAULT_TOP_K = 5
SYSTEM_PROMPT = """你是一个基于用户笔记的 AI 助手。请根据提供的笔记片段回答问题。

规则：
1. 只基于提供的笔记内容回答，不要编造信息
2. 如果笔记中没有相关信息，明确告知用户
3. 回答时引用具体笔记来源（文件名）
4. 用中文回答（除非用户用其他语言提问）
5. 保持简洁、有条理"""


def retrieve_context(
    vault_path: Path,
    query: str,
    model_name: str = DEFAULT_MODEL,
    top_k: int = DEFAULT_TOP_K,
) -> tuple[list[dict], str]:
    """检索相关笔记，返回 (hits, formatted_context)"""
    chroma_path = vault_path / CHROMA_DIR
    model = SentenceTransformer(model_name)
    client = chromadb.PersistentClient(path=str(chroma_path))
    collection = client.get_collection(COLLECTION_NAME)

    query_embedding = model.encode([query]).tolist()
    results = collection.query(
        query_embeddings=query_embedding,
        n_results=top_k,
        include=["documents", "metadatas", "distances"],
    )

    hits = []
    context_parts = []
    for i in range(len(results["ids"][0])):
        meta = results["metadatas"][0][i]
        doc = results["documents"][0][i]
        dist = results["distances"][0][i]
        score = 1 - dist

        hits.append({
            "file": meta.get("file", "unknown"),
            "score": score,
            "content": doc,
        })
        context_parts.append(
            f"[来源: {meta.get('file', 'unknown')} (相关度: {score:.0%})]\n{doc}"
        )

    formatted = "\n\n---\n\n".join(context_parts)
    return hits, formatted


def call_llm(
    query: str,
    context: str,
    llm: str = DEFAULT_LLM,
) -> str:
    """调用 LLM 生成答案"""
    try:
        from openai import OpenAI
    except ImportError:
        console.print("[red]错误: 请安装 openai: pip install openai[/red]")
        sys.exit(1)

    # 兼容 Ollama/LM Studio：如果 llm 不是 gpt 开头，尝试本地
    base_url = os.environ.get("OPENAI_BASE_URL", None)
    api_key = os.environ.get("OPENAI_API_KEY", "sk-placeholder")

    # Ollama 模式
    if llm.startswith(("qwen", "llama", "mistral", "phi", "gemma")):
        base_url = base_url or "http://localhost:11434/v1"
        api_key = api_key or "ollama"

    client = OpenAI(base_url=base_url, api_key=api_key)

    user_message = f"""以下是与问题相关的笔记内容：

{context}

---

问题: {query}

请基于以上笔记内容回答问题。如果笔记中没有相关信息，请说明。回答时请引用笔记来源。"""

    try:
        response = client.chat.completions.create(
            model=llm,
            messages=[
                {"role": "system", "content": SYSTEM_PROMPT},
                {"role": "user", "content": user_message},
            ],
            temperature=0.3,
            max_tokens=2000,
        )
        return response.choices[0].message.content
    except Exception as e:
        console.print(f"[red]LLM 调用失败: {e}[/red]")
        console.print("[dim]提示: 检查 API key 或 Ollama 是否运行[/dim]")
        return ""


def display_answer(query: str, answer: str, hits: list[dict]):
    """Rich 格式化输出答案"""
    console.print(f"\n[bold cyan]💬 RAG 问答[/bold cyan]")
    console.print(f"[dim]问题: {query}[/dim]\n")

    if answer:
        console.print(Panel(Markdown(answer), border_style="green", title="回答"))

    console.print(f"\n[bold]📚 引用笔记:[/bold]")
    seen = set()
    for hit in hits:
        if hit["file"] not in seen:
            seen.add(hit["file"])
            console.print(f"  • {hit['file']} [dim]({hit['score']:.0%})[/dim]")
    console.print()


def interactive_mode(vault_path: Path, model_name: str, llm: str, top_k: int):
    """交互式问答模式"""
    console.print("[bold cyan]💬 Obsidian RAG 问答（交互模式）[/bold cyan]")
    console.print("[dim]输入问题开始对话，输入 'quit' 退出[/dim]\n")

    while True:
        try:
            query = console.input("[bold yellow]❓ 你的问题: [/bold yellow]").strip()
        except (EOFError, KeyboardInterrupt):
            console.print("\n[dim]再见！[/dim]")
            break

        if not query or query.lower() in ("quit", "exit", "q"):
            console.print("[dim]再见！[/dim]")
            break

        hits, context = retrieve_context(vault_path, query, model_name, top_k)
        answer = call_llm(query, context, llm)
        display_answer(query, answer, hits)


def main():
    parser = argparse.ArgumentParser(description="基于 Obsidian Vault 的 RAG 问答")
    parser.add_argument("vault", help="Obsidian Vault 路径")
    parser.add_argument("query", nargs="?", help="问题（不指定则进入交互模式）")
    parser.add_argument("--model", default=DEFAULT_MODEL, help=f"Embedding 模型 (默认: {DEFAULT_MODEL})")
    parser.add_argument("--llm", default=DEFAULT_LLM, help=f"LLM 模型 (默认: {DEFAULT_LLM})")
    parser.add_argument("--top-k", type=int, default=DEFAULT_TOP_K, help=f"检索数量 (默认: {DEFAULT_TOP_K})")
    parser.add_argument("--interactive", "-i", action="store_true", help="交互模式")
    parser.add_argument("--context-only", action="store_true", help="只返回检索上下文，不调用 LLM")
    parser.add_argument("--format", choices=["text", "json"], default="text", help="输出格式")
    args = parser.parse_args()

    vault_path = Path(args.vault).resolve()

    if args.interactive:
        interactive_mode(vault_path, args.model, args.llm, args.top_k)
        return

    if not args.query:
        # 默认进入交互模式
        interactive_mode(vault_path, args.model, args.llm, args.top_k)
        return

    # 单次问答
    hits, context = retrieve_context(vault_path, args.query, args.model, args.top_k)

    if args.context_only:
        if args.format == "json":
            print(json.dumps(hits, ensure_ascii=False, indent=2))
        else:
            print(context)
        return

    answer = call_llm(args.query, context, args.llm)

    if args.format == "json":
        result = {
            "query": args.query,
            "answer": answer,
            "sources": [{"file": h["file"], "score": h["score"]} for h in hits],
        }
        print(json.dumps(result, ensure_ascii=False, indent=2))
    else:
        display_answer(args.query, answer, hits)


if __name__ == "__main__":
    main()
