#!/usr/bin/env bash
# 後方互換ラッパー。実装の正本は tools/rakuten_link.sh（このファイルには処理を書かない）。
# 使い方: bash tools/get_tripod_link_scoped.sh NAME ME_ID ITEM_ID EXPECTED_ITEM_URL
# 削除予定: 呼び出し元が rakuten_link.sh へ移行したあと 1 バージョンで削除（docs/ADR/0001-rakuten-link-standard.md）
set -u
if [ $# -ne 4 ]; then
  echo "usage: bash $0 NAME ME_ID ITEM_ID EXPECTED_ITEM_URL" >&2
  exit 2
fi
HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT="${NOTEAFFI_ROOT:-$(cd "$HERE/.." && pwd)}"
EXTRA=()
[ -n "${TRIPLINK_SESSION:-}" ] && EXTRA=(--session "$TRIPLINK_SESSION")
EXTRA_BROWSER=()
[ -n "${TRIPLINK_BROWSER:-}" ] && EXTRA_BROWSER=(--browser "$TRIPLINK_BROWSER")
exec bash "$HERE/rakuten_link.sh" \
  --kind text --scope triplink \
  --name "$1" --me "$2" --item "$3" --expected "$4" \
  --out "$ROOT/data/tripod_link_${1}.json" \
  --log "$ROOT/tools/_miclink/triplink_${1}.log" \
  ${EXTRA[@]+"${EXTRA[@]}"} ${EXTRA_BROWSER[@]+"${EXTRA_BROWSER[@]}"}
