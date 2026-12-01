#!/usr/bin/env bash
# tools/rakuten_link.sh の回帰テスト（ブラウザ不要）。
#
# bsk をスタブ化して、テキストリンク／画像リンクの取得経路、--scope / --session /
# 出力先の受け渡し、--sc2id（計測ID）の選択と検証、失敗時の終了コードを固定する。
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
cp "$REPO/tools/set_sc2id.js" "$WORK/root/tools/set_sc2id.js"
cp "$REPO/tools/rakuten_link.sh" "$WORK/root/tools/rakuten_link.sh"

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
    if printf '%s' "$JS" | grep -q '計測IDの選択肢'; then
      # set_sc2id.js（計測IDの選択）
      jq -cn --arg v '{"ok":true,"how":"select"}' '{value:$v}'
    elif printf '%s' "$JS" | grep -q 'no-link-found'; then
      # getlink.js（テキストリンク）。STUB_SC2ID があれば計測ID付きのURLを返す
      URL="https://hb.afl.rakuten.co.jp/ichiba/aaaa.bbbb.cccc.dddd/?pc=https%3A%2F%2Fitem.rakuten.co.jp%2Fshop%2Fitem%2F&link_type=text&ut=x"
      [ -n "${STUB_SC2ID:-}" ] && URL="$URL&sc2id=${STUB_SC2ID}"
      jq -cn --arg v "$(jq -cn --arg url "$URL" '{url:$url,html:"<a href=\"x\">x</a>",error:null}')" '{value:$v}'
    elif printf '%s' "$JS" | grep -q '<table'; then
      # 画像リンク（HTML断片）
      HTML='<table><tr><td><a href="https://hb.afl.rakuten.co.jp/ichiba/x/?link_type=picttext__SC2__"><img src="i.jpg"></a></td></tr></table>'
      if [ -n "${STUB_SC2ID:-}" ]; then
        HTML="${HTML/__SC2__/&sc2id=${STUB_SC2ID}}"
      else
        HTML="${HTML/__SC2__/}"
      fi
      jq -cn --arg v "$(jq -cn --arg html "$HTML" '{ok:true,html:$html}')" '{value:$v}'
    else
      # 描画待ちプローブ
      jq -cn --arg v "$(jq -cn --arg url "$OPENED" '{url:$url,labels:3,ta:600,match:true}')" '{value:$v}'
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
LIGHT_SESSION=s1 run rakuten_link.sh --kind text --scope light --session s1 --name VL49 --me 111 --item 222 --expected "$EXPECTED"
rc=$?
[ "$rc" -eq 0 ] && pass "exit 0" || fail "exit $rc (expected 0)"
OUT="$WORK/root/data/light_text_VL49.json"
[ -f "$OUT" ] && pass "出力 $OUT" || fail "出力ファイルなし"
jq -e '.url | test("hb\\.afl\\.rakuten\\.co\\.jp") and test("link_type=text")' "$OUT" >/dev/null 2>&1 \
  && pass "url がアフィリエイト形式" || fail "url 形式が不正: $(cat "$OUT" 2>/dev/null | head -c 120)"
grep -q -- '--scope light' "$STUB_CALLS" && pass "scope が bsk に渡る" || fail "scope 未指定"
grep -q 'view_type_text' "$STUB_CALLS" && pass "テキスト表示に切替" || fail "テキスト切替なし"
grep -q -- '--session s1' "$STUB_CALLS" && pass "--session を引き継ぐ" || fail "session 未指定"
grep -q 'sc2id=' "$OUT" && fail "--sc2id 無しなのに計測IDが入った" || pass "--sc2id 無しなら計測IDは付かない"

echo "2) 正本: 画像リンク"
: > "$STUB_CALLS"
run rakuten_link.sh --kind image --scope lightimg --name VL49 --me 111 --item 222 --expected "$EXPECTED"
rc=$?
[ "$rc" -eq 0 ] && pass "exit 0" || fail "exit $rc (expected 0)"
OUT="$WORK/root/data/lightimg_image_VL49.html"
[ -f "$OUT" ] && pass "出力 $OUT" || fail "出力ファイルなし"
grep -q '<table' "$OUT" 2>/dev/null && pass "HTML断片を保存" || fail "HTML断片でない"
grep -q 'view_type_picttext' "$STUB_CALLS" && pass "画像リンク表示に切替" || fail "画像切替なし"

echo "3) 失敗経路: open が別URLを返したら 1 で止まる"
: > "$STUB_CALLS"
rm -f "$WORK/root/data/light_text_FAIL.json"
STUB_OPEN_MISMATCH=1 run rakuten_link.sh --kind text --scope light --name FAIL --me 111 --item 222 --expected "$EXPECTED"
rc=$?
[ "$rc" -eq 1 ] && pass "exit 1" || fail "exit $rc (expected 1)"
[ ! -f "$WORK/root/data/light_text_FAIL.json" ] && pass "出力なし" || fail "失敗時にも出力された"

