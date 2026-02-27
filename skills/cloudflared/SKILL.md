---
name: cloudflared
description: Cloudflare tunnel setup and management for domains and subdomains. Use when setting up new tunnels, configuring ingress rules (subdomain to local port), starting/stopping tunnel service, or managing multiple services under a single domain (e.g., flo8.space).
---

# Cloudflared Tunnel Management

Quick setup and configuration for Cloudflare tunnels to expose local services via custom domains.

## Current Setup (flo8.space)

**Tunnel Name:** `dwalc`
**Tunnel ID:** `5c28f5f0-4321-4080-853a-43b180c17c6f`

**Config File:** `/etc/cloudflared/config.yml`
**Credentials:** `/etc/cloudflared/5c28f5f0-4321-4080-853a-43b180c17c6f.json`

### Active Subdomains (flo8.space)

| Subdomain | Local Port | Description |
|-----------|-------------|-------------|
| dashboard.flo8.space | 3003 | Dashboard app |
| btc-sim.flo8.space | 3001 | BTC Simulator |
| files.flo8.space | 8080 | File Browser |
| skeletons.flo8.space | 8888 | Skeletons app |
| gateway.flo8.space | 18789 | OpenClaw Gateway |
| test.flo8.space | 9999 | Test server |

**Tunnel Status:** ✅ Running (4 active connections)

## Quick Start (New Domain)

1. **Install cloudflared** (if needed):
   ```bash
   # Debian/Ubuntu
   wget https://github.com/cloudflare/cloudflared/releases/latest/download/cloudflared-linux-amd64.deb
   sudo dpkg -i cloudflared-linux-amd64.deb

   # Or from package manager
   sudo apt install cloudflared
   ```

2. **Login and create tunnel**:
   ```bash
   cloudflared tunnel login
   cloudflared tunnel create my-tunnel-name
   ```

3. **Route hostname (DNS)** - **CRITICAL STEP**:
   ```bash
   cloudflared tunnel route dns <tunnel-name> <subdomain.yourdomain.com>
   # Example:
   cloudflared tunnel route dns dwalc papergame.flo8.space
   ```
   This creates CNAME record automatically in Cloudflare DNS.

4. **Configure tunnel** (ingress rules):
   ```bash
   sudo nano /etc/cloudflared/config.yml
   ```

5. **Run tunnel**:
   ```bash
   # Background
   cloudflared --config /etc/cloudflared/config.yml tunnel run &

   # Or as service
   sudo systemctl enable cloudflared
   sudo systemctl start cloudflared
   ```

## Managing Ingress Rules

Add subdomains to expose different services:

```yaml
# /etc/cloudflared/config.yml
tunnel: <your-tunnel-id>
credentials-file: /root/.cloudflared/<tunnel-id>.json

ingress:
  - hostname: app.flo8.space
    service: http://localhost:3000
  - hostname: api.flo8.space
    service: http://localhost:8000
  - service: http_status:404
```

## DNS Routing - The Missing Link

### What is DNS Routing?

```
Custom Domain (what you want)      →    CNAME Record    →    Cloudflare Tunnel Backend
papergame.flo8.space                      (auto-created)           5c28f5f0...cfargotunnel.com
```

Without DNS routing, your tunnel runs but no one can reach your custom domain.

### Automatic DNS Setup

Use `route dns` command to create CNAME records:
```bash
# Syntax
cloudflared tunnel route dns <tunnel-name> <hostname>

# Examples
cloudflared tunnel route dns dwalc papergame.flo8.space
cloudflared tunnel route dns dwalc api.flo8.space
cloudflared tunnel route dns dwalc dashboard.flo8.space
```

**With overwrite** (replaces existing DNS):
```bash
cloudflared tunnel route dns -f dwalc papergame.flo8.space
```

### Manual DNS Setup (Fallback)

If you prefer manual control or API integration:

1. Go to Cloudflare Dashboard → DNS → Records
2. Add CNAME record:
   - **Type**: CNAME
   - **Name**: subdomain (e.g., `papergame`)
   - **Target**: `<tunnel-id>.cfargotunnel.com`
   - **Proxy**: ✅ (orange cloud ON)

## Easy Subdomain Management

### Helper Script

Use the automated script at `~/.openclaw/workspace/scripts/add-subdomain.sh`:

```bash
# Usage:
~/.openclaw/workspace/scripts/add-subdomain.sh <subdomain> <port>

# Example:
~/.openclaw/workspace/scripts/add-subdomain.sh myapp 3000
```

**What the script does:**
1. Stops the running tunnel
2. Adds new ingress rule to config
3. Creates DNS CNAME record automatically
4. Restarts the tunnel
5. Your app is live at `myapp.flo8.space`

