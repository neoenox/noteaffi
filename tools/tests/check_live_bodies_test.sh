#!/usr/bin/env bash
# tools/check_live_bodies.py の回帰テスト。保存済みページ（--live-dir）で、控えと違えば止まることを確認する。
# ネットワークは使わない。実際の公開ページとの比較は、反映後に本体を直接実行する。
# 実行: bash tools/tests/check_live_bodies_test.sh
set -u

REPO="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
WORK="$(mktemp -d)"
trap 'rm -rf "$WORK"' EXIT
FAIL=0
pass() { printf '  ok   %s\n' "$*"; }
fail() { printf '  FAIL %s\n' "$*"; FAIL=$((FAIL + 1)); }

KEY=n516ac2ee59e8   # 台帳にある記事（SSD）。控えは data/bodies/$KEY.html
BODY="$REPO/data/bodies/$KEY.html"
LIVE="$WORK/live"
mkdir -p "$LIVE" "$WORK/live_changed" "$WORK/live_link" "$WORK/live_empty"

# page <本文ファイル> <出力先>: 公開ページの形（id="note-body" の div と、その外側の飾り）を作る
page() {
  {
    printf '<div class="outer"><p>公開ページの外側（ナビやフッタ）</p>'
    printf '<div data-name="body" id="note-body" class="note-common-styles__textnote-body isolate">'
    cat "$1"
    printf '</div><p>関連記事</p></div>'
  } > "$2"
}

page "$BODY" "$LIVE/$KEY.html"

# 本文の1文字違い（控えだけが違う状態）
python3 - "$BODY" "$WORK/changed_body.html" <<'EOF'
import sys
src = open(sys.argv[1], encoding='utf-8').read()
open(sys.argv[2], 'w', encoding='utf-8').write(src.replace('</p>', '追記</p>', 1))
EOF
page "$WORK/changed_body.html" "$WORK/live_changed/$KEY.html"

# 表示テキストは同じで、楽天アフィリエイトURLのリンク先だけ差し替えられた状態
sed '0,/pc=[^&"]*/{s/pc=[^&"]*/pc=CHANGED/}' "$BODY" > "$WORK/changed_link.html"
page "$WORK/changed_link.html" "$WORK/live_link/$KEY.html"

# 本文が無いページ（ログイン画面・エラーページなど）
printf '<div class="outer"><p>ログイン</p></div>' > "$WORK/live_empty/$KEY.html"

expect() { # expect <期待終了コード> <説明> <引数...>
  local want="$1" desc="$2"; shift 2
  python3 "$REPO/tools/check_live_bodies.py" --only "$KEY" "$@" > "$WORK/out.txt" 2>&1
  local got=$?
  if [ "$got" -eq "$want" ]; then pass "$desc (exit $got)"; else
    fail "$desc: exit $got (expected $want)"; sed 's/^/       /' "$WORK/out.txt" | head -6
  fi
}

expect 0 "控えと一致（外側の文章は無視）" --live-dir "$LIVE"
expect 1 "本文が1文字違う" --live-dir "$WORK/live_changed"
expect 1 "アフィリエイトURLだけ違う" --live-dir "$WORK/live_link"
expect 1 "本文が無いページ" --live-dir "$WORK/live_empty"
expect 1 "保存ページが無い" --live-dir "$WORK/nothing"

# 違反の種類がメッセージで区別できること
python3 "$REPO/tools/check_live_bodies.py" --only "$KEY" --live-dir "$WORK/live_link" 2>&1 | grep -q "アフィリエイトURL" \
  && pass "URL差し替えはアフィリエイトURLとして報告" || fail "URL差し替えの報告が本文の相違になっている"
python3 "$REPO/tools/check_live_bodies.py" --only n000000000000 --live-dir "$LIVE" 2>&1 | grep -q "台帳に無いキー" \
  && pass "台帳に無いキーは取得前に止まる" || fail "台帳に無いキーを素通りしている"

echo
if [ "$FAIL" -eq 0 ]; then echo "check_live_bodies_test: ALL PASS"; exit 0; fi
echo "check_live_bodies_test: $FAIL failure(s)"; exit 1
