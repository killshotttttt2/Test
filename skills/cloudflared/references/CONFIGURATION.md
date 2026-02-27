# Cloudflared Configuration Reference

## Config File Structure

```yaml
tunnel: <tunnel-id>
credentials-file: /path/to/credentials.json

ingress:
  - hostname: subdomain.example.com
    service: http://localhost:3000
  - hostname: api.example.com
    service: https://localhost:8443
    originRequest:
      noTLSVerify: true
  - service: http://404
```

## Ingress Rules

### hostname
Required. The public hostname that routes to this service. Must be added to Cloudflare DNS.

### service
Required. The destination service to route traffic to.

**Types:**
- `http://localhost:3000` - HTTP to local port
- `https://localhost:8443` - HTTPS with self-signed cert
- `http://192.168.1.100:8080` - HTTP to LAN IP
- `ssh://localhost:22` - SSH tunnel
- `rdp://localhost:3389` - RDP tunnel
- `http_status:404` - Catch-all fallback

### originRequest (optional)
Modify requests to origin.

**Options:**
```yaml
originRequest:
  noTLSVerify: true        # Skip TLS verification
  caPool: /path/to/ca.pem  # Custom CA
  connectTimeout: 30s        # Connection timeout
  tlsTimeout: 10s           # TLS handshake timeout
  keepAliveConnections: 100  # Keep-alive pool size
  keepAliveTimeout: 90s     # Keep-alive timeout
```

## Path-Based Routing

Route multiple paths under same hostname:

```yaml
ingress:
  - hostname: app.example.com
    service: http://localhost:3000
    path: /api/*
  - hostname: app.example.com
    service: http://localhost:4000
    path: /*
```

## Middleware

Apply transformations to requests:

```yaml
ingress:
  - hostname: api.example.com
    service: http://localhost:8000
    originRequest:
      httpHostHeader: api.internal.local
      httpHeaders:
        X-Auth: secret
```

## Validation

Validate config without starting tunnel:
```bash
cloudflared tunnel ingress validate <config-file>
```

## Examples

### Single Service
```yaml
tunnel: 5c28f5f0-4321-4080-853a-43b180c17c6f
credentials-file: /root/.cloudflared/5c28f5f0-4321-4080-853a-43b180c17c6f.json

ingress:
  - hostname: app.flo8.space
    service: http://localhost:3000
  - service: http_status:404
```

### Multiple Services
```yaml
tunnel: 5c28f5f0-4321-4080-853a-43b180c17c6f
credentials-file: /root/.cloudflared/5c28f5f0-4321-4080-853a-43b180c17c6f.json

ingress:
  - hostname: app.flo8.space
    service: http://localhost:3000
  - hostname: api.flo8.space
    service: http://localhost:8000
  - hostname: admin.flo8.space
    service: http://localhost:8080
  - service: http_status:404
```

### No-TLS Origin
```yaml
ingress:
  - hostname: app.example.com
    service: https://localhost:8443
    originRequest:
      noTLSVerify: true
```