**View current subdomains:**
```bash
grep -A1 "hostname:" /etc/cloudflared/config.yml | grep hostname | awk '{print "  - " $2}'
```

## Common Tasks

### Add New Service (Complete Flow)

```bash
# Use helper script (recommended)
~/.openclaw/workspace/scripts/add-subdomain.sh myapp.flo8.space 4000

# Or manual process:

# 1. Add ingress rule to config
sudo nano /etc/cloudflared/config.yml
# Add: - hostname: newapp.flo8.space
#          service: http://localhost:4000

# 2. Route DNS (creates CNAME record)
cloudflared tunnel route dns dwalc newapp.flo8.space

# 3. Restart tunnel to pick up changes
pkill -f cloudflared
cloudflared --config /etc/cloudflared/config.yml tunnel run &
```

### Check Tunnel Status

```bash
# List all tunnels
cloudflared tunnel list

# View running processes
ps aux | grep cloudflared

# View tunnel info
cloudflared tunnel info <tunnel-name>

# View logs
tail -f /tmp/cloudflared.log
# Or if running as service:
tail -f /var/log/cloudflared.log
```

### Stop/Start Tunnel

```bash
# Stop
pkill -f cloudflared
# Or if service:
sudo systemctl stop cloudflared

# Start
cloudflared --config /etc/cloudflared/config.yml tunnel run &
# Or if service:
sudo systemctl start cloudflared
```

## Troubleshooting

### "Site can't be reached" or "No servers available"

**Check**: DNS routing was completed
```bash
# Verify DNS exists
dig +short papergame.flo8.space

# Should return: <tunnel-id>.cfargotunnel.com
# If it returns IP address, it's an A record (wrong) - should be CNAME

# Re-route DNS with overwrite
cloudflared tunnel route dns -f dwalc papergame.flo8.space
```

### Port already in use

```bash
# Find process using port
lsof -i :3000

# Kill conflicting process
pkill -9 -f "node.*3000"
```

### DNS not resolving

```bash
# Check DNS record type
dig ANY papergame.flo8.space | grep -E "CNAME|A"

# Should show: CNAME (not A)
# If shows A, delete and re-run route dns:
cloudflared tunnel route dns -f dwalc papergame.flo8.space

# Wait 2-5 minutes for propagation
```

### Service fails to start

```bash
# Check config syntax
cloudflared tunnel ingress validate /etc/cloudflared/config.yml

# Test ingress rule locally
curl -H "Host: papergame.flo8.space" http://localhost:3000
```

### Multiple domains

Ensure all hostnames are added to Cloudflare DNS (via `route dns` command or dashboard).

## Complete Workflow Example

```bash
# 1. Create tunnel (one-time)
cloudflared tunnel create dwalc
# Returns: Created tunnel dwalc with id 5c28f5f0...

# 2. Create config file
cat > /etc/cloudflared/config.yml << EOF
tunnel: 5c28f5f0-4321-4080-853a-43b180c17c6f
credentials-file: /root/.cloudflared/5c28f5f0-4321-4080-853a-43b180c17c6f.json
ingress:
  - hostname: papergame.flo8.space
    service: http://localhost:3000
  - service: http_status:404
EOF

# 3. Route DNS for each subdomain
cloudflared tunnel route dns dwalc papergame.flo8.space
cloudflared tunnel route dns dwalc dashboard.flo8.space
cloudflared tunnel route dns dwalc api.flo8.space

# 4. Start tunnel
cloudflared --config /etc/cloudflared/config.yml tunnel run &
```

## Configuration Reference

See [CONFIGURATION.md](references/CONFIGURATION.md) for:
- Full ingress rule options (path rules, middleware)
- Service types (http, https, ssh, rdp)
- Advanced options (origin CA, no-tls-verify)

## Service Management

For persistent service setup, see [SERVICE.md](references/SERVICE.md).

## Key Commands Reference

| Command | Purpose | Example |
|----------|-----------|----------|
| `cloudflared tunnel list` | List all tunnels | `cloudflared tunnel list` |
| `cloudflared tunnel create` | Create new tunnel | `cloudflared tunnel create mytunnel` |
| `cloudflared tunnel route dns` | Create CNAME DNS record | `cloudflared tunnel route dns dwalc app.flo8.space` |
| `cloudflared tunnel run` | Start tunnel | `cloudflared --config config.yml tunnel run` |
| `cloudflared tunnel info` | Get tunnel details | `cloudflared tunnel info dwalc` |
| `cloudflared tunnel ingress validate` | Validate config | `cloudflared tunnel ingress validate config.yml` |
