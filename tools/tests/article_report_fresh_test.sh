#!/usr/bin/env bash
# 生成物が手元の本文・台帳とずれていないかを検査する。
# 本文（data/bodies）や台帳（data/articles.md）を変えて再生成を忘れると、
# data/article_type_report.md と data/affiliate_links.md が古いまま残る。ここで気づけるようにする。
# 実行: bash tools/tests/article_report_fresh_test.sh
set -u

REPO="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
WORK="$(mktemp -d)"
trap 'rm -rf "$WORK"' EXIT
FAIL=0
pass() { printf '  ok   %s\n' "$*"; }
fail() { printf '  FAIL %s\n' "$*"; FAIL=$((FAIL + 1)); }

# 再生成は --out-dir に出すだけ。data/ 側は書き換えない（検査が副作用を持たないように）。
if ! python3 "$REPO/tools/article_report.py" --out-dir "$WORK" > "$WORK/run.txt" 2>&1; then
  fail "レポートを再生成できない"
  sed 's/^/       /' "$WORK/run.txt" | head -8
  echo
  echo "article_report_fresh_test: $FAIL failure(s)"
  exit 1
fi

for name in article_type_report.md affiliate_links.md; do
  committed="$REPO/data/$name"
  fresh="$WORK/$name"
  if [ ! -f "$committed" ]; then
    fail "$name が無い（python3 tools/article_report.py を実行する）"
    continue
  fi
  if diff -q "$committed" "$fresh" > /dev/null; then
    pass "$name は最新"
  else
    fail "$name が古い（python3 tools/article_report.py を実行し、差分を確認してコミットする）"
    diff -u "$committed" "$fresh" | head -12 | sed 's/^/       /'
  fi
done

echo
if [ "$FAIL" -eq 0 ]; then echo "article_report_fresh_test: ALL PASS"; exit 0; fi
echo "article_report_fresh_test: $FAIL failure(s)"; exit 1
