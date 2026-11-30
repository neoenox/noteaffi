#!/usr/bin/env bash
# 週次記録の停滞検査が、日付に依存せず「止まったら FAIL」になることを固定する。
set -euo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")/../.." || exit 1
TMP=$(mktemp -d)
trap 'rm -rf "$TMP"' EXIT

fixture() { # fixture <path> <行...>
  local out="$1"; shift
  {
    echo '# 週次のファネル記録'
    echo
    echo '## 3. 週次サマリ（追記する）'
    echo
    echo '| 週（月曜） | 総PV | クリック | 成約 | 報酬 | 所見 |'
    echo '|---|---:|---:|---:|---:|---|'
    for row in "$@"; do echo "| $row | — | — | — | — | |"; done
    echo
    echo '## 4. 判断ログ（追記する）'
    echo
    echo '| 日付 | 対象 | 判断 | 根拠の数字 |'
    echo '|---|---|---|---|'
    echo '| 2026-01-01 | ― | 判断ログの日付は数えない | ― |'
  } > "$out"
}

fail() { echo "FAIL: $*" >&2; exit 1; }

# 1. 7日前の行がある（記録は続いている）
fixture "$TMP/fresh.md" 2026-11-16 2026-11-23
python3 tools/check_funnel_staleness.py --file "$TMP/fresh.md" --today 2026-11-30 >/dev/null \
  || fail "7日前の行があるのに FAIL した"

# 2. 14日前（閾値ちょうど）は止まっているとみなす
fixture "$TMP/stale.md" 2026-11-16
if python3 tools/check_funnel_staleness.py --file "$TMP/stale.md" --today 2026-11-30 >/dev/null; then
  fail "14日前なのに合格した"
fi

# 3. 閾値は変えられる（21日なら14日前は合格）
python3 tools/check_funnel_staleness.py --file "$TMP/stale.md" --today 2026-11-30 --days 21 >/dev/null \
  || fail "--days 21 で合格しなかった"

# 4. 判断ログの日付は数えない（週次サマリが空なら入力なし）
{
  echo '## 3. 週次サマリ（追記する）'
  echo
  echo '| 週（月曜） | 総PV | クリック | 成約 | 報酬 | 所見 |'
  echo '|---|---:|---:|---:|---:|---|'
  echo
  echo '## 4. 判断ログ（追記する）'
  echo
  echo '| 2026-11-30 | ― | これだけでは記録とみなさない | ― |'
} > "$TMP/empty.md"
set +e
python3 tools/check_funnel_staleness.py --file "$TMP/empty.md" --today 2026-11-30 >/dev/null 2>&1
code=$?
set -e
[ "$code" -eq 2 ] || fail "週次サマリが空のときの終了コードが 2 でない（$code）"

# 5. 複数行があれば最新の行で判定する（古い行が混ざっても合格）
fixture "$TMP/mixed.md" 2026-10-01 2026-11-23
python3 tools/check_funnel_staleness.py --file "$TMP/mixed.md" --today 2026-11-30 >/dev/null \
  || fail "最新の行が7日前なのに FAIL した"

echo "check_funnel_staleness_test: OK"
