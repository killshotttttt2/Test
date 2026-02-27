import http.server
import socketserver
import socket
import webbrowser
import os
from pathlib import Path

PORT = 8002

class GameServer(http.server.SimpleHTTPRequestHandler):
    def end_headers(self):
        self.send_header('Access-Control-Allow-Origin', '*')
        self.send_header('Access-Control-Allow-Methods', 'GET, POST, OPTIONS')
        self.send_header('Access-Control-Allow-Headers', 'Content-Type')
        self.send_header('Cache-Control', 'no-cache')
        super().end_headers()

def main():
    print("=" * 50)
    print("Paper Ball Throw Game Server")
    print("=" * 50)
    
    script_dir = Path(__file__).parent
    assets_dir = script_dir / "assets"
    game_file = assets_dir / "game.html"
    
    print("Script directory:", script_dir)
    print("Assets directory:", assets_dir)
    print("Game file:", game_file)
    print("Game exists:", game_file.exists())
    
    handler = GameServer
    server = socketserver.TCPServer(("", PORT), handler)
    
    print("")
    print("Server started!")
    print("Host:", server.server_address[0])
    print("Port:", PORT)
    print("URL:", f"http://localhost:{PORT}/game.html")
    print("")
    print("Cloudflared setup:")
    print("Add ingress: api.flo8.space -> http://localhost:{PORT}")
    print("")
    print("Press Ctrl+C to stop")
    print("=" * 50)
    
    try:
        webbrowser.open(f"http://localhost:{PORT}/game.html")
    except:
            pass
    
    server.serve_forever()

if __name__ == "__main__":
    main()
