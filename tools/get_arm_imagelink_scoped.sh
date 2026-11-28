#!/usr/bin/env bash
# Fetch a Rakuten affiliate image+text link from the official UI in a dedicated `armimg` scope.
# Usage: bash tools/get_arm_imagelink_scoped.sh NAME ME_ID ITEM_ID EXPECTED_ITEM_URL
set -u

NAME="$1"; ME="$2"; ITEM="$3"; EXPECTED="$4"
SCOPE=armimg; BROWSER=133d3412; ROOT="E:/noteaffi"
LOGDIR="$ROOT/tools/_miclink"; mkdir -p "$LOGDIR"
BROWSER="${ARM_IMG_BROWSER:-133d3412}"
LOG="$LOGDIR/armimg_${NAME}.log"
URL="https://affiliate.rakuten.co.jp/link/pc/item?type=item&me_id=${ME}&item_id=${ITEM}"
OUTFILE="$ROOT/data/arm_imagelink_${NAME}.html"

log() { printf '%s %s\n' "$(date -Iseconds)" "$*" | tee -a "$LOG"; }
BSK_ARGS=(--scope "$SCOPE")
if [ -n "${ARMIMG_SESSION:-}" ]; then BSK_ARGS+=(--session "$ARMIMG_SESSION"); fi
obs() { BSK_AUTO_START=0 bsk sync "${BSK_ARGS[@]}" --json --max-tokens 200 2>/dev/null | jq -r '.observation_id // empty'; }
ev() { local o; o="$(obs)"; [ -n "$o" ] || return 1; BSK_AUTO_START=0 bsk evaluate "${BSK_ARGS[@]}" --observation "$o" --json -- "$1" 2>/dev/null; }

open_base=(open "$URL" --scope "$SCOPE" --browser "$BROWSER" --json --max-tokens 200)
if [ -n "${ARMIMG_SESSION:-}" ]; then open_base+=(--session "$ARMIMG_SESSION"); fi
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
click_out="$(BSK_AUTO_START=0 bsk click 'label[for="view_type_picttext"]' "${BSK_ARGS[@]}" --observation "$o" --json 2>&1)"
log "CLICK picttext $(printf '%s' "$click_out" | jq -c '{ok,used_selector,error}' 2>/dev/null || printf '%s' "$click_out" | head -c 300)"

get_js="(function(){var ts=document.querySelectorAll(\"textarea\");for(var i=0;i<ts.length;i++){var v=ts[i].value||\"\";if(v.indexOf(\"hb.afl.rakuten.co.jp\")>=0&&v.indexOf(\"<table\")>=0&&v.indexOf(\"link_type=picttext\")>=0&&v.indexOf(encodeURIComponent(\"$EXPECTED\"))>=0){return JSON.stringify({ok:true,html:v});}}return JSON.stringify({ok:false,url:location.href,ta:[].map.call(ts,function(t){return (t.value||\"\").length})});})()"
html=""
for i in $(seq 1 12); do
  res="$(ev "$get_js")"; val="$(printf '%s' "$res" | jq -r '.value // empty' 2>/dev/null)"
  if [ -n "$val" ]; then
    ok="$(printf '%s' "$val" | jq -r '.ok // false')"
    if [ "$ok" = "true" ]; then html="$(printf '%s' "$val" | jq -j '.html')"; break; fi
  fi
  sleep 3
done
if [ -n "$html" ]; then printf '%s' "$html" > "$OUTFILE"; log "RESULT OK bytes=$(wc -c < "$OUTFILE")"; exit 0; fi
log "RESULT HTML_FAIL attempts=$i"; exit 1
