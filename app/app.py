#!/usr/bin/env python3
from http.server import HTTPServer, BaseHTTPRequestHandler


class Handler(BaseHTTPRequestHandler):
    def do_GET(self):
        xfwd4 = self.headers.get('X-Forwarded-For', '(not set)')
        body = f"X-Forwarded-For: {xfwd4}\n"
        encoded = body.encode()
        self.send_response(200)
        self.send_header('Content-Type', 'text/plain; charset=utf-8')
        self.send_header('Content-Length', str(len(encoded)))
        self.end_headers()
        self.wfile.write(encoded)

    def log_message(self, format, *args):
        pass


HTTPServer(('0.0.0.0', 8080), Handler).serve_forever()
