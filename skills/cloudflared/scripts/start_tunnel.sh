#!/bin/bash

# start_tunnel.sh - Start cloudflared tunnel
# Usage: ./start_tunnel.sh [config-path]

set -e

CONFIG_PATH="${1:-/etc/cloudflared/config.yml}"

# Check if config exists
if [ ! -f "$CONFIG_PATH" ]; then
    echo "Error: Config file not found: $CONFIG_PATH"
    exit 1
fi

# Check if cloudflared is installed
if ! command -v cloudflared >/dev/null 2>&1; then
    echo "Error: cloudflared not found in PATH"
    echo "Install from: https://developers.cloudflare.com/cloudflare-one/connections/connect-apps/install-and-setup/installation"
    exit 1
fi

# Check if already running
if pgrep -f "cloudflared.*tunnel run" > /dev/null; then
    echo "cloudflared is already running"
    echo "Use ./stop_tunnel.sh to stop it first"
    exit 0
fi

# Start tunnel
echo "Starting cloudflared..."
nohup cloudflared --no-autoupdate --config "$CONFIG_PATH" tunnel run > /tmp/cloudflared.log 2>&1 &

# Wait for startup
sleep 2

# Check if started
if pgrep -f "cloudflared.*tunnel run" > /dev/null; then
    echo "✓ cloudflared started successfully"
    echo "PID: $(pgrep -f 'cloudflared.*tunnel run')"
    echo "Logs: tail -f /tmp/cloudflared.log"

    # Show accessible URLs
    echo ""
    echo "=========================================="
    echo "Accessible URLs"
    echo "=========================================="
    HOSTNAMES=$(grep "hostname:" "$CONFIG_PATH" | awk '{print $2}')
    if [ -n "$HOSTNAMES" ]; then
        echo "$HOSTNAMES" | while read -r hostname; do
            if [ -n "$hostname" ]; then
                PORT=$(grep -A1 "hostname: $hostname" "$CONFIG_PATH" | grep "service:" | sed 's/.*localhost://' | sed 's/[^0-9]//g')
                echo "  https://$hostname  →  localhost:$PORT"
            fi
        done
    else
        echo "  No hostnames configured in config"
    fi
    echo "=========================================="
else
    echo "✗ Failed to start cloudflared"
    echo "Check logs: cat /tmp/cloudflared.log"
    exit 1
fi
