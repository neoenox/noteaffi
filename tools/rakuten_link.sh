#!/usr/bin/env bash
# tools/rakuten_link.sh — 楽天アフィリエイトのテキストリンク／画像リンクを公式UIから取得する唯一の実装。
#
# 使い方:
#   bash tools/rakuten_link.sh --kind text  --scope light     --name VL49 --me 123 --item 456 --expected https://item.rakuten.co.jp/shop/item/
#   bash tools/rakuten_link.sh --kind image --scope mic       --name YETI --me 123 --item 456 --expected https://item.rakuten.co.jp/shop/item/
#
# 任意:
#   --session SES   既存の bsk セッション名（未指定ならスコープ既定のセッション）
#   --sc2id ID      計測ID（半角英数字）。公式UIで選び、生成物にIDが入らなければ exit 1
#   --out PATH      出力先（既定 data/<scope>_<kind>_<NAME>.(json|html)）
#   --log PATH      ログ（既定 tools/_miclink/<scope>_<NAME>.log）
#   --browser ID    bsk のブラウザID（既定 133d3412、環境変数 RAKUTEN_BROWSER でも可）
#
# 環境変数（通常は変更不要。テストで短縮する）:
#   NOTEAFFI_ROOT         リポジトリ根（既定: このスクリプトの親ディレクトリ）
#   RAKUTEN_BROWSER       ブラウザID
#   RAKUTEN_MAX_ATTEMPTS  描画待ちの最大ポーリング回数（既定 45）
#   RAKUTEN_POLL_SLEEP    描画待ちの間隔秒（既定 6）
#   RAKUTEN_OPEN_RETRY_SLEEP  open 再試行の間隔秒（既定 5）
#
# 終了コード: 0 成功 / 1 取得失敗（計測IDが入らなかった場合も 1） / 2 引数エラー
# 仕様の正本: docs/IMPLEMENTATION_MAP.md
set -u

KIND=""
SCOPE=""
SC2ID=""
SESSION=""
NAME=""
ME=""
ITEM=""
EXPECTED=""
OUT=""
LOGFILE=""
BROWSER="${RAKUTEN_BROWSER:-133d3412}"
ROOT="${NOTEAFFI_ROOT:-$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)}"
MAX_ATTEMPTS="${RAKUTEN_MAX_ATTEMPTS:-45}"
POLL_SLEEP="${RAKUTEN_POLL_SLEEP:-6}"
OPEN_RETRY_SLEEP="${RAKUTEN_OPEN_RETRY_SLEEP:-5}"

usage() {
  sed -n '2,23p' "${BASH_SOURCE[0]}" | sed 's/^# \{0,1\}//'
  exit 2
}

while [ $# -gt 0 ]; do
  case "$1" in
    --kind) KIND="${2:-}"; shift 2 ;;
    --scope) SCOPE="${2:-}"; shift 2 ;;
    --session) SESSION="${2:-}"; shift 2 ;;
    --sc2id) SC2ID="${2:-}"; shift 2 ;;
    --name) NAME="${2:-}"; shift 2 ;;
    --me) ME="${2:-}"; shift 2 ;;
    --item) ITEM="${2:-}"; shift 2 ;;
    --expected) EXPECTED="${2:-}"; shift 2 ;;
    --out) OUT="${2:-}"; shift 2 ;;
    --log) LOGFILE="${2:-}"; shift 2 ;;
    --browser) BROWSER="${2:-}"; shift 2 ;;
    -h|--help) usage ;;
    *) echo "unknown argument: $1" >&2; usage ;;
  esac
done

[ "$KIND" = "text" ] || [ "$KIND" = "image" ] || { echo "--kind must be text or image" >&2; exit 2; }
[ -n "$SCOPE" ] || { echo "--scope is required" >&2; exit 2; }
[ -n "$NAME" ] || { echo "--name is required" >&2; exit 2; }
[ -n "$ME" ] || { echo "--me is required" >&2; exit 2; }
[ -n "$ITEM" ] || { echo "--item is required" >&2; exit 2; }
[ -n "$EXPECTED" ] || { echo "--expected is required" >&2; exit 2; }
if [ -n "$SC2ID" ]; then
  case "$SC2ID" in
    *[!A-Za-z0-9]*) echo "--sc2id must be alphanumeric (半角英数字): $SC2ID" >&2; exit 2 ;;
  esac
fi

if [ "$KIND" = "text" ]; then
  EXT=json
else
  EXT=html
fi
[ -n "$OUT" ] || OUT="$ROOT/data/${SCOPE}_${KIND}_${NAME}.${EXT}"
[ -n "$LOGFILE" ] || LOGFILE="$ROOT/tools/_miclink/${SCOPE}_${NAME}.log"
mkdir -p "$(dirname "$LOGFILE")" "$(dirname "$OUT")"

