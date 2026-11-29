#!/usr/bin/env python3
"""Fake Vaultwarden for local contract testing of the bws shim.

Emulates the two endpoints the shim calls:
  GET /api/sync?excludeDomains=true   -> {"data": {"ciphers": [...]}}
  POST /identity/connect/token        -> {"access_token": "fake"}

Ciphers are seeded with the secret VALUES the previous agent reported, so the
shim's output can be checked byte-for-byte against the expected contract.

Run:  python3 fake_vaultwarden.py   (listens on :8200)
"""
import json
from http.server import BaseHTTPRequestHandler, HTTPServer

# Real secret values reported by the prior agent's live test against vault.u-acres.com
CIPHERS = [
    {"name": "karakeep meili master key", "login": {"username": None, "password": "DUMMY-PLACEHOLDER-VALUE-00000000000000000000000000000000"}},
    {"name": "karakeep nextauth secret",   "login": {"username": None, "password": "DUMMY-PLACEHOLDER-VALUE-00000000000000000000000000000001"}},
    {"name": "netbox db password",         "login": {"username": None, "password": "DUMMY-PLACEHOLDER-VALUE-00000000000000000000000000000002"}},
    {"name": "netbox secret key",          "login": {"username": None, "password": "DUMMY-PLACEHOLDER-VALUE-00000000000000000000000000000003"}},
]


class H(BaseHTTPRequestHandler):
    def log_message(self, *a):
        pass

    def _send(self, code, obj):
        body = json.dumps(obj).encode()
        self.send_response(code)
        self.send_header("Content-Type", "application/json")
        self.send_header("Content-Length", str(len(body)))
        self.end_headers()
        self.wfile.write(body)

    def do_GET(self):
        if self.path.startswith("/api/sync"):
            self._send(200, {"data": {"ciphers": CIPHERS}})
        else:
            self._send(404, {"error": "not found"})

    def do_POST(self):
        if self.path.startswith("/identity/connect/token"):
            self._send(200, {"access_token": "fake-machine-token"})
        else:
            self._send(404, {"error": "not found"})


if __name__ == "__main__":
    HTTPServer(("127.0.0.1", 8200), H).serve_forever()
