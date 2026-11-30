#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")/../.."
TMP=$(mktemp -d)
trap 'rm -rf "$TMP"' EXIT

cat > "$TMP/sales.csv" <<'CSV'
注文日,計測ID,商品名,成果報酬
2026-11-28,mic,USBマイク,120
2026-11-29,mic,ポップフィルター,80
2026-11-29,light,LEDライト,300
2026-11-30,unknown_id,何か,50
CSV

out=$(python3 tools/rakuten_sales.py "$TMP/sales.csv")
printf '%s\n' "$out" | grep -q '| マイク・ポップフィルター・オーディオIF | mic | 2 | 200 |' \
  || { echo "FAIL: 系統別の集計が違う"; printf '%s\n' "$out"; exit 1; }
printf '%s\n' "$out" | grep -q '割り当て表に無い計測ID: unknown_id' \
  || { echo "FAIL: 表に無いIDを報告していない"; exit 1; }

echo "rakuten_sales_test: OK"
