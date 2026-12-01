#!/usr/bin/env bash
# tools/note_publish.sh — note への反映（draft_save → 公開「更新する」 → 公開ページとの突き合わせ）を
# 1コマンドにまとめた半自動ラッパー。人手のコピペ・画面操作を減らす。
#
# 使い方:
#   bash tools/note_publish.sh --key KEY --api-id ID --body FILE [--title TITLE] [--live-dir DIR]
#                              [--browser ID] [--strict] [--skip-validate] [--skip-draft]
#                              [--skip-publish] [--skip-check]
#
#   --key KEY          記事の note キー（例 n68dfb8b64bd7）。data/articles.md のキー
#   --api-id ID        数値 ID（例 193435831）。draft_save?id=<ID> に使う。キーと取り違えないこと
#   --body FILE        反映する本文 HTML（公開本文の控えになるファイル）
#   --title TITLE      保存するタイトル。省略時は data/articles.md の1列目から引く
#   --live-dir DIR     check_live_bodies 用の保存済み公開ページのディレクトリ（ネットワーク不要）
#   --browser ID       bsk のブラウザ ID（既定 133d3412、環境変数 NOTE_PUBLISH_BROWSER でも可）
#   --strict           本文チェックを --strict で走らせる（新規記事向け）
#   --skip-validate    本文チェックを飛ばす（非推奨）
#   --skip-draft       draft_save を飛ばす（控えだけ更新したとき用）
#   --skip-publish     公開画面の「更新する」を飛ばす（draft_save だけ確認したいとき）
#   --skip-check       check_live_bodies を飛ばす
#
# 終了コード: 0 成功 / 1 いずれかの段階が失敗 / 2 引数エラー
# 前提: ブラウザ (bsk) が note.com にログイン済みであること。クラウドシェルには bsk が無いので
#       ログイン済みブラウザのある環境で実行する（AGENTS.md「実行環境」）。
set -u

KEY=""
API_ID=""
BODY=""
TITLE=""
LIVE_DIR=""
BROWSER="${NOTE_PUBLISH_BROWSER:-133d3412}"
STRICT=0
SKIP_VALIDATE=0
SKIP_DRAFT=0
SKIP_PUBLISH=0
SKIP_CHECK=0

usage() {
  # 先頭のコメントブロックだけを出す（本文のコードは出さない）
  awk 'NR > 1 && /^#/ { sub(/^# ?/, ""); print; next } NR > 1 { exit }' "${BASH_SOURCE[0]}"
  exit "${1:-2}"
}

while [ $# -gt 0 ]; do
  case "$1" in
    --key) KEY="${2:-}"; shift 2 ;;
    --api-id) API_ID="${2:-}"; shift 2 ;;
    --body) BODY="${2:-}"; shift 2 ;;
    --title) TITLE="${2:-}"; shift 2 ;;
    --live-dir) LIVE_DIR="${2:-}"; shift 2 ;;
    --browser) BROWSER="${2:-}"; shift 2 ;;
    --strict) STRICT=1; shift ;;
    --skip-validate) SKIP_VALIDATE=1; shift ;;
    --skip-draft) SKIP_DRAFT=1; shift ;;
    --skip-publish) SKIP_PUBLISH=1; shift ;;
    --skip-check) SKIP_CHECK=1; shift ;;
    -h|--help) usage 0 ;;
    *) echo "unknown argument: $1" >&2; usage ;;
  esac
done

[ -n "$KEY" ] || { echo "ERROR: --key is required" >&2; exit 2; }
[ -n "$API_ID" ] || { echo "ERROR: --api-id is required" >&2; exit 2; }
[ -n "$BODY" ] || { echo "ERROR: --body is required" >&2; exit 2; }
[ -f "$BODY" ] || { echo "ERROR: body file not found: $BODY" >&2; exit 2; }
case "$API_ID" in *[!0-9]*) echo "ERROR: --api-id must be numeric: $API_ID" >&2; exit 2 ;; esac

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

BSK_ARGS=(--browser "$BROWSER")
log() { printf '%s %s\n' "$(date -Iseconds 2>/dev/null || date)" "$*" >&2; }
fail() { log "FAIL $*"; exit 1; }

