#!/bin/bash
# Builds the GMDeviceInfo demo for HTML5 (Igor, config Autotest), serves it and runs the self-test in headless Edge.
# Laptop (Windows, Git Bash), through the laptop queue:  bash /d/lxt/lapq.sh timeout 1500 bash tools/web/run_web.sh [work folder]
# Needs GameNetworkingSockets/tools/html5_check (build_html5.ps1, serve.py) beside this repo.
set -u
ROOT="$(cd "$(dirname "$0")/../.." && pwd)"
WORK="${1:-/d/lxt/GMDeviceInfo/web}"
WIN_WORK="$(cygpath -w "$WORK")"
mkdir -p "$WORK"
echo "== build"
powershell -NoProfile -ExecutionPolicy Bypass -File "$(cygpath -w "$ROOT/../GameNetworkingSockets/tools/html5_check/build_html5.ps1")" \
    -Project "$(cygpath -w "$ROOT/source/GMDeviceInfo_gml/GMDeviceInfo.yyp")" -Out "$WIN_WORK" -Config Autotest
[ -f "$WORK/out/game.zip" ] || { echo "BUILD FAILED"; grep -iE "error" "$WORK/build.log" | head -20; exit 1; }
rm -rf "$WORK/site"; mkdir -p "$WORK/site"; (cd "$WORK/site" && unzip -q ../out/game.zip)
PORT=$((20000 + RANDOM % 20000))
python "$ROOT/../GameNetworkingSockets/tools/html5_check/serve.py" "$WORK/site" $PORT > "$WORK/serve.log" 2>&1 &
SERVER=$!
sleep 1
RUN="$WORK/run_$(date +%H%M%S)"
echo "== run (port $PORT, output $RUN)"
node "$ROOT/tools/web/di_cdp.mjs" "http://127.0.0.1:$PORT/index.html?autotest=1" "$RUN" "$ROOT/tools/web/plan_autotest.json"
grep -E "autotest\]|\[exception\]|\[timeout\]|Unhandled|\[cdp-error\]" "$RUN/console.txt" | grep -v "autotest\] PASS"
kill $SERVER 2>/dev/null
rm -rf "$RUN"/profile_*   # the browser profile (Edge is closed by di_cdp.mjs)
