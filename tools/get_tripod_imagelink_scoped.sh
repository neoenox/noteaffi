#!/usr/bin/env bash
# Fetch an official Rakuten affiliate image+text link for the tripod article.
# Usage: bash tools/get_tripod_imagelink_scoped.sh NAME ME_ID ITEM_ID EXPECTED_ITEM_URL
# Uses a dedicated `tripimg` scope; never touches other sessions.
set -u

NAME="$1"
ME="$2"
ITEM="$3"
EXPECTED="$4"
SCOPE=tripimg
BROWSER=133d3412
ROOT="E:/noteaffi"
LOGDIR="$ROOT/tools/_miclink"
mkdir -p "$LOGDIR"
LOG="$LOGDIR/tripimg_${NAME}.log"
URL="https://affiliate.rakuten.co.jp/link/pc/item?type=item&me_id=${ME}&item_id=${ITEM}"
OUTFILE="$ROOT/data/tripod_imagelink_${NAME}.html"

log() {
  printf '%s %s\n' "$(date -Iseconds)" "$*" | tee -a "$LOG"
}

BSK_ARGS=(--scope "$SCOPE")
if [ -n "${TRIPIMG_SESSION:-}" ]; then BSK_ARGS+=(--session "$TRIPIMG_SESSION"); fi

obs() {
  BSK_AUTO_START=0 bsk sync "${BSK_ARGS[@]}" --json --max-tokens 200 2>/dev/null | jq -r '.observation_id // empty'
}

ev() {
  local o
  o="$(obs)"
  [ -n "$o" ] || return 1
  BSK_AUTO_START=0 bsk evaluate "${BSK_ARGS[@]}" --observation "$o" --json -- "$1" 2>/dev/null
}

log "START name=$NAME me=$ME item=$ITEM url=$URL expected=$EXPECTED"
open_obs="$(obs)"
open_args=(open "$URL" --scope "$SCOPE" --browser "$BROWSER" --json --max-tokens 200)
if [ -n "${TRIPIMG_SESSION:-}" ]; then open_args+=(--session "$TRIPIMG_SESSION"); fi
if [ -n "$open_obs" ]; then open_args+=(--observation "$open_obs"); fi
open_out="$(BSK_AUTO_START=0 bsk "${open_args[@]}" 2>&1)"
open_url="$(printf '%s' "$open_out" | jq -r '.url // empty' 2>/dev/null)"
log "OPEN url=$open_url"
if [ "$open_url" != "$URL" ]; then
  log "RESULT OPEN_FAIL raw=$(printf '%s' "$open_out" | head -c 600)"
  exit 1
fi

rendered=0
for i in $(seq 1 45); do
  res="$(ev '(function(){var t=document.getElementById("codebox");var v=t?(t.value||""):"";return JSON.stringify({url:location.href,labels:document.querySelectorAll("label.btn").length,ta:v.length,body:(document.body.innerText||"").slice(0,300)});})()')"
  val="$(printf '%s' "$res" | jq -r '.value // empty' 2>/dev/null)"
  if [ -n "$val" ]; then
    state="$(printf '%s' "$val" | jq -c . 2>/dev/null)"
    log "POLL $i $state"
    page_url="$(printf '%s' "$val" | jq -r '.url // empty')"
    labels="$(printf '%s' "$val" | jq -r '.labels // 0')"
    ta="$(printf '%s' "$val" | jq -r '.ta // 0')"
    if [ "$page_url" = "$URL" ] && [ "${labels:-0}" -gt 0 ] && [ "${ta:-0}" -gt 500 ]; then rendered=1; break; fi
  else
    log "POLL $i no-evaluation $(printf '%s' "$res" | head -c 300)"
  fi
  sleep 6
done

if [ "$rendered" -ne 1 ]; then
  log "RESULT RENDER_FAIL attempts=$i"
  exit 1
fi

o="$(obs)"
click_out="$(BSK_AUTO_START=0 bsk click 'label[for="view_type_picttext"]' "${BSK_ARGS[@]}" --observation "$o" --json 2>&1)"
log "CLICK picttext $(printf '%s' "$click_out" | jq -c '{ok,error,action}' 2>/dev/null || printf '%s' "$click_out" | head -c 300)"

get_js="(function(){var ts=document.querySelectorAll(\"textarea\");for(var i=0;i<ts.length;i++){var v=ts[i].value||\"\";if(v.indexOf(\"hb.afl.rakuten.co.jp\")>=0&&v.indexOf(\"<table\")>=0&&v.indexOf(\"link_type=picttext\")>=0&&v.indexOf(encodeURIComponent(\"$EXPECTED\"))>=0){return JSON.stringify({ok:true,html:v});}}return JSON.stringify({ok:false,url:location.href,body:(document.body.innerText||\"\").slice(0,500),ta:[].map.call(ts,function(t){return (t.value||\"\").length})});})()"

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
    log "GET $i $(printf '%s' "$val" | jq -c .)"
  else
    log "GET $i no-evaluation $(printf '%s' "$res" | head -c 300)"
  fi
  sleep 3
done

if [ -n "$html" ]; then
  printf '%s' "$html" > "$OUTFILE"
  log "RESULT OK bytes=$(wc -c < "$OUTFILE")"
  exit 0
fi

log "RESULT HTML_FAIL attempts=$i"
exit 1