# note.com のページで JS を評価する（現在の観測を取ってから evaluate する）
obs() { BSK_AUTO_START=0 bsk sync "${BSK_ARGS[@]}" --json --max-tokens 200 2>/dev/null | jq -r '.observation_id // empty'; }
ev() {
  local o
  o="$(obs)"
  [ -n "$o" ] || return 1
  BSK_AUTO_START=0 bsk evaluate "${BSK_ARGS[@]}" --observation "$o" --json -- "$1" 2>/dev/null
}

# --- 0. タイトルを引く（未指定なら data/articles.md の1列目） ---
if [ -z "$TITLE" ]; then
  TITLE="$(python3 - "$ROOT" "$KEY" <<'PY'
import sys, re
from pathlib import Path
root = Path(sys.argv[1])
key = sys.argv[2]
p = root / 'data' / 'articles.md'
if not p.exists():
    sys.exit(0)
for line in p.read_text(encoding='utf-8').splitlines():
    m = re.match(r'^\|\s*(.+?)\s*\|\s*`' + re.escape(key) + r'`\s*\|', line)
    if m:
        print(m.group(1).strip())
        break
PY
)"
fi
if [ -z "$TITLE" ]; then
  echo "ERROR: --title is required (and could not be found in data/articles.md for $KEY)" >&2
  exit 2
fi
log "KEY=$KEY API_ID=$API_ID TITLE=$TITLE BODY=$BODY"

# --- 1. 本文チェック ---
if [ "$SKIP_VALIDATE" -ne 1 ]; then
  log "STEP 1: validate_content"
  if [ "$STRICT" -eq 1 ]; then
    python3 "$ROOT/tools/validate_content.py" --strict "$BODY" || fail "validate_content (--strict) が不合格"
  else
    python3 "$ROOT/tools/validate_content.py" "$BODY" || fail "validate_content が不合格"
  fi
  log "validate: OK"
fi

# --- 2. draft_save（ブラウザの note.com オリジンから fetch） ---
if [ "$SKIP_DRAFT" -ne 1 ]; then
  log "STEP 2: draft_save"
  # 本文とタイトルを JSON で安全に埋め込んだ JS を組み立てる
  js="$(python3 - "$BODY" "$TITLE" "$API_ID" <<'PY'
import json, sys
from pathlib import Path
body = Path(sys.argv[1]).read_text(encoding='utf-8')
title = sys.argv[2]
api_id = sys.argv[3]
print(
    "(async () => {\n"
    "  const body = " + json.dumps(body, ensure_ascii=False) + ";\n"
    "  const name = " + json.dumps(title, ensure_ascii=False) + ";\n"
    "  const apiId = " + json.dumps(api_id) + ";\n"
    "  const res = await fetch('https://note.com/api/v1/text_notes/draft_save?id=' + encodeURIComponent(apiId) + '&is_temp_saved=false', {\n"
    "    method: 'POST',\n"
    "    credentials: 'include',\n"
    "    headers: {'Content-Type':'application/json','X-Requested-With':'XMLHttpRequest'},\n"
    "    body: JSON.stringify({body: body, body_length: body.replace(/<[^>]+>/g, '').length, name: name, index: false, is_lead_form: false})\n"
    "  });\n"
    "  const text = await res.text();\n"
    "  let j = null; try { j = JSON.parse(text); } catch (e) {}\n"
    "  return JSON.stringify({status: res.status, ok: res.ok, result: j && j.result, updated_at: j && j.updated_at, name: j && (j.name || j.title), raw: text.slice(0, 400)});\n"
    "})();"
)
PY
)"
  [ -n "$js" ] || fail "draft_save 用 JS の生成に失敗"

  # note.com オリジンに開いて Cookie を有効にする
  open_out="$(BSK_AUTO_START=0 bsk open "https://note.com/" "${BSK_ARGS[@]}" --json --max-tokens 200 2>&1)"
  open_url="$(printf '%s' "$open_out" | jq -r '.url // empty' 2>/dev/null)"
  log "open note.com: ${open_url:-?}"
  # URL が完全一致しなくても続行（cookie が乗ればよい）。ただし完全に別ドメインなら止める
  case "$open_url" in
    https://note.com*) ;;
    "") log "WARNING: open returned no url; continuing" ;;
    *) fail "note.com を開けなかった: $open_url" ;;
  esac

  res="$(ev "$js")"
  val="$(printf '%s' "$res" | jq -r '.value // empty' 2>/dev/null)"
  [ -n "$val" ] || fail "draft_save の応答が空"
  status="$(printf '%s' "$val" | jq -r '.status // 0')"
  result="$(printf '%s' "$val" | jq -r '.result // empty')"
  updated="$(printf '%s' "$val" | jq -r '.updated_at // empty')"
  raw="$(printf '%s' "$val" | jq -r '.raw // empty')"
  log "draft_save: status=$status result=$result updated_at=$updated"
  if [ "$status" != "200" ] && [ "$status" != "201" ]; then
    log "raw: $raw"
    fail "draft_save が失敗（HTTP $status）"
  fi
  if [ "$result" != "true" ]; then
    # result フィールドが無い実装もあるので、HTTP 2xx かつ updated_at があれば通す
    if [ -z "$updated" ]; then
      log "raw: $raw"
      fail "draft_save の result が true でない（result=$result）"
    fi
    log "WARNING: result フィールドが無い/非true だが updated_at があるので続行"
  fi
  log "draft_save: OK"
