#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")/../.."
TMP=$(mktemp -d)
trap 'rm -rf "$TMP"' EXIT
mkdir -p "$TMP/data"
cat > "$TMP/data/measurement_ids.md" <<'MD'
| 系統 | 計測ID | 記事 |
|---|---|---|
| カメラ | `cam` | `n000000000000` |
MD

NOTEAFFI_ROOT="$TMP" python3 tools/new_article.py camera --system cam >/dev/null
grep -q '計測ID: `cam`' "$TMP/draft/camera_article.md" || { echo "FAIL: 下書きに計測IDが入っていない"; exit 1; }
grep -q '想定読者' "$TMP/draft/camera_article.md" || { echo "FAIL: 見出しが無い"; exit 1; }
grep -q '計測ID: `cam`' "$TMP/data/camera_status.md" || { echo "FAIL: 記録に計測IDが入っていない"; exit 1; }

# 既存があれば止まる
if NOTEAFFI_ROOT="$TMP" python3 tools/new_article.py camera --system cam >/dev/null 2>&1; then
  echo "FAIL: 既存ファイルを上書きした"
  exit 1
fi

echo "new_article_test: OK"
