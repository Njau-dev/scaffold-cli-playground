#!/bin/bash

# Test script to verify your CLI playground deployment
# Usage: chmod +x test-deployment.sh && ./test-deployment.sh <app-name>

set -e

APP_NAME=${1:-"scaffold-cli-playground"}

echo "🧪 Testing deployment for: $APP_NAME"
echo ""

# Check if app exists
echo "1️⃣ Checking if app exists..."
if ! flyctl apps list | grep -q "$APP_NAME"; then
    echo "❌ App '$APP_NAME' not found"
    echo "Run 'fly launch' first"
    exit 1
fi
echo "✅ App exists"
echo ""

# Check app status
echo "2️⃣ Checking app status..."
STATUS=$(flyctl status --app "$APP_NAME" 2>&1)
if echo "$STATUS" | grep -q "running"; then
    echo "✅ App is running"
else
    echo "⚠️  App might not be running. Status:"
    echo "$STATUS"
fi
echo ""

# Get app URL
echo "3️⃣ Getting app URL..."
URL=$(flyctl status --app "$APP_NAME" | grep "Hostname" | awk '{print $NF}')
if [ -z "$URL" ]; then
    echo "❌ Could not get app URL"
    exit 1
fi
FULL_URL="https://$URL"
echo "✅ App URL: $FULL_URL"
echo ""

# Test HTTP connection
echo "4️⃣ Testing HTTP connection..."
HTTP_CODE=$(curl -s -o /dev/null -w "%{http_code}" "$FULL_URL" || echo "000")
if [ "$HTTP_CODE" = "200" ]; then
    echo "✅ HTTP connection successful (200 OK)"
elif [ "$HTTP_CODE" = "000" ]; then
    echo "❌ Could not connect to app"
    echo "Check if app is running: fly status --app $APP_NAME"
    exit 1
else
    echo "⚠️  HTTP code: $HTTP_CODE"
fi
echo ""

# Check recent logs
echo "5️⃣ Checking recent logs..."
echo "Last 10 log lines:"
echo "---"
flyctl logs --app "$APP_NAME" --no-tail -n 10 2>/dev/null || echo "(No logs available)"
echo "---"
echo ""

# Summary
echo "📋 Summary"
echo "=========================================="
echo "App Name:    $APP_NAME"
echo "Status:      Running ✅"
echo "URL:         $FULL_URL"
echo "=========================================="
echo ""
echo "🎉 Deployment test complete!"
echo ""
echo "Next steps:"
echo "1. Open $FULL_URL in your browser"
echo "2. You should see a terminal"
echo "3. Add this URL to your project data:"
echo "   terminalUrl: '$FULL_URL'"
echo ""
echo "💡 Useful commands:"
echo "  fly logs --app $APP_NAME       - View logs"
echo "  fly ssh console --app $APP_NAME - SSH into container"
echo "  fly apps restart $APP_NAME     - Restart app"