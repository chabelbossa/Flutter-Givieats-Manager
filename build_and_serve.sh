#!/bin/bash
cd /home/runner/workspace

# Re-source secrets from Replit if available
if [ -f /tmp/replitsecrets ]; then
  source /tmp/replitsecrets 2>/dev/null
fi

fuser -k 5000/tcp 2>/dev/null
sleep 1

JS_FILE="build/web/main.dart.js"
MARKER_FILE="build/web/.build_complete"
REBUILD_NEEDED=false

if [ -f "$MARKER_FILE" ]; then
  LATEST_SRC=$(find lib/ -name "*.dart" -newer "$MARKER_FILE" 2>/dev/null | head -1)
  if [ -n "$LATEST_SRC" ]; then
    REBUILD_NEEDED=true
  fi
else
  REBUILD_NEEDED=true
fi

if [ "$REBUILD_NEEDED" = true ] && [ -f "$JS_FILE" ]; then
  echo "[BUILD] Source code changed - serving current version while recompiling..."
  echo "[BUILD] Starting web server with existing build..."

  node serve_web_demo.js &
  SERVER_PID=$!

  sleep 3
  echo "[BUILD] Server started (PID $SERVER_PID), now recompiling in background..."
  echo "[BUILD] Flutter web compilation started at $(date)..."
  echo "[BUILD] This may take 3-5 minutes..."

  flutter build web --no-tree-shake-icons --release > /tmp/flutter_rebuild.log 2>&1
  BUILD_EXIT=$?

  if [ $BUILD_EXIT -eq 0 ]; then
    echo "[BUILD] Recompilation SUCCESS at $(date)"
    touch "$MARKER_FILE"
    echo "[BUILD] Restarting server with new build..."
    kill $SERVER_PID 2>/dev/null
    wait $SERVER_PID 2>/dev/null
    sleep 1
    exec node serve_web_demo.js
  else
    echo "[BUILD] Recompilation FAILED. Continuing with previous version."
    cat /tmp/flutter_rebuild.log | tail -20
    wait $SERVER_PID
  fi

elif [ "$REBUILD_NEEDED" = true ]; then
  echo "[BUILD] No previous build found. Compiling first..."
  echo "[BUILD] Flutter web compilation started at $(date)..."
  flutter build web --no-tree-shake-icons --release 2>&1
  if [ $? -eq 0 ]; then
    echo "[BUILD] Compilation SUCCESS at $(date)"
    touch "$MARKER_FILE"
    exec node serve_web_demo.js
  else
    echo "[BUILD] Compilation FAILED"
    exit 1
  fi

else
  echo "[BUILD] No source changes since last build, serving directly"
  exec node serve_web_demo.js
fi
