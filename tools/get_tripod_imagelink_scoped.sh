#!/usr/bin/env bash
# 後方互換ラッパー。実装の正本は tools/rakuten_link.sh（このファイルには処理を書かない）。
# 使い方: bash tools/get_tripod_imagelink_scoped.sh NAME ME_ID ITEM_ID EXPECTED_ITEM_URL
# 削除予定: 呼び出し元が rakuten_link.sh へ移行したあと 1 バージョンで削除（docs/ADR/0001-rakuten-link-standard.md）
set -u
if [ $# -ne 4 ]; then
  echo "usage: bash $0 NAME ME_ID ITEM_ID EXPECTED_ITEM_URL" >&2
  exit 2
fi
HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT="${NOTEAFFI_ROOT:-$(cd "$HERE/.." && pwd)}"
EXTRA=()
[ -n "${TRIPIMG_SESSION:-}" ] && EXTRA=(--session "$TRIPIMG_SESSION")
EXTRA_BROWSER=()
[ -n "${TRIPIMG_BROWSER:-}" ] && EXTRA_BROWSER=(--browser "$TRIPIMG_BROWSER")
exec bash "$HERE/rakuten_link.sh" \
  --kind image --scope tripimg \
  --name "$1" --me "$2" --item "$3" --expected "$4" \
  --out "$ROOT/data/tripod_imagelink_${1}.html" \
  --log "$ROOT/tools/_miclink/tripimg_${1}.log" \
  ${EXTRA[@]+"${EXTRA[@]}"} ${EXTRA_BROWSER[@]+"${EXTRA_BROWSER[@]}"}
