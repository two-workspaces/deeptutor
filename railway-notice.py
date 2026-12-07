"""Serve one page that says what to fix, on $PORT, with HTTP 200 for every path.

Used instead of letting the service crash-loop when the volume or a variable is
wrong: the deployer sees the reason in the browser and in the deploy logs."""
import html, os, socket, sys
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer

MESSAGE = sys.argv[1] if len(sys.argv) > 1 else "DeepTutor is not configured."
PAGE = f"""<!doctype html><html lang="en"><head><meta charset="utf-8">
<meta name="viewport" content="width=device-width,initial-scale=1"><title>DeepTutor needs one fix</title>
<style>body{{font:16px/1.5 system-ui,sans-serif;max-width:40rem;margin:4rem auto;padding:0 1rem;color:#1f2933}}
h1{{font-size:1.4rem}}p.fix{{background:#fff4e5;border-left:4px solid #f0a020;padding:.8rem 1rem}}</style></head>
<body><h1>DeepTutor didn't start</h1><p class="fix">{html.escape(MESSAGE)}</p>
<p>Fix it in the Railway dashboard, then redeploy the service. The deploy logs say the same.</p></body></html>
""".encode()


class Handler(BaseHTTPRequestHandler):
    def _send(self, body=True):
        self.send_response(200)
        self.send_header("Content-Type", "text/html; charset=utf-8")
        self.send_header("Content-Length", str(len(PAGE)))
        self.send_header("Cache-Control", "no-store")
        self.end_headers()
        if body:
            self.wfile.write(PAGE)

    def do_GET(self):
        self._send()

    def do_HEAD(self):
        self._send(body=False)

    def log_message(self, *args):
        pass


class DualStack(ThreadingHTTPServer):
    address_family = socket.AF_INET6

    def server_bind(self):
        self.socket.setsockopt(socket.IPPROTO_IPV6, socket.IPV6_V6ONLY, 0)
        super().server_bind()


DualStack(("::", int(os.environ.get("PORT", "3782"))), Handler).serve_forever()