fi

# --- 3. 公開画面で「更新する」 ---
if [ "$SKIP_PUBLISH" -ne 1 ]; then
  log "STEP 3: publish (更新する)"
  pub_url="https://editor.note.com/notes/$KEY/publish/"
  open_out="$(BSK_AUTO_START=0 bsk open "$pub_url" "${BSK_ARGS[@]}" --json --max-tokens 200 2>&1)"
  open_url="$(printf '%s' "$open_out" | jq -r '.url // empty' 2>/dev/null)"
  log "open publish: ${open_url:-?}"
  case "$open_url" in
    *"$KEY"*) ;;
    "") log "WARNING: open returned no url; continuing" ;;
    *) fail "公開画面を開けなかった: $open_url" ;;
  esac

  click_js='(function(){var btns=Array.from(document.querySelectorAll("button"));var btn=btns.find(function(b){return (b.textContent||"").indexOf("更新する")>=0;});if(!btn){return JSON.stringify({ok:false,reason:"button not found",buttons:btns.map(function(b){return (b.textContent||"").trim().slice(0,40);})});}btn.click();return JSON.stringify({ok:true,clicked:(btn.textContent||"").trim()});})();'
  res="$(ev "$click_js")"
  val="$(printf '%s' "$res" | jq -r '.value // empty' 2>/dev/null)"
  [ -n "$val" ] || fail "公開ボタン操作の応答が空"
  ok="$(printf '%s' "$val" | jq -r '.ok // false')"
  reason="$(printf '%s' "$val" | jq -r '.reason // empty')"
  buttons="$(printf '%s' "$val" | jq -r '.buttons // [] | join(", ")' 2>/dev/null)"
  if [ "$ok" != "true" ]; then
    log "buttons: $buttons"
    fail "「更新する」ボタンが見つからない（$reason）"
  fi
  log "publish: clicked 「更新する」"
  # PUT が走るのを少し待つ
  sleep 2
fi

# --- 4. 公開ページと控えの突き合わせ ---
if [ "$SKIP_CHECK" -ne 1 ]; then
  log "STEP 4: check_live_bodies"
  if [ -n "$LIVE_DIR" ]; then
    python3 "$ROOT/tools/check_live_bodies.py" --only "$KEY" --live-dir "$LIVE_DIR" || fail "check_live_bodies が不一致"
  else
    python3 "$ROOT/tools/check_live_bodies.py" --only "$KEY" || fail "check_live_bodies が不一致"
  fi
  log "check_live_bodies: OK"
fi

log "DONE: all steps completed for $KEY"
exit 0
