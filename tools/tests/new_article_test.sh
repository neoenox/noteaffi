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
grep -q -- '- 原稿: `draft/camera_article.md`' "$TMP/data/camera_status.md" || { echo "FAIL: 記録に原稿のパスが入っていない"; exit 1; }
grep -q -- '- 状態: 未着手' "$TMP/data/camera_status.md" || { echo "FAIL: 記録に状態の行が入っていない"; exit 1; }

# 作業記録の見出しは固定（既存10本は書き換えないが、新規はこの型に揃える）
cat > "$TMP/expected_headings" <<'EOF'
## 確定データと出典
## 除外した未確認項目
## リンク・画像の状況
## 公開と検証
## 更新履歴
EOF
grep '^## ' "$TMP/data/camera_status.md" > "$TMP/actual_headings" || true
if ! diff -u "$TMP/expected_headings" "$TMP/actual_headings"; then
  echo "FAIL: 作業記録の見出しが雛形と違う（tools/new_article.py の STATUS_HEADINGS が正本）"
  exit 1
fi

# 既存があれば止まる
if NOTEAFFI_ROOT="$TMP" python3 tools/new_article.py camera --system cam >/dev/null 2>&1; then
  echo "FAIL: 既存ファイルを上書きした"
  exit 1
fi

echo "new_article_test: OK"
