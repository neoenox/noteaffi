#!/usr/bin/env bash
# tools/note_publish.sh の回帰テスト（ブラウザ不要）。
#
# bsk をスタブ化して、引数検証・タイトル引き・validate の --strict・
# draft_save / publish / check_live_bodies の各段階・スキップフラグ・
# 失敗時の終了コードを固定する。実際の note.com への反映は対象外。
#
# 実行: bash tools/tests/note_publish_test.sh
set -u

REPO="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
WORK="$(mktemp -d)"
trap 'rm -rf "$WORK"' EXIT

FAIL=0
pass() { printf '  ok   %s\n' "$*"; }
fail() { printf '  FAIL %s\n' "$*"; FAIL=$((FAIL + 1)); }

# --- スタブ環境 -------------------------------------------------------------
mkdir -p "$WORK/root/tools" "$WORK/root/data" "$WORK/root/data/bodies" \
         "$WORK/bin" "$WORK/live" "$WORK/live_changed"
cp "$REPO/tools/note_publish.sh" "$WORK/root/tools/note_publish.sh"
cp "$REPO/tools/validate_content.py" "$WORK/root/tools/validate_content.py"
cp "$REPO/tools/check_live_bodies.py" "$WORK/root/tools/check_live_bodies.py"
cp "$REPO/tools/article_registry.py" "$WORK/root/tools/article_registry.py"

KEY=n516ac2ee59e8
API_ID=193435831
printf '| Test Title | `%s` | %s | https://note.com/x/n/%s |\n' "$KEY" "$API_ID" "$KEY" \
  > "$WORK/root/data/articles.md"

BODY="$WORK/body.html"
printf '<p>本文</p>' > "$BODY"

STRICT_BODY="$WORK/strict_body.html"
printf '<a href="https://hb.afl.rakuten.co.jp/x">x（PR）</a>' > "$STRICT_BODY"

cp "$BODY" "$WORK/root/data/bodies/$KEY.html"

page() {
  {
    printf '<div class="outer"><p>公開ページの外側</p>'
    printf '<div data-name="body" id="note-body" class="note-common-styles__textnote-body isolate">'
    cat "$1"
    printf '</div><p>関連記事</p></div>'
  } > "$2"
}
page "$WORK/root/data/bodies/$KEY.html" "$WORK/live/$KEY.html"

python3 - "$WORK/root/data/bodies/$KEY.html" "$WORK/changed_body.html" <<'PY'
src = open(__import__('sys').argv[1], encoding='utf-8').read()
open(__import__('sys').argv[2], 'w', encoding='utf-8').write(src.replace('</p>', '追記</p>', 1))
PY
mkdir -p "$WORK/live_changed"
page "$WORK/changed_body.html" "$WORK/live_changed/$KEY.html"

cat > "$WORK/bin/bsk" <<'STUB'
#!/usr/bin/env bash
printf '%s\n' "$*" >> "$STUB_CALLS"
case "$1" in
  sync) printf '{"observation_id":"o1"}\n' ;;
  open) printf '{"url":"%s"}\n' "$2" ;;
  evaluate)
    JS="${!#}"
    if printf '%s' "$JS" | grep -q 'draft_save'; then
      STATUS="${STUB_DRAFT_STATUS:-201}"
      RESULT="${STUB_DRAFT_RESULT:-true}"
      UPDATED="${STUB_DRAFT_UPDATED:-2026-01-01T00:00:00}"
      jq -cn --arg v "{\"status\":$STATUS,\"result\":$RESULT,\"updated_at\":\"$UPDATED\",\"raw\":\"\"}" '{value:$v}'
    elif printf '%s' "$JS" | grep -q '更新する'; then
      if [ "${STUB_PUBLISH_OK:-1}" = "1" ]; then
        jq -cn --arg v '{"ok":true,"clicked":"更新する"}' '{value:$v}'
      else
        jq -cn --arg v '{"ok":false,"reason":"button not found","buttons":[]}' '{value:$v}'
      fi
    else
      jq -cn --arg v '{"url":"https://note.com/","labels":1,"ta":1,"match":true}' '{value:$v}'
    fi
    ;;
  *) printf '{}\n' ;;
esac
STUB
chmod +x "$WORK/bin/bsk"

export PATH="$WORK/bin:$PATH"
export STUB_CALLS="$WORK/calls.log"
export STUB_DRAFT_STATUS STUB_DRAFT_RESULT STUB_DRAFT_UPDATED STUB_PUBLISH_OK

run() { bash "$WORK/root/tools/note_publish.sh" "$@"; }

