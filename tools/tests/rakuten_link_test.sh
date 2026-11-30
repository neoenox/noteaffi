#!/usr/bin/env bash
# tools/rakuten_link.sh と互換ラッパーの回帰テスト（ブラウザ不要）。
#
# bsk をスタブ化して、テキストリンク／画像リンクの取得経路と、
# ラッパーが正しい --scope / --session / 出力先を渡すことだけを固定する。
# 実際の楽天UIの描画は対象外（それは実機でのみ確認できる）。
#
# 実行: bash tools/tests/rakuten_link_test.sh
set -u

REPO="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
WORK="$(mktemp -d)"
trap 'rm -rf "$WORK"' EXIT

FAIL=0
pass() { printf '  ok   %s\n' "$*"; }
fail() { printf '  FAIL %s\n' "$*"; FAIL=$((FAIL + 1)); }

# --- スタブ環境 -------------------------------------------------------------
mkdir -p "$WORK/root/tools" "$WORK/root/data" "$WORK/root/tools/_miclink" "$WORK/bin"
cp "$REPO/tools/getlink.js" "$WORK/root/tools/getlink.js"
cp "$REPO/tools/rakuten_link.sh" "$WORK/root/tools/rakuten_link.sh"
for w in get_imagelink_scoped.sh get_arm_imagelink_scoped.sh get_light_imagelink_scoped.sh \
         get_tripod_imagelink_scoped.sh get_arm_link_scoped.sh get_light_link_scoped.sh \
         get_tripod_link_scoped.sh; do
  cp "$REPO/tools/$w" "$WORK/root/tools/$w"
done

cat > "$WORK/bin/bsk" <<'STUB'
#!/usr/bin/env bash
# 最小限の bsk スタブ。引数を見て決まった JSON を返す。
printf '%s\n' "$*" >> "$STUB_CALLS"
case "$1" in
  sync) printf '{"observation_id":"o1"}\n' ;;
  cooperate) printf '{}\n' ;;
  open)
    URL="$2"
    printf '%s' "$URL" > "$STUB_OPENED"
    if [ "${STUB_OPEN_MISMATCH:-0}" = "1" ]; then
      printf '{"url":"https://affiliate.rakuten.co.jp/link/pc/item?type=item&me_id=0&item_id=0"}\n'
    else
      printf '{"url":"%s"}\n' "$URL"
    fi
    ;;
  click) printf '{"ok":true}\n' ;;
  evaluate)
    JS="${!#}"
    OPENED="$(cat "$STUB_OPENED" 2>/dev/null || true)"
    if printf '%s' "$JS" | grep -q 'no-link-found'; then
      # getlink.js（テキストリンク）
      printf '{"value":"{\\"url\\":\\"https://hb.afl.rakuten.co.jp/ichiba/aaaa.bbbb.cccc.dddd/?pc=https%%3A%%2F%%2Fitem.rakuten.co.jp%%2Fshop%%2Fitem%%2F&link_type=text&ut=x\\",\\"html\\":\\"<a href=\\\\\\"x\\\\\\">x</a>\\",\\"error\\":null}"}\n'
    elif printf '%s' "$JS" | grep -q '<table'; then
      # 画像リンク（HTML断片）
      printf '{"value":"{\\"ok\\":true,\\"html\\":\\"<table><tr><td><a href=\\\\\\"https://hb.afl.rakuten.co.jp/ichiba/x/?link_type=picttext\\\\\\"><img src=\\\\\\"i.jpg\\\\\\"></a></td></tr></table>\\"}"}\n'
    else
      # 描画待ちプローブ
      printf '{"value":"{\\"url\\":\\"%s\\",\\"labels\\":3,\\"ta\\":600,\\"match\\":true}"}\n' "$OPENED"
    fi
    ;;
  *) printf '{}\n' ;;
esac
STUB
chmod +x "$WORK/bin/bsk"

export PATH="$WORK/bin:$PATH"
export NOTEAFFI_ROOT="$WORK/root"
export STUB_CALLS="$WORK/calls.log"
export STUB_OPENED="$WORK/opened.txt"
export RAKUTEN_MAX_ATTEMPTS=2 RAKUTEN_POLL_SLEEP=0 RAKUTEN_OPEN_RETRY_SLEEP=0
EXPECTED="https://item.rakuten.co.jp/shop/item/"

