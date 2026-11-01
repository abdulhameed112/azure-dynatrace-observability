#!/usr/bin/env python3
"""Generate steady HTTP load and print response-code & latency percentile summary."""

import argparse
import math
import time
from typing import List

import requests


def percentile(values: List[float], pct: float) -> float:
    if not values:
        return 0.0
    ordered = sorted(values)
    idx = min(len(ordered) - 1, max(0, math.ceil((pct / 100.0) * len(ordered)) - 1))
    return ordered[idx]


def main() -> None:
    parser = argparse.ArgumentParser(description="Simulate HTTP load against the AKS orders-api service.")
    parser.add_argument("--url", required=True, help="Target URL (e.g. http://<EXTERNAL_IP>/orders)")
    parser.add_argument("--duration", type=int, default=60, help="Duration in seconds.")
    parser.add_argument("--rps", type=float, default=5.0, help="Target requests per second.")
    args = parser.parse_args()

    interval = 1.0 / max(args.rps, 0.1)
    deadline = time.monotonic() + args.duration
    latencies: List[float] = []
    ok = 0
    errors = 0

    print(f"Sending ~{args.rps} req/s to {args.url} for {args.duration}s...")
    while time.monotonic() < deadline:
        t0 = time.perf_counter()
        try:
            resp = requests.get(args.url, timeout=5)
            elapsed_ms = (time.perf_counter() - t0) * 1000.0
            latencies.append(elapsed_ms)
            if 200 <= resp.status_code < 400:
                ok += 1
            else:
                errors += 1
        except Exception:
            errors += 1
        sleep_for = max(0.0, interval - (time.perf_counter() - t0))
        if sleep_for > 0:
            time.sleep(sleep_for)

    total = ok + errors
    err_pct = (errors / total * 100.0) if total else 0.0
    print(f"Completed {total} requests | OK={ok} | Errors={errors} ({err_pct:.2f}%)")
    if latencies:
        print(
            f"Latency (ms): min={min(latencies):.1f}  "
            f"avg={sum(latencies)/len(latencies):.1f}  "
            f"p95={percentile(latencies, 95):.1f}  "
            f"max={max(latencies):.1f}"
        )


if __name__ == "__main__":
    main()
