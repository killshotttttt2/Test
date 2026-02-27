#!/usr/bin/env python3
import http.server
import socketserver

PORT = 8888
Handler = http.server.SimpleHTTPRequestHandler

with socketserver.TCPServer(("", PORT), Handler) as server:
    print(f"🦴 Skeleton Rain server running at http://localhost:{PORT}")
    server.serve_forever()