run() { bash "$WORK/root/tools/$@"; }

echo "1) 正本: テキストリンク"
: > "$STUB_CALLS"
run rakuten_link.sh --kind text --scope light --name VL49 --me 111 --item 222 --expected "$EXPECTED"
rc=$?
[ "$rc" -eq 0 ] && pass "exit 0" || fail "exit $rc (expected 0)"
OUT="$WORK/root/data/light_text_VL49.json"
[ -f "$OUT" ] && pass "出力 $OUT" || fail "出力ファイルなし"
jq -e '.url | test("hb\\.afl\\.rakuten\\.co\\.jp") and test("link_type=text")' "$OUT" >/dev/null 2>&1 \
  && pass "url がアフィリエイト形式" || fail "url 形式が不正: $(cat "$OUT" 2>/dev/null | head -c 120)"
grep -q -- '--scope light' "$STUB_CALLS" && pass "scope が bsk に渡る" || fail "scope 未指定"
grep -q 'view_type_text' "$STUB_CALLS" && pass "テキスト表示に切替" || fail "テキスト切替なし"

echo "2) 正本: 画像リンク"
: > "$STUB_CALLS"
run rakuten_link.sh --kind image --scope lightimg --name VL49 --me 111 --item 222 --expected "$EXPECTED"
rc=$?
[ "$rc" -eq 0 ] && pass "exit 0" || fail "exit $rc (expected 0)"
OUT="$WORK/root/data/lightimg_image_VL49.html"
[ -f "$OUT" ] && pass "出力 $OUT" || fail "出力ファイルなし"
grep -q '<table' "$OUT" 2>/dev/null && pass "HTML断片を保存" || fail "HTML断片でない"
grep -q 'view_type_picttext' "$STUB_CALLS" && pass "画像リンク表示に切替" || fail "画像切替なし"

echo "3) 互換ラッパー: get_light_link_scoped.sh"
: > "$STUB_CALLS"
LIGHT_SESSION=s1 run get_light_link_scoped.sh VL49 111 222 "$EXPECTED"
rc=$?
[ "$rc" -eq 0 ] && pass "exit 0" || fail "exit $rc (expected 0)"
OUT="$WORK/root/data/light_link_VL49.json"
[ -f "$OUT" ] && pass "従来の出力先 data/light_link_VL49.json" || fail "出力先が変わった"
grep -q -- '--session s1' "$STUB_CALLS" && pass "LIGHT_SESSION を引き継ぐ" || fail "session 未指定"

echo "4) 互換ラッパー: get_imagelink_scoped.sh（mic・固定セッション）"
: > "$STUB_CALLS"
run get_imagelink_scoped.sh YETI 111 222 "$EXPECTED"
rc=$?
[ "$rc" -eq 0 ] && pass "exit 0" || fail "exit $rc (expected 0)"
OUT="$WORK/root/data/mic_imagelink_YETI.html"
[ -f "$OUT" ] && pass "従来の出力先 data/mic_imagelink_YETI.html" || fail "出力先が変わった"
grep -q -- '--scope rakuten' "$STUB_CALLS" && pass "scope rakuten" || fail "scope が違う"
grep -q -- '--session jnfl' "$STUB_CALLS" && pass "固定セッション jnfl" || fail "session が違う"

echo "5) 失敗経路: open が別URLを返したら 1 で止まる"
: > "$STUB_CALLS"
rm -f "$WORK/root/data/light_link_FAIL.json"
STUB_OPEN_MISMATCH=1 run get_light_link_scoped.sh FAIL 111 222 "$EXPECTED"
rc=$?
[ "$rc" -eq 1 ] && pass "exit 1" || fail "exit $rc (expected 1)"
[ ! -f "$WORK/root/data/light_link_FAIL.json" ] && pass "出力なし" || fail "失敗時にも出力された"

echo
if [ "$FAIL" -eq 0 ]; then echo "rakuten_link_test: ALL PASS"; exit 0; fi
echo "rakuten_link_test: $FAIL failure(s)"; exit 1
