#!/usr/bin/env bash
# Fetch a Rakuten affiliate TEXT link from the official UI in a dedicated `triplink` scope.
# Usage: bash tools/get_tripod_link_scoped.sh NAME ME_ID ITEM_ID EXPECTED_ITEM_URL
# This script never closes sessions; it only uses the `triplink` scope.
set -u

NAME="$1"
ME="$2"
ITEM="$3"
EXPECTED="$4"
SCOPE=triplink
BROWSER=133d3412
ROOT="E:/noteaffi"
LOGDIR="$ROOT/tools/_miclink"
mkdir -p "$LOGDIR"
LOG="$LOGDIR/triplink_${NAME}.log"
URL="https://affiliate.rakuten.co.jp/link/pc/item?type=item&me_id=${ME}&item_id=${ITEM}"
OUTFILE="$ROOT/data/tripod_link_${NAME}.json"

log() {
  printf '%s %s\n' "$(date -Iseconds)" "$*" | tee -a "$LOG"
}

BSK_ARGS=(--scope "$SCOPE")
if [ -n "${TRIPLINK_SESSION:-}" ]; then BSK_ARGS+=(--session "$TRIPLINK_SESSION"); fi

obs() {
  BSK_AUTO_START=0 bsk sync "${BSK_ARGS[@]}" --json --max-tokens 200 2>/dev/null | jq -r '.observation_id // empty'
}

ev() {
  local o
  o="$(obs)"
  [ -n "$o" ] || return 1
  BSK_AUTO_START=0 bsk evaluate "${BSK_ARGS[@]}" --observation "$o" --json -- "$1" 2>/dev/null
}

open_args=(open "$URL" --scope "$SCOPE" --browser "$BROWSER" --json --max-tokens 200)
if [ -n "${TRIPLINK_SESSION:-}" ]; then open_args+=(--session "$TRIPLINK_SESSION"); fi
open_obs="$(obs)"
if [ -n "$open_obs" ]; then open_args+=(--observation "$open_obs"); fi

log "START name=$NAME me=$ME item=$ITEM expected=$EXPECTED"
open_out="$(BSK_AUTO_START=0 bsk "${open_args[@]}" 2>&1)"
open_url="$(printf '%s' "$open_out" | jq -r '.url // empty' 2>/dev/null)"
log "OPEN url=$open_url"
if [ "$open_url" != "$URL" ]; then
  log "RESULT OPEN_FAIL raw=$(printf '%s' "$open_out" | head -c 600)"
  exit 1
fi

# The Vue application can take ~100 seconds to mount on this site.
rendered=0
for i in $(seq 1 45); do
  probe="(function(){var ts=document.querySelectorAll('textarea');var v=ts.length?ts[ts.length-1].value||'':'';return JSON.stringify({url:location.href,labels:document.querySelectorAll('label.btn').length,ta:v.length,match:v.indexOf(encodeURIComponent('$EXPECTED'))>=0});})()"
  res="$(ev "$probe")"
  val="$(printf '%s' "$res" | jq -r '.value // empty' 2>/dev/null)"
  if [ -n "$val" ]; then
    state="$(printf '%s' "$val" | jq -c .)"
    if [ "$(( i % 5 ))" -eq 1 ] || [ "$i" -eq 45 ]; then log "POLL $i $state"; fi
    page_url="$(printf '%s' "$val" | jq -r '.url // empty')"
    labels="$(printf '%s' "$val" | jq -r '.labels // 0')"
    ta="$(printf '%s' "$val" | jq -r '.ta // 0')"
    match="$(printf '%s' "$val" | jq -r '.match // false')"
    if [ "$page_url" = "$URL" ] && [ "${labels:-0}" -gt 0 ] && [ "${ta:-0}" -gt 500 ] && [ "$match" = "true" ]; then
      rendered=1
      break
    fi
  fi
  sleep 6
done

if [ "$rendered" -ne 1 ]; then
  log "RESULT RENDER_FAIL attempts=$i"
  exit 1
fi

o="$(obs)"
click_out="$(BSK_AUTO_START=0 bsk click 'label[for="view_type_text"]' "${BSK_ARGS[@]}" --observation "$o" --json 2>&1)"
log "CLICK text $(printf '%s' "$click_out" | jq -c '{ok,used_selector,error}' 2>/dev/null || printf '%s' "$click_out" | head -c 300)"

get_js="$(cat "$ROOT/tools/getlink.js")"
obj=""
for i in $(seq 1 12); do
  res="$(ev "$get_js")"
  val="$(printf '%s' "$res" | jq -r '.value // empty' 2>/dev/null)"
  if [ -n "$val" ]; then
    cand="$(printf '%s' "$val" | jq -c . 2>/dev/null)"
    u="$(printf '%s' "$cand" | jq -r '.url // empty')"
    if printf '%s' "$u" | grep -q 'hb.afl.rakuten.co.jp' &&
       printf '%s' "$u" | grep -q 'link_type=text' &&
       printf '%s' "$u" | grep -Fq "$(printf '%s' "$EXPECTED" | jq -sRr @uri)"; then
      obj="$cand"
      break
    fi
    if [ "$(( i % 3 ))" -eq 1 ]; then log "GET $i $(printf '%s' "$cand" | head -c 300)"; fi
  fi
  sleep 3
done

if [ -n "$obj" ]; then
  printf '%s' "$obj" | jq '{url, html, error}' > "$OUTFILE"
  log "RESULT OK bytes=$(wc -c < "$OUTFILE") url=$(jq -r '.url' "$OUTFILE")"
  exit 0
fi

log "RESULT LINK_FAIL attempts=$i"
exit 1
