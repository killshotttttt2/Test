# Cloudflared as System Service

## Install as Systemd Service

```bash
sudo cloudflared service install
```

This creates:
- Systemd service at `/etc/systemd/system/cloudflared.service`
- Config at `/etc/cloudflared/config.yml`

## Service Management

```bash
# Enable (start on boot)
sudo systemctl enable cloudflared

# Disable
sudo systemctl disable cloudflared

# Start
sudo systemctl start cloudflared

# Stop
sudo systemctl stop cloudflared

# Restart
sudo systemctl restart cloudflared

# Status
sudo systemctl status cloudflared

# View logs
sudo journalctl -u cloudflared -f
```

## Manual Service Configuration

If `cloudflared service install` fails, create manually:

```bash
# Create service file
sudo nano /etc/systemd/system/cloudflared.service
```

Contents:
```ini
[Unit]
Description=cloudflared
After=network.target

[Service]
Type=simple
User=root
ExecStart=/usr/local/bin/cloudflared --no-autoupdate --config /etc/cloudflared/config.yml tunnel run
Restart=on-failure
RestartSec=5s

[Install]
WantedBy=multi-user.target
```

Enable and start:
```bash
sudo systemctl daemon-reload
sudo systemctl enable cloudflared
sudo systemctl start cloudflared
```

## Custom Service Paths

If cloudflared is installed in non-standard location:

```ini
ExecStart=/usr/local/bin/cloudflared --no-autoupdate --config /etc/cloudflared/config.yml tunnel run
```

Replace `/usr/local/bin/cloudflared` with actual path:
- `/usr/local/bin/cloudflared` (default binary install)
- `/usr/bin/cloudflared` (package install)
- `/root/cloudflared` (manual download)

## Multi-Tunnel Setup

Run multiple tunnels via separate services:

```bash
# Tunnel 1
sudo nano /etc/systemd/system/cloudflared-1.service
sudo systemctl enable cloudflared-1
sudo systemctl start cloudflared-1

# Tunnel 2
sudo nano /etc/systemd/system/cloudflared-2.service
sudo systemctl enable cloudflared-2
sudo systemctl start cloudflared-2
```

## Background Process (No Service)

For temporary testing without systemd:

```bash
# Start in background with nohup
nohup cloudflared --config /etc/cloudflared/config.yml tunnel run > /tmp/cloudflared.log 2>&1 &

# Find process ID
ps aux | grep cloudflared

# Kill process
pkill cloudflared
```

## Service User

By default, service runs as `root`. To run as different user:

```ini
[Service]
User=www-data
ExecStart=/usr/local/bin/cloudflared --no-autoupdate --config /etc/cloudflared/config.yml tunnel run
```

Ensure user has permissions to:
- Read config file: `/etc/cloudflared/config.yml`
- Read credentials: `/root/.cloudflared/*.json`
- Bind to ports (if using SSH/RDP modes)

## Troubleshooting

### Service fails to start

1. Check syntax:
   ```bash
   cloudflared tunnel ingress validate /etc/cloudflared/config.yml
   ```

2. View logs:
   ```bash
   sudo journalctl -u cloudflared -n 50
   ```

3. Check credentials:
   ```bash
   cat /etc/cloudflared/config.yml
   # Verify credentials-file path exists and is readable
   ```

### Service not starting on boot

```bash
# Check if enabled
sudo systemctl is-enabled cloudflared

# Re-enable
sudo systemctl enable cloudflared
sudo systemctl daemon-reload
```

### Port conflicts

If service fails due to port binding:

```bash
# Find process using port
sudo lsof -i :3000

# Kill or reconfigure conflicting service
```
