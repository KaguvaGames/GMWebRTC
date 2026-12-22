#!/bin/bash
# Builds the GMWebRTC demo for HTML5 (Igor), serves it and runs it in headless Edge (Windows, Git Bash).
#   bash tools/web/run_web.sh [work folder]                 the self-test (plan_autotest.json)
#   PAIR=2 SIGNAL=<url> ROOM=<name> bash tools/web/run_web.sh   two browser pages, the pair test between them
#   PAIR=1 SIGNAL=<url> ROOM=<name> bash tools/web/run_web.sh   one page in the pair test (the other side is a game)
# BUILDONLY=1 and NOBUILD=1 do one half of it. The build uses GameNetworkingSockets/tools/html5_check/build_html5.ps1
# (Igor on a copy of the project).
set -u
ROOT="$(cd "$(dirname "$0")/../.." && pwd)"
WORK="${1:-$LOCALAPPDATA/Temp/gmx_gmwebrtc_web}"
WIN_WORK="$(cygpath -w "$WORK")"
mkdir -p "$WORK"
if [ -z "${NOBUILD:-}" ]; then
    echo "== build"
    powershell -NoProfile -ExecutionPolicy Bypass -File "$(cygpath -w "$ROOT/../GameNetworkingSockets/tools/html5_check/build_html5.ps1")" \
        -Project "$(cygpath -w "$ROOT/source/GMWebRTC_gml/GMWebRTC.yyp")" -Out "$WIN_WORK"
    [ -f "$WORK/out/game.zip" ] || { echo "BUILD FAILED"; grep -iE "error" "$WORK/build.log" | head -20; exit 1; }
    grep -E "^Error :|Final Compile...Error" "$WORK/build.log" && { echo "GML ERRORS"; exit 1; }
    rm -rf "$WORK/site"; mkdir -p "$WORK/site"; (cd "$WORK/site" && unzip -q ../out/game.zip)
    [ -n "${BUILDONLY:-}" ] && exit 0
fi
PORT=${PORT:-$((20000 + RANDOM % 20000))}
python "$ROOT/../GameNetworkingSockets/tools/html5_check/serve.py" "$WORK/site" $PORT > "$WORK/serve.log" 2>&1 &
SERVER=$!
sleep 1
RUN="$WORK/run_$(date +%H%M%S)"; mkdir -p "$RUN"
URL="http://127.0.0.1:$PORT/index.html"
echo "== run (port $PORT, output $RUN)"
if [ -n "${PAIR:-}" ]; then
    Q="?pair=1&signal=${SIGNAL}&room=${ROOM:-pair}"
    node "$ROOT/tools/web/wr_cdp.mjs" "$URL$Q" "$RUN/a" "$ROOT/tools/web/plan_pair.json" &
    A=$!
    if [ "$PAIR" = "2" ]; then
        sleep 4
        node "$ROOT/tools/web/wr_cdp.mjs" "$URL$Q" "$RUN/b" "$ROOT/tools/web/plan_pair.json"
    fi
    wait $A
    for s in a b; do [ -f "$RUN/$s/console.txt" ] && { echo "-- page $s"; grep -E "GWR: |\[exception\]|\[timeout\]|Unhandled" "$RUN/$s/console.txt"; }; done
else
    node "$ROOT/tools/web/wr_cdp.mjs" "$URL${QUERY-?autotest=1}" "$RUN" "${PLAN:-$ROOT/tools/web/plan_autotest.json}"
    grep -E "GWR: |\[exception\]|\[timeout\]|Unhandled|\[cdp-error\]" "$RUN/console.txt"
fi
kill $SERVER 2>/dev/null