URL="https://affiliate.rakuten.co.jp/link/pc/item?type=item&me_id=${ME}&item_id=${ITEM}"
EXPECTED_ENC="$(printf '%s' "$EXPECTED" | jq -sRr @uri)"

BSK_ARGS=(--scope "$SCOPE")
if [ -n "$SESSION" ]; then BSK_ARGS+=(--session "$SESSION"); fi

log() { printf '%s %s\n' "$(date -Iseconds)" "$*" | tee -a "$LOGFILE"; }
obs() { BSK_AUTO_START=0 bsk sync "${BSK_ARGS[@]}" --json --max-tokens 200 2>/dev/null | jq -r '.observation_id // empty'; }
ev() {
  local o
  o="$(obs)"
  [ -n "$o" ] || return 1
  BSK_AUTO_START=0 bsk evaluate "${BSK_ARGS[@]}" --observation "$o" --json -- "$1" 2>/dev/null
}

log "START kind=$KIND scope=$SCOPE name=$NAME me=$ME item=$ITEM sc2id=${SC2ID:-none} expected=$EXPECTED"
log "OUT $OUT"

# --- 1. ページを開く（最大3回。Vue のマウントが遅いため cooperate sync で待つ） ---
open_base=(open "$URL" --scope "$SCOPE" --browser "$BROWSER" --json --max-tokens 200)
if [ -n "$SESSION" ]; then open_base+=(--session "$SESSION"); fi

open_out=""
open_url=""
for attempt in 1 2 3; do
  BSK_AUTO_START=0 bsk cooperate sync --settle "${BSK_ARGS[@]}" --json >/dev/null 2>&1 || true
  sleep "$OPEN_RETRY_SLEEP"
  o="$(obs)"
  open_args=("${open_base[@]}")
  [ -n "$o" ] && open_args+=(--observation "$o")
  open_out="$(BSK_AUTO_START=0 bsk "${open_args[@]}" 2>&1)"
  open_url="$(printf '%s' "$open_out" | jq -r '.url // empty' 2>/dev/null)"
  [ "$open_url" = "$URL" ] && break
  log "OPEN_RETRY $attempt url=$open_url"
done
log "OPEN url=$open_url"
if [ "$open_url" != "$URL" ]; then
  log "RESULT OPEN_FAIL raw=$(printf '%s' "$open_out" | head -c 600)"
  exit 1
fi

# --- 2. フォームが描画されるまで待つ（URL一致・ラベル有り・対象商品URLの一致） ---
rendered=0
probe="(function(){var ts=document.querySelectorAll('textarea');var v=ts.length?ts[ts.length-1].value||'':'';return JSON.stringify({url:location.href,labels:document.querySelectorAll('label.btn').length,ta:v.length,match:v.indexOf('$EXPECTED_ENC')>=0});})()"
for i in $(seq 1 "$MAX_ATTEMPTS"); do
  res="$(ev "$probe")"
  val="$(printf '%s' "$res" | jq -r '.value // empty' 2>/dev/null)"
  if [ -n "$val" ]; then
    [ "$(( i % 5 ))" -eq 1 ] && log "POLL $i $(printf '%s' "$val" | jq -c .)"
    page_url="$(printf '%s' "$val" | jq -r '.url // empty')"
    labels="$(printf '%s' "$val" | jq -r '.labels // 0')"
    ta="$(printf '%s' "$val" | jq -r '.ta // 0')"
    match="$(printf '%s' "$val" | jq -r '.match // false')"
    if [ "$page_url" = "$URL" ] && [ "${labels:-0}" -gt 0 ] && [ "${ta:-0}" -gt 500 ] && [ "$match" = "true" ]; then
      rendered=1
      break
    fi
  fi
  sleep "$POLL_SLEEP"
done
if [ "$rendered" -ne 1 ]; then
  log "RESULT RENDER_FAIL attempts=$i"
  exit 1
fi

# --- 2.5. 計測IDを選ぶ（--sc2id 指定時のみ） ---
# 計測IDは楽天のリンク作成画面で選ぶもので、取得したURLに後付けして作らない（形式が未検証のため）。
# 選べたかどうかは生成物で判定する（下の sc2id_ok）。入っていなければ取得失敗にする。
sc2id_ok() {
  [ -z "$SC2ID" ] && return 0
  printf '%s' "$1" | grep -Fq "sc2id=${SC2ID}" && return 0
  printf '%s' "$1" | grep -Fiq "sc2id%3D${SC2ID}"
}

