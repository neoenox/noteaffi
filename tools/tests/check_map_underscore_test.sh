#!/usr/bin/env bash
# `_` 始まりのコードを「台帳の外」に置けないことを固定する。
# tmp_ の53本を消したあとも `_` 始まりの片道スクリプト10本が同じ穴に残っていたため、
# 対象外の名前を無くし（例外はコードでない `_*.txt`・画像・ログだけ）、サブディレクトリも走査する。
set -euo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")/../.." || exit 1
PROBE=tools/_probe_for_test.js
PROBE_DIR=tools/_probe_dir_for_test
MEMO=tools/_probe_memo_for_test.txt
trap 'rm -rf "$PROBE" "$PROBE_DIR" "$MEMO"' EXIT

expect_fail() { # expect_fail <パス> <案内の文言>: check_map が失敗し、その案内を出すこと
  local path="$1" want="$2"
  set +e
  out=$(python3 tools/check_map.py 2>&1)
  code=$?
  set -e
  [ "$code" -eq 1 ] || { echo "FAIL: $path があっても check_map が止まらない（exit $code）" >&2; exit 1; }
  printf '%s\n' "$out" | grep -q "$want" \
    || { echo "FAIL: $path の案内が出ていない" >&2; printf '%s\n' "$out" | tail -5 >&2; exit 1; }
}

# 1. tools/ 直下の `_*.js`
printf '// 使い捨ての調査スクリプト\n' > "$PROBE"
expect_fail "$PROBE" '`_` 始まりでも対象外にしない'
rm -f "$PROBE"

# 2. サブディレクトリに隠した `_` 始まりのコード（tools/_img/ や tools/_rev/ と同じ形）
mkdir -p "$PROBE_DIR/nested"
printf '// 使い捨て\n' > "$PROBE_DIR/nested/_probe.py"
expect_fail "$PROBE_DIR/nested/_probe.py" '`_` 始まりでも対象外にしない'

# 3. `_` の付かないコードもサブディレクトリなら対象（名前に関係なく走査する）
printf '// 使い捨て\n' > "$PROBE_DIR/nested/probe.js"
expect_fail "$PROBE_DIR/nested/probe.js" '実装マップにも台帳にも無いツール'
rm -rf "$PROBE_DIR"

# 4. 調査メモ（コードでない `_*.txt`）は残せる
printf '調査メモ\n' > "$MEMO"
python3 tools/check_map.py >/dev/null || { echo "FAIL: 調査メモの $MEMO で check_map が FAIL する" >&2; exit 1; }
rm -f "$MEMO"

python3 tools/check_map.py >/dev/null || { echo "FAIL: ダミーを消したのに check_map が FAIL する" >&2; exit 1; }

echo "check_map_underscore_test: OK"
