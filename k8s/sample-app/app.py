#!/usr/bin/env python3
"""Lightweight HTTP service with configurable error/latency fault injection."""

import json
import os
import random
import time
from http.server import BaseHTTPRequestHandler, HTTPServer


class OrdersHandler(BaseHTTPRequestHandler):
    def _send(self, status: int, payload: dict) -> None:
        body = json.dumps(payload).encode("utf-8")
        self.send_response(status)
        self.send_header("Content-Type", "application/json")
        self.send_header("Content-Length", str(len(body)))
        self.end_headers()
        self.wfile.write(body)

    def do_GET(self) -> None:
        delay_ms = int(os.getenv("SIMULATE_LATENCY_MS", "0"))
        error_rate = float(os.getenv("SIMULATE_ERROR_RATE", "0.0"))

        if delay_ms > 0:
            time.sleep(delay_ms / 1000.0)

        if self.path == "/health":
            self._send(200, {"status": "UP", "service": "orders-api"})
            return

        if self.path == "/orders":
            if error_rate > 0 and random.random() < error_rate:
                self._send(500, {"error": "Injected upstream failure"})
                return
            self._send(200, {
                "orders": [
                    {"id": "ORD-2001", "amount": 149.99, "status": "PAID"},
                    {"id": "ORD-2002", "amount": 320.50, "status": "PROCESSING"},
                ]
            })
            return

        self._send(404, {"error": "Not found"})

    def log_message(self, format: str, *args) -> None:
        print(f"{self.address_string()} - {format % args}", flush=True)


if __name__ == "__main__":
    port = int(os.getenv("PORT", "8080"))
    server = HTTPServer(("0.0.0.0", port), OrdersHandler)
    print(f"orders-api listening on :{port}", flush=True)
    server.serve_forever()
