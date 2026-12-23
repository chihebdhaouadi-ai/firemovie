"""Serves the bee layer page on this computer and writes what it draws to assets/bee/."""
import http.server
import os
import re

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
os.chdir(ROOT)


class Handler(http.server.SimpleHTTPRequestHandler):
    def do_POST(self):
        name = re.fullmatch(r"/out/([a-zA-Z0-9_]{1,40}\.webp)", self.path)
        data = self.rfile.read(int(self.headers["Content-Length"]))
        if name and len(data) < 2_000_000:
            with open(os.path.join("assets", "bee", name[1]), "wb") as file:
                file.write(data)
        self.send_response(204)
        self.end_headers()


print("http://127.0.0.1:8798/tool/bee_layers/index.html")
http.server.ThreadingHTTPServer(("127.0.0.1", 8798), Handler).serve_forever()
