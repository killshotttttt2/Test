#!/bin/bash
# Helper script to add new subdomains to flo8.space Cloudflare tunnel

if [ -z "$1" ] || [ -z "$2" ]; then
    echo "Usage: $0 <subdomain> <port>"
    echo "Example: $0 myapp 3000"
    echo ""
    echo "Current subdomains:"
    grep -A1 "hostname:" /etc/cloudflared/config.yml | grep hostname | awk '{print "  - " $2}'
    exit 1
fi

SUBDOMAIN=$1
PORT=$2
DOMAIN="flo8.space"
FULL_HOST="${SUBDOMAIN}.${DOMAIN}"
CONFIG="/etc/cloudflared/config.yml"
TUNNEL_NAME="dwalc"

echo "Adding: ${FULL_HOST} → localhost:${PORT}"

# Check if tunnel is running
if pgrep -x cloudflared > /dev/null; then
    echo "Stopping cloudflared..."
    pkill -f cloudflared
    sleep 2
fi

# Backup config
cp $CONFIG ${CONFIG}.backup

# Remove the catch-all service: http_status:404
sed -i '/service: http_status:404/d' $CONFIG

# Add new ingress rule
# Find the last hostname line and add after it
sed -i "/  - hostname: ${DOMAIN}/a\  - hostname: ${FULL_HOST}\n    service: http://localhost:${PORT}" $CONFIG

# Add back the catch-all
echo "  - service: http_status:404" >> $CONFIG

echo ""
echo "Routing DNS..."
cloudflared tunnel route dns ${TUNNEL_NAME} ${FULL_HOST}

echo ""
echo "Starting tunnel..."
cloudflared --config ${CONFIG} tunnel run &

sleep 3

echo ""
echo "✅ Done! Your service should be available at: https://${FULL_HOST}"
echo ""
echo "It may take 1-2 minutes for DNS to propagate."
