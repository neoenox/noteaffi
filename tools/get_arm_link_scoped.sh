#!/usr/bin/env bash
# Fetch a Rakuten affiliate TEXT link from the official UI in a dedicated `armlink` scope.
# Usage: bash tools/get_arm_link_scoped.sh NAME ME_ID ITEM_ID EXPECTED_ITEM_URL
set -u

NAME="$1"; ME="$2"; ITEM="$3"; EXPECTED="$4"
SCOPE=armlink; BROWSER=133d3412; ROOT="E:/noteaffi"
LOGDIR="$ROOT/tools/_miclink"; mkdir -p "$LOGDIR"
BROWSER="${ARM_BROWSER:-133d3412}"
LOG="$LOGDIR/armlink_${NAME}.log"
URL="https://affiliate.rakuten.co.jp/link/pc/item?type=item&me_id=${ME}&item_id=${ITEM}"
OUTFILE="$ROOT/data/arm_link_${NAME}.json"

log() { printf '%s %s\n' "$(date -Iseconds)" "$*" | tee -a "$LOG"; }
BSK_ARGS=(--scope "$SCOPE")
if [ -n "${ARMLINK_SESSION:-}" ]; then BSK_ARGS+=(--session "$ARMLINK_SESSION"); fi
obs() { BSK_AUTO_START=0 bsk sync "${BSK_ARGS[@]}" --json --max-tokens 200 2>/dev/null | jq -r '.observation_id // empty'; }
ev() { local o; o="$(obs)"; [ -n "$o" ] || return 1; BSK_AUTO_START=0 bsk evaluate "${BSK_ARGS[@]}" --observation "$o" --json -- "$1" 2>/dev/null; }

open_base=(open "$URL" --scope "$SCOPE" --browser "$BROWSER" --json --max-tokens 200)
if [ -n "${ARMLINK_SESSION:-}" ]; then open_base+=(--session "$ARMLINK_SESSION"); fi
log "START name=$NAME me=$ME item=$ITEM expected=$EXPECTED"
open_out=""
open_url=""
for attempt in 1 2 3; do
  BSK_AUTO_START=0 bsk cooperate sync --settle "${BSK_ARGS[@]}" --json >/dev/null 2>&1 || true
  sleep 5
  o="$(obs)"
  open_args=("${open_base[@]}")
  [ -n "$o" ] && open_args+=(--observation "$o")
  open_out="$(BSK_AUTO_START=0 bsk "${open_args[@]}" 2>&1)"
  open_url="$(printf '%s' "$open_out" | jq -r '.url // empty' 2>/dev/null)"
  [ "$open_url" = "$URL" ] && break
  log "OPEN_RETRY $attempt url=$open_url"
done
log "OPEN url=$open_url"
if [ "$open_url" != "$URL" ]; then log "RESULT OPEN_FAIL raw=$(printf '%s' "$open_out" | head -c 600)"; exit 1; fi

rendered=0
for i in $(seq 1 45); do
  probe="(function(){var ts=document.querySelectorAll('textarea');var v=ts.length?ts[ts.length-1].value||'':'';return JSON.stringify({url:location.href,labels:document.querySelectorAll('label.btn').length,ta:v.length,match:v.indexOf(encodeURIComponent('$EXPECTED'))>=0});})()"
  res="$(ev "$probe")"; val="$(printf '%s' "$res" | jq -r '.value // empty' 2>/dev/null)"
  if [ -n "$val" ]; then
    [ "$(( i % 5 ))" -eq 1 ] && log "POLL $i $(printf '%s' "$val" | jq -c .)"
    page_url="$(printf '%s' "$val" | jq -r '.url // empty')"
    labels="$(printf '%s' "$val" | jq -r '.labels // 0')"
    ta="$(printf '%s' "$val" | jq -r '.ta // 0')"
    match="$(printf '%s' "$val" | jq -r '.match // false')"
    if [ "$page_url" = "$URL" ] && [ "${labels:-0}" -gt 0 ] && [ "${ta:-0}" -gt 500 ] && [ "$match" = "true" ]; then rendered=1; break; fi
  fi
  sleep 6
done
if [ "$rendered" -ne 1 ]; then log "RESULT RENDER_FAIL attempts=$i"; exit 1; fi

o="$(obs)"
click_out="$(BSK_AUTO_START=0 bsk click 'label[for="view_type_text"]' "${BSK_ARGS[@]}" --observation "$o" --json 2>&1)"
log "CLICK text $(printf '%s' "$click_out" | jq -c '{ok,used_selector,error}' 2>/dev/null || printf '%s' "$click_out" | head -c 300)"

get_js="$(cat "$ROOT/tools/getlink.js")"; obj=""
for i in $(seq 1 12); do
  res="$(ev "$get_js")"; val="$(printf '%s' "$res" | jq -r '.value // empty' 2>/dev/null)"
  if [ -n "$val" ]; then
    cand="$(printf '%s' "$val" | jq -c . 2>/dev/null)"
    u="$(printf '%s' "$cand" | jq -r '.url // empty')"
    if printf '%s' "$u" | grep -q 'hb.afl.rakuten.co.jp' && printf '%s' "$u" | grep -q 'link_type=text' && printf '%s' "$u" | grep -Fq "$(printf '%s' "$EXPECTED" | jq -sRr @uri)"; then obj="$cand"; break; fi
  fi
  sleep 3
done
if [ -n "$obj" ]; then printf '%s' "$obj" | jq '{url, html, error}' > "$OUTFILE"; log "RESULT OK bytes=$(wc -c < "$OUTFILE")"; exit 0; fi
log "RESULT LINK_FAIL attempts=$i"; exit 1