if [ -n "$SC2ID" ]; then
  sel_val="$(ev "$(sed "s/__SC2ID__/$SC2ID/g" "$ROOT/tools/set_sc2id.js")" | jq -r '.value // empty' 2>/dev/null)"
  log "SC2ID_SET $(printf '%s' "$sel_val" | jq -c '{ok,how,reason}' 2>/dev/null || printf '%s' "$sel_val" | head -c 300)"
fi

# --- 3. 表示形式を切り替える ---
if [ "$KIND" = "text" ]; then
  SELECTOR='label[for="view_type_text"]'
  WANT='link_type=text'
else
  SELECTOR='label[for="view_type_picttext"]'
  WANT='link_type=picttext'
fi
o="$(obs)"
click_out="$(BSK_AUTO_START=0 bsk click "$SELECTOR" "${BSK_ARGS[@]}" --observation "$o" --json 2>&1)"
log "CLICK $KIND $(printf '%s' "$click_out" | jq -c '{ok,used_selector,error}' 2>/dev/null || printf '%s' "$click_out" | head -c 300)"

# --- 4. 生成結果を取り出す ---
if [ "$KIND" = "text" ]; then
  get_js="$(cat "$ROOT/tools/getlink.js")"
  obj=""
  for i in $(seq 1 12); do
    res="$(ev "$get_js")"
    val="$(printf '%s' "$res" | jq -r '.value // empty' 2>/dev/null)"
    if [ -n "$val" ]; then
      cand="$(printf '%s' "$val" | jq -c . 2>/dev/null)"
      u="$(printf '%s' "$cand" | jq -r '.url // empty')"
      if printf '%s' "$u" | grep -q 'hb.afl.rakuten.co.jp' &&
         printf '%s' "$u" | grep -q "$WANT" &&
         printf '%s' "$u" | grep -Fq "$EXPECTED_ENC" &&
         sc2id_ok "$u"; then
        obj="$cand"
        break
      fi
      [ "$(( i % 3 ))" -eq 1 ] && log "GET $i $(printf '%s' "$cand" | head -c 300)"
    fi
    sleep 3
  done
  if [ -z "$obj" ]; then
    log "RESULT LINK_FAIL attempts=$i${SC2ID:+ sc2id=$SC2ID（画面で選べていないか、生成物にIDが入っていない）}"
    exit 1
  fi
  printf '%s' "$obj" | jq '{url, html, error}' > "$OUT"
  log "RESULT OK bytes=$(wc -c < "$OUT") url=$(jq -r '.url' "$OUT")"
  exit 0
fi

# 画像リンクは HTML 断片で返る
get_js="(function(){var ts=document.querySelectorAll(\"textarea\");for(var i=0;i<ts.length;i++){var v=ts[i].value||\"\";if(v.indexOf(\"hb.afl.rakuten.co.jp\")>=0&&v.indexOf(\"<table\")>=0&&v.indexOf(\"link_type=picttext\")>=0&&v.indexOf(\"$EXPECTED_ENC\")>=0){return JSON.stringify({ok:true,html:v});}}return JSON.stringify({ok:false,url:location.href,ta:[].map.call(ts,function(t){return (t.value||\"\").length})});})()"
html=""
for i in $(seq 1 12); do
  res="$(ev "$get_js")"
  val="$(printf '%s' "$res" | jq -r '.value // empty' 2>/dev/null)"
  if [ -n "$val" ]; then
    ok="$(printf '%s' "$val" | jq -r '.ok // false')"
    if [ "$ok" = "true" ]; then
      html="$(printf '%s' "$val" | jq -j '.html')"
      break
    fi
    log "GET $i $(printf '%s' "$val" | jq -c . | head -c 300)"
  fi
  sleep 3
done
if [ -n "$html" ] && [ -n "$SC2ID" ]; then
  hrefs="$(printf '%s' "$html" | grep -o 'href="[^"]*hb\.afl\.rakuten\.co\.jp[^"]*"')"
  total="$(printf '%s\n' "$hrefs" | grep -c .)"
  with_id="$(printf '%s\n' "$hrefs" | grep -Eic "sc2id=${SC2ID}|sc2id%3D${SC2ID}")"
  if [ "$total" -eq 0 ] || [ "$with_id" -ne "$total" ]; then
    log "RESULT SC2ID_FAIL image id=$SC2ID hrefs=$total with_id=$with_id"
    exit 1
  fi
  log "SC2ID OK image id=$SC2ID hrefs=$total"
fi
if [ -n "$html" ]; then
  printf '%s' "$html" > "$OUT"
  log "RESULT OK bytes=$(wc -c < "$OUT")"
  exit 0
fi
log "RESULT HTML_FAIL attempts=$i"
exit 1