echo "1) 引数エラー"
: > "$STUB_CALLS"
run
rc=$?
[ "$rc" -eq 2 ] && pass "引数なしで exit 2" || fail "exit $rc (expected 2)"
help="$(run --help 2>&1)"; rc=$?
[ "$rc" -eq 0 ] && pass "--help で exit 0" || fail "exit $rc (expected 0)"
printf '%s' "$help" | grep -q '使い方:' && pass "--help に使い方を出す" || fail "--help に使い方が無い"
printf '%s' "$help" | grep -q 'set -u' && fail "--help にコードが混ざる" || pass "--help はコードを出さない"
run --key "$KEY" --api-id "$API_ID" --body "$WORK/nope.html"
rc=$?
[ "$rc" -eq 2 ] && pass "存在しない body で exit 2" || fail "exit $rc (expected 2)"
run --key "$KEY" --api-id abc --body "$BODY"
rc=$?
[ "$rc" -eq 2 ] && pass "非数値 api-id で exit 2" || fail "exit $rc (expected 2)"
run --key nffffffffffff --api-id "$API_ID" --body "$BODY" --skip-validate --skip-draft --skip-publish --skip-check
rc=$?
[ "$rc" -eq 2 ] && pass "台帳に無いキー（タイトル未発見）で exit 2" || fail "exit $rc (expected 2)"

echo "2) 正常系（タイトルは data/articles.md から引く）"
: > "$STUB_CALLS"
unset STUB_DRAFT_STATUS STUB_DRAFT_RESULT STUB_DRAFT_UPDATED STUB_PUBLISH_OK
run --key "$KEY" --api-id "$API_ID" --body "$BODY" --live-dir "$WORK/live" --browser custom
rc=$?
[ "$rc" -eq 0 ] && pass "exit 0" || fail "exit $rc (expected 0)"
grep -q -- '--browser custom' "$STUB_CALLS" && pass "browser を引き継ぐ" || fail "browser 未指定"
grep -q 'note.com' "$STUB_CALLS" && pass "note.com を開く" || fail "note.com 未オープン"
grep -q 'draft_save' "$STUB_CALLS" && pass "draft_save を実行" || fail "draft_save 未実行"
grep -q '更新する' "$STUB_CALLS" && pass "公開ボタン操作を実行" || fail "publish 未実行"

echo "3) NOTE_PUBLISH_BROWSER 環境変数"
: > "$STUB_CALLS"
NOTE_PUBLISH_BROWSER=envbrowser run --key "$KEY" --api-id "$API_ID" --body "$BODY" \
  --skip-check
rc=$?
[ "$rc" -eq 0 ] && pass "exit 0" || fail "exit $rc (expected 0)"
grep -q -- '--browser envbrowser' "$STUB_CALLS" && pass "環境変数の browser を使う" || fail "環境変数 browser 未反映"

echo "4) スキップフラグ（bsk を呼ばない）"
: > "$STUB_CALLS"
run --key "$KEY" --api-id "$API_ID" --body "$BODY" \
  --skip-validate --skip-draft --skip-publish --skip-check
rc=$?
[ "$rc" -eq 0 ] && pass "exit 0" || fail "exit $rc (expected 0)"
[ ! -s "$STUB_CALLS" ] && pass "bsk 呼び出しなし" || fail "スキップしたのに bsk を呼んだ"

echo "5) --strict（ラベル内（PR）は default で通り、strict で落ちる）"
: > "$STUB_CALLS"
run --key "$KEY" --api-id "$API_ID" --body "$STRICT_BODY" --strict \
  --skip-draft --skip-publish --skip-check
rc=$?
[ "$rc" -eq 1 ] && pass "strict で exit 1" || fail "exit $rc (expected 1)"
: > "$STUB_CALLS"
run --key "$KEY" --api-id "$API_ID" --body "$STRICT_BODY" \
  --skip-draft --skip-publish --skip-check
rc=$?
[ "$rc" -eq 0 ] && pass "default で exit 0" || fail "exit $rc (expected 0)"

echo "6) draft_save が HTTP 400 なら exit 1"
: > "$STUB_CALLS"
STUB_DRAFT_STATUS=400 run --key "$KEY" --api-id "$API_ID" --body "$BODY" \
  --skip-publish --skip-check
rc=$?
[ "$rc" -eq 1 ] && pass "exit 1" || fail "exit $rc (expected 1)"

echo "7) 「更新する」ボタンが見つからなければ exit 1"
: > "$STUB_CALLS"
STUB_PUBLISH_OK=0 run --key "$KEY" --api-id "$API_ID" --body "$BODY" \
  --skip-draft --skip-check
rc=$?
[ "$rc" -eq 1 ] && pass "exit 1" || fail "exit $rc (expected 1)"

echo "8) check_live_bodies が不一致なら exit 1"
: > "$STUB_CALLS"
unset STUB_DRAFT_STATUS STUB_PUBLISH_OK
run --key "$KEY" --api-id "$API_ID" --body "$BODY" --live-dir "$WORK/live_changed"
rc=$?
[ "$rc" -eq 1 ] && pass "exit 1" || fail "exit $rc (expected 1)"

echo "9) --skip-check なら live 不一致でも exit 0"
: > "$STUB_CALLS"
run --key "$KEY" --api-id "$API_ID" --body "$BODY" --live-dir "$WORK/live_changed" --skip-check
rc=$?
[ "$rc" -eq 0 ] && pass "exit 0" || fail "exit $rc (expected 0)"

echo
if [ "$FAIL" -eq 0 ]; then echo "note_publish_test: ALL PASS"; exit 0; fi
echo "note_publish_test: $FAIL failure(s)"; exit 1
