#!/bin/bash
# ナレッジに質問する（claude -p 経由）
#
# Usage:
#   ./scripts/ask.sh "有給休暇の申請方法は？"
#   KNOWLEDGE_SUBDIR=hr ./scripts/ask.sh "経費精算の締め日は？"

set -euo pipefail

# KNOWLEDGE_SUBDIR バリデーション（パストラバーサル防止）
if [[ -n "${KNOWLEDGE_SUBDIR:-}" ]] && [[ ! "$KNOWLEDGE_SUBDIR" =~ ^[a-zA-Z0-9_-]+$ ]]; then
  echo "Error: Invalid KNOWLEDGE_SUBDIR: $KNOWLEDGE_SUBDIR" >&2
  exit 1
fi

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
PROJECT_DIR="$(dirname "$SCRIPT_DIR")"
KNOWLEDGE_BASE="$PROJECT_DIR/knowledge"
KNOWLEDGE_DIR="${KNOWLEDGE_SUBDIR:+$KNOWLEDGE_BASE/$KNOWLEDGE_SUBDIR}"
KNOWLEDGE_DIR="${KNOWLEDGE_DIR:-$KNOWLEDGE_BASE}"

# ドメイン一覧を動的生成
DOMAINS=""
for meta in "$KNOWLEDGE_DIR"/*/_meta.md; do
  [ -f "$meta" ] || continue
  dir_name=$(basename "$(dirname "$meta")")
  desc=$(grep '^description:' "$meta" | sed 's/^description: *//')
  DOMAINS="$DOMAINS\n- $dir_name/: $desc"
done

SYSTEM_PROMPT="あなたは社内AIアシスタントです。

## ナレッジベース
${KNOWLEDGE_DIR}/ ディレクトリにナレッジが格納されています。

### ドメイン一覧
${DOMAINS}

## ルール
1. 質問に回答する前に、必ず関連するドメインのファイルを Grep や Read で検索してください
2. 複数ドメインにまたがる質問の場合は、複数ドメインを検索してください
3. 検索結果にない情報を捏造しないでください
4. 日本語で回答してください
5. 回答の末尾に参照したファイル名を記載してください"

# 質問を取得
if [ $# -gt 0 ]; then
  QUESTION="$*"
else
  QUESTION="$(cat)"
fi

if [ -z "$QUESTION" ]; then
  echo "Usage: $0 '質問内容'" >&2
  exit 1
fi

# claude -p で実行
echo "$QUESTION" | claude -p \
  --append-system-prompt "$SYSTEM_PROMPT" \
  --max-turns 10 \
  --allowedTools "Read,Grep,Glob" \
  -
