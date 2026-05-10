#!/bin/bash
# stop_server.sh
# Gracefully stops the running Node.js app before deploying new version

echo "======================================="
echo "  [ApplicationStop] Stopping app..."
echo "======================================="

APP_DIR="/home/ec2-user/app"
PID_FILE="$APP_DIR/app.pid"

# Stop using PID file if it exists
if [ -f "$PID_FILE" ]; then
  PID=$(cat "$PID_FILE")
  if kill -0 "$PID" 2>/dev/null; then
    echo "Stopping process PID: $PID"
    kill -SIGTERM "$PID"
    sleep 3
    # Force kill if still running
    if kill -0 "$PID" 2>/dev/null; then
      kill -9 "$PID"
    fi
    rm -f "$PID_FILE"
    echo "App stopped successfully."
  else
    echo "Process $PID not running. Cleaning up PID file."
    rm -f "$PID_FILE"
  fi
else
  echo "No PID file found. App may not be running."
fi

# Also kill any stray node processes on port 3000
PORT_PID=$(lsof -ti:3000 2>/dev/null || true)
if [ -n "$PORT_PID" ]; then
  echo "Found process on port 3000 (PID: $PORT_PID). Killing..."
  kill -9 "$PORT_PID" 2>/dev/null || true
fi

echo "======================================="
echo "  [ApplicationStop] Done."
echo "======================================="
