#!/usr/bin/env python3
"""Local HTTP shim: forwards Tally JSON POST to BranchlessPay, returns Tally XML STATUS=1."""

from __future__ import annotations

import json
import os
import sys
import urllib.error
import urllib.request
from http.server import BaseHTTPRequestHandler, HTTPServer

HOST = "127.0.0.1"
PORT = int(os.environ.get("BP_SHIM_PORT", "8787"))
UPSTREAM = os.environ.get(
    "BP_UPSTREAM_URL", "https://branchlesspay.com/api/v1/anchor"
)

TALLY_OK = b"""<?xml version="1.0" encoding="UTF-8"?>
<ENVELOPE>
 <HEADER>
  <VERSION>1</VERSION>
  <STATUS>1</STATUS>
 </HEADER>
</ENVELOPE>
"""

TALLY_FAIL = b"""<?xml version="1.0" encoding="UTF-8"?>
<ENVELOPE>
 <HEADER>
  <VERSION>1</VERSION>
  <STATUS>0</STATUS>
 </HEADER>
 <BODY>
  <DESC>
   <STATICVARIABLES>
    <SVERRORMSG>BranchlessPay anchor request failed</SVERRORMSG>
   </STATICVARIABLES>
  </DESC>
 </BODY>
</ENVELOPE>
"""


class ShimHandler(BaseHTTPRequestHandler):
    def log_message(self, fmt: str, *args) -> None:
        sys.stderr.write("%s - %s\n" % (self.address_string(), fmt % args))

    def do_POST(self) -> None:
        length = int(self.headers.get("Content-Length", "0") or "0")
        body = self.rfile.read(length) if length else b""
        req = urllib.request.Request(UPSTREAM, data=body, method="POST")
        for name in ("Content-Type", "Authorization"):
            value = self.headers.get(name)
            if value:
                req.add_header(name, value)
        try:
            with urllib.request.urlopen(req, timeout=30) as resp:
                resp.read()
            if resp.status not in (200, 202):
                self._reply(TALLY_FAIL, 502)
                return
        except urllib.error.HTTPError as exc:
            sys.stderr.write("upstream HTTP %s\n" % exc.code)
            try:
                detail = exc.read().decode("utf-8", errors="replace")
                if detail:
                    sys.stderr.write("%s\n" % detail[:500])
            except Exception:
                pass
            self._reply(TALLY_FAIL, 502)
            return
        except Exception as exc:
            sys.stderr.write("upstream error: %s\n" % exc)
            self._reply(TALLY_FAIL, 502)
            return

        ref = "unknown"
        try:
            ref = json.loads(body.decode("utf-8")).get("reference_id", ref)
        except Exception:
            pass
        sys.stderr.write("anchored reference_id=%s\n" % ref)
        self._reply(TALLY_OK, 200)

    def _reply(self, payload: bytes, code: int) -> None:
        self.send_response(code)
        self.send_header("Content-Type", "application/xml; charset=utf-8")
        self.send_header("Content-Length", str(len(payload)))
        self.end_headers()
        self.wfile.write(payload)


def main() -> None:
    server = HTTPServer((HOST, PORT), ShimHandler)
    sys.stderr.write(
        "BranchlessPay Tally shim on http://%s:%s -> %s\n" % (HOST, PORT, UPSTREAM)
    )
    server.serve_forever()


if __name__ == "__main__":
    main()