ID=n68dfb8b64bd7

echo "4) 計測ID: --sc2id で画面から選び、生成物にIDが入る"
: > "$STUB_CALLS"
rm -f "$WORK/root/data/disp_text_PA169CDV.json"
STUB_SC2ID="$ID" run rakuten_link.sh --kind text --scope disp --name PA169CDV --me 111 --item 222 --sc2id "$ID" --expected "$EXPECTED"
rc=$?
[ "$rc" -eq 0 ] && pass "exit 0" || fail "exit $rc (expected 0)"
OUT="$WORK/root/data/disp_text_PA169CDV.json"
[ -f "$OUT" ] && pass "出力 $OUT" || fail "出力ファイルなし"
jq -e --arg id "sc2id=$ID" '.url | contains($id)' "$OUT" >/dev/null 2>&1 \
  && pass "出力URLに計測ID" || fail "出力URLに計測IDが無い: $(head -c 160 "$OUT" 2>/dev/null)"
grep -q '計測IDの選択肢' "$STUB_CALLS" && pass "選択JSを画面へ送った" || fail "選択JSを送っていない"
LOG="$WORK/root/tools/_miclink/disp_PA169CDV.log"
grep -q "sc2id=$ID" "$LOG" 2>/dev/null && pass "ログに計測IDを記録" || fail "ログに計測IDが無い"

echo "5) 計測ID: 生成物にIDが入らなければ 1 で止まる（テキスト）"
: > "$STUB_CALLS"
rm -f "$WORK/root/data/disp_text_NOSC.json"
run rakuten_link.sh --kind text --scope disp --name NOSC --me 111 --item 222 --sc2id "$ID" --expected "$EXPECTED"
rc=$?
[ "$rc" -eq 1 ] && pass "exit 1" || fail "exit $rc (expected 1)"
[ ! -f "$WORK/root/data/disp_text_NOSC.json" ] && pass "出力なし（IDなしのリンクを返さない）" || fail "計測IDなしでも出力された"
grep -q "LINK_FAIL.*sc2id=$ID" "$WORK/root/tools/_miclink/disp_NOSC.log" 2>/dev/null \
  && pass "ログの LINK_FAIL に計測ID" || fail "ログの LINK_FAIL に計測IDが無い"

echo "6) 計測ID: 書式が半角英数字でなければ引数エラー（2）"
: > "$STUB_CALLS"
rm -f "$WORK/root/data/disp_text_BADID.json"
run rakuten_link.sh --kind text --scope disp --name BADID --me 111 --item 222 --sc2id "n68-dfb8" --expected "$EXPECTED"
rc=$?
[ "$rc" -eq 2 ] && pass "exit 2" || fail "exit $rc (expected 2)"
[ ! -f "$WORK/root/data/disp_text_BADID.json" ] && pass "出力なし" || fail "引数エラーでも出力された"

echo "7) 計測ID: 画像リンクは断片内の全アフィリエイトリンクにIDが要る"
STUB_SC2ID=disp run rakuten_link.sh --kind image --scope dispimg --name PA169CDV --me 111 --item 222 --sc2id disp --expected "$EXPECTED"
rc=$?
[ "$rc" -eq 0 ] && pass "exit 0" || fail "exit $rc (expected 0)"
grep -q 'sc2id=disp' "$WORK/root/data/dispimg_image_PA169CDV.html" 2>/dev/null \
  && pass "断片に計測ID" || fail "断片に計測IDが無い"

echo "8) 計測ID: 画像リンクでIDが欠けたら 1 で止まる"
rm -f "$WORK/root/data/dispimg_image_NOSC.html"
run rakuten_link.sh --kind image --scope dispimg --name NOSC --me 111 --item 222 --sc2id disp --expected "$EXPECTED"
rc=$?
[ "$rc" -eq 1 ] && pass "exit 1" || fail "exit $rc (expected 1)"
[ ! -f "$WORK/root/data/dispimg_image_NOSC.html" ] && pass "出力なし" || fail "計測IDなしでも出力された"
grep -q 'RESULT SC2ID_FAIL image' "$WORK/root/tools/_miclink/dispimg_NOSC.log" 2>/dev/null \
  && pass "ログに SC2ID_FAIL image" || fail "ログに SC2ID_FAIL image が無い"

echo
if [ "$FAIL" -eq 0 ]; then echo "rakuten_link_test: ALL PASS"; exit 0; fi
echo "rakuten_link_test: $FAIL failure(s)"; exit 1
