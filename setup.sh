#!/bin/bash

# Setup script for deploying CLI playground to Fly.io
# Usage: chmod +x setup.sh && ./setup.sh

set -e

echo "🚀 Setting up Scaffold CLI Playground on Fly.io"
echo ""

# Check if flyctl is installed
if ! command -v flyctl &> /dev/null; then
    echo "❌ flyctl is not installed."
    echo "Install it with: curl -L https://fly.io/install.sh | sh"
    exit 1
fi

echo "✅ flyctl is installed"
echo ""

# Check if user is logged in
if ! flyctl auth whoami &> /dev/null; then
    echo "📝 You need to login to Fly.io first"
    flyctl auth login
fi

echo "✅ Logged in to Fly.io"
echo ""

# Check if app already exists
APP_NAME="scaffold-cli-playground"
if flyctl apps list | grep -q "$APP_NAME"; then
    echo "⚠️  App '$APP_NAME' already exists"
    read -p "Do you want to deploy to existing app? (y/n) " -n 1 -r
    echo
    if [[ ! $REPLY =~ ^[Yy]$ ]]; then
        echo "Exiting..."
        exit 0
    fi
else
    echo "📦 Creating new app: $APP_NAME"
    flyctl apps create "$APP_NAME" --org personal
fi

echo ""
echo "🐳 Building and deploying Docker container..."
if flyctl deploy --ha=false; then
    echo ""
    echo "✅ Deployment complete!"
else
    echo ""
    echo "⚠️  Deployment encountered an error."
    echo "Try running: flyctl deploy --ha=false"
    echo "Or check status with: flyctl status"
    exit 1
fi
echo ""
echo "🌐 Your terminal is available at:"
flyctl status --app "$APP_NAME" | grep "Hostname"
echo ""
echo "📋 Next steps:"
echo "1. Copy the URL above"
echo "2. Add it to your Next.js component (see integration.md)"
echo "3. Test it in your browser"
echo ""
echo "💡 Useful commands:"
echo "  flyctl logs      - View logs"
echo "  flyctl ssh console - SSH into container"
echo "  flyctl status    - Check app status"
echo "  flyctl scale memory 512 - Increase memory if needed"