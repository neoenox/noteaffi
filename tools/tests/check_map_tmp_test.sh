#!/usr/bin/env bash
# 使い捨てスクリプトを tools/ 直下に置いたら check_map が止まることを固定する。
# 一度 53本の tmp_*.js が誰にも見えないまま溜まったので、置き場そのものを検査する。
set -euo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")/../.." || exit 1
PROBE=tools/tmp_probe_for_test.js
trap 'rm -f "$PROBE"' EXIT

printf '// 使い捨ての調査スクリプト\n' > "$PROBE"
set +e
out=$(python3 tools/check_map.py 2>&1)
code=$?
set -e
[ "$code" -eq 1 ] || { echo "FAIL: tools/$PROBE があっても check_map が止まらない（exit $code）" >&2; exit 1; }
printf '%s\n' "$out" | grep -q 'tmp_ 接頭辞は廃止' \
  || { echo "FAIL: 置き場の案内が出ていない" >&2; printf '%s\n' "$out" | tail -5 >&2; exit 1; }

rm -f "$PROBE"
python3 tools/check_map.py >/dev/null || { echo "FAIL: 戻したのに check_map が FAIL する" >&2; exit 1; }

echo "check_map_tmp_test: OK"
