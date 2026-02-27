#!/bin/bash

# add_ingress.sh - Add new ingress rule to cloudflared config
# Usage: ./add_ingress.sh <hostname> <port> [config-path]

set -e

CONFIG_PATH="${3:-/etc/cloudflared/config.yml}"

if [ $# -lt 2 ]; then
    echo "Usage: $0 <hostname> <port> [config-path]"
    echo "Example: $0 btc-sim.flo8.space 3001"
    echo "Example: $0 api.flo8.space 8000 /root/cloudflared-config.yml"
    exit 1
fi

HOSTNAME="$1"
PORT="$2"

# Validate inputs
if [[ ! "$HOSTNAME" =~ ^[a-z0-9.-]+\.[a-z]{2,}$ ]]; then
    echo "Error: Invalid hostname format"
    exit 1
fi

if ! [[ "$PORT" =~ ^[0-9]+$ ]] || [ "$PORT" -lt 1 ] || [ "$PORT" -gt 65535 ]; then
    echo "Error: Invalid port number"
    exit 1
fi

# Check if config exists
if [ ! -f "$CONFIG_PATH" ]; then
    echo "Error: Config file not found: $CONFIG_PATH"
    echo "Create it first or specify correct path"
    exit 1
fi

# Backup existing config
BACKUP_PATH="${CONFIG_PATH}.backup.$(date +%Y%m%d_%H%M%S)"
cp "$CONFIG_PATH" "$BACKUP_PATH"
echo "✓ Backup created: $BACKUP_PATH"

# Get tunnel ID and credentials path from existing config
TUNNEL_ID=$(grep -E "^tunnel:" "$CONFIG_PATH" | awk '{print $2}')
CREDS_FILE=$(grep -E "^credentials-file:" "$CONFIG_PATH" | awk '{print $2}')

if [ -z "$TUNNEL_ID" ] || [ -z "$CREDS_FILE" ]; then
    echo "Error: Could not find tunnel ID or credentials-file in config"
    exit 1
fi

# Get tunnel name from tunnel ID
TUNNEL_NAME=$(cloudflared tunnel info "$TUNNEL_ID" 2>/dev/null | grep -oP 'name: \K\w+' || echo "")

if [ -z "$TUNNEL_NAME" ]; then
    echo "Error: Could not determine tunnel name. Trying tunnel list..."
    TUNNEL_NAME=$(cloudflared tunnel list 2>/dev/null | grep "$TUNNEL_ID" | awk '{print $1}' || echo "")
fi

if [ -z "$TUNNEL_NAME" ]; then
    echo "Warning: Could not determine tunnel name. DNS routing will be skipped."
    echo "You'll need to manually run: cloudflared tunnel route dns <tunnel-name> $HOSTNAME"
    SKIP_DNS=true
else
    echo "✓ Found tunnel: $TUNNEL_NAME"
    SKIP_DNS=false
fi

# Check if hostname already exists
if grep -q "hostname: $HOSTNAME$" "$CONFIG_PATH"; then
    echo "Warning: Hostname $HOSTNAME already exists in config"
    read -p "Replace existing entry? (y/n) " -n 1 -r
    if [[ ! $REPLY =~ ^[Yy]$ ]]; then
        echo "Aborted"
        exit 0
    fi
    
    # Remove existing entry
    sed -i "/hostname: $HOSTNAME$/,/^  - service: http_status:404$/d" "$CONFIG_PATH"
fi

# Find the line number of "ingress:" section
INGRESS_LINE=$(grep -n "^ingress:" "$CONFIG_PATH" | cut -d: -f1)

# Find the line number of the catch-all rule (http_status:404)
CATCHALL_LINE=$(grep -n "http_status:404" "$CONFIG_PATH" | head -1 | cut -d: -f1)

# Insert new ingress rule before catch-all
if [ -n "$CATCHALL_LINE" ]; then
    sed -i "${CATCHALL_LINE}i\\  - hostname: $HOSTNAME\\n    service: http://localhost:$PORT" "$CONFIG_PATH"
    echo "✓ Added ingress rule: $HOSTNAME -> localhost:$PORT"
else
    echo "Error: Could not find catch-all rule in config"
    echo "Please ensure config ends with: - service: http_status:404"
    exit 1
fi

# Validate config
echo "Validating config..."
if command -v cloudflared >/dev/null 2>&1; then
    if ! cloudflared tunnel ingress validate "$CONFIG_PATH" 2>&1 | grep -q "Valid configuration"; then
        echo "Error: Config validation failed"
        echo "Rolling back to backup..."
        cp "$BACKUP_PATH" "$CONFIG_PATH"
        exit 1
    fi
    echo "✓ Config validation passed"
fi

# Route DNS (create CNAME record) - CRITICAL STEP
echo ""
if [ "$SKIP_DNS" = false ]; then
    echo "Creating DNS record (CNAME) for $HOSTNAME..."
    if cloudflared tunnel route dns "$TUNNEL_NAME" "$HOSTNAME" 2>&1; then
        echo "✓ DNS routing successful: $HOSTNAME → $TUNNEL_NAME"
        DNS_CREATED=true
    else
        echo "Warning: DNS routing may have failed (hostname might already exist)"
        echo "Check with: dig +short $HOSTNAME"
        DNS_CREATED=false
    fi
else
    echo "⚠ DNS routing was skipped. Manually run:"
    echo "  cloudflared tunnel route dns <tunnel-name> $HOSTNAME"
    DNS_CREATED=false
fi

echo ""
echo "=========================================="
echo "Summary"
echo "=========================================="
echo "Hostname:  $HOSTNAME"
echo "Port:      $PORT"
echo "Config:    $CONFIG_PATH"
echo "Backup:    $BACKUP_PATH"
echo ""

if [ "$DNS_CREATED" = true ]; then
    echo "✓ Your service URL: https://$HOSTNAME"
    echo ""
fi

echo "Next step:"
echo "1. Restart cloudflared to apply changes:"
echo "   sudo systemctl restart cloudflared"
echo "   Or: ./restart_tunnel.sh"
echo ""
echo "Verify with:"
echo "  curl https://$HOSTNAME"
echo "=========================================="
