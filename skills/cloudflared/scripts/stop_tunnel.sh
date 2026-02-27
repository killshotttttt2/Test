#!/bin/bash

# stop_tunnel.sh - Stop cloudflared tunnel
# Usage: ./stop_tunnel.sh

set -e

# Check if running
if ! pgrep -f "cloudflared.*tunnel run" > /dev/null; then
    echo "cloudflared is not running"
    exit 0
fi

# Get PIDs
PIDS=$(pgrep -f "cloudflared.*tunnel run")

echo "Stopping cloudflared..."
echo "Killing PIDs: $PIDS"

# Stop gracefully
for pid in $PIDS; do
    kill "$pid" 2>/dev/null
done

# Wait for process to stop
sleep 2

# Check if still running and force kill if needed
if pgrep -f "cloudflared.*tunnel run" > /dev/null; then
    echo "Force killing..."
    pkill -9 -f "cloudflared.*tunnel run"
    sleep 1
fi

# Final check
if ! pgrep -f "cloudflared.*tunnel run" > /dev/null; then
    echo "✓ cloudflared stopped"
else
    echo "✗ Failed to stop cloudflared"
    echo "Remaining PIDs: $(pgrep -f 'cloudflared.*tunnel run')"
    exit 1
fi
