#!/bin/bash

# restart_tunnel.sh - Restart cloudflared tunnel
# Usage: ./restart_tunnel.sh [config-path]

set -e

CONFIG_PATH="${1:-/etc/cloudflared/config.yml}"

echo "Restarting cloudflared..."
echo "===================="

# Stop
./stop_tunnel.sh
echo ""

# Start
./start_tunnel.sh "$CONFIG_PATH"
