#!/bin/bash
# validate_service.sh
# Verifies the app is running correctly after deployment
# CodeDeploy will fail the deployment if this script exits with non-zero

set -e

echo "======================================="
echo "  [ValidateService] Checking app..."
echo "======================================="

APP_URL="http://localhost:3000/health"
MAX_RETRIES=5
RETRY_DELAY=3

for i in $(seq 1 $MAX_RETRIES); do
  echo "Health check attempt $i of $MAX_RETRIES..."

  HTTP_STATUS=$(curl -s -o /dev/null -w "%{http_code}" "$APP_URL" 2>/dev/null || echo "000")

  if [ "$HTTP_STATUS" = "200" ]; then
    echo "✅ Health check PASSED (HTTP $HTTP_STATUS)"
    echo "App is successfully deployed and running!"
    echo "======================================="
    echo "  [ValidateService] SUCCESS!"
    echo "======================================="
    exit 0
  else
    echo "Health check failed (HTTP $HTTP_STATUS). Retrying in ${RETRY_DELAY}s..."
    sleep $RETRY_DELAY
  fi
done

echo "❌ Health check FAILED after $MAX_RETRIES attempts."
echo "Deployment will be rolled back by CodeDeploy."
exit 1
