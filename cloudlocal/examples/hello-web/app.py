"""Smallest possible web application, to prove the path from code to the server."""
import os
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer


class Handler(BaseHTTPRequestHandler):
    # Every GET answers with the greeting taken from the settings.
    def do_GET(self):
        body = (os.environ.get("GREETING", "hello") + "\n").encode()
        self.send_response(200)
        self.send_header("Content-Type", "text/plain; charset=utf-8")
        self.send_header("Content-Length", str(len(body)))
        self.end_headers()
        self.wfile.write(body)


# Listen on all interfaces of the container.
ThreadingHTTPServer(("0.0.0.0", 8000), Handler).serve_forever()
