#!/bin/bash
# start_server.sh
# Starts the Node.js app after new code has been deployed

set -e

echo "======================================="
echo "  [ApplicationStart] Starting app..."
echo "======================================="

APP_DIR="/home/ec2-user/app"
PID_FILE="$APP_DIR/app.pid"
LOG_FILE="/var/log/app.log"

cd "$APP_DIR"

# Install production dependencies
echo "Installing npm dependencies..."
npm install --omit=dev

# Set environment variables
export NODE_ENV=production
export PORT=3000
export APP_VERSION="1.0.0"

# Start app in background, save PID
echo "Launching Node.js app..."
nohup node src/app.js >> "$LOG_FILE" 2>&1 &
echo $! > "$PID_FILE"

echo "App started with PID: $(cat $PID_FILE)"
echo "Logs: $LOG_FILE"

# Give app a moment to start
sleep 2

echo "======================================="
echo "  [ApplicationStart] App is running!"
echo "======================================="
