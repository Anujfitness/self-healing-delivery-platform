#!/usr/bin/env python3
"""Self-healing watcher.

Polls Prometheus for the 5xx error ratio. If it stays above the threshold for
N consecutive checks, it rolls the Deployment back (kubectl rollout undo)
and logs the incident to incidents.log.
"""
import argparse, json, subprocess, sys, time, urllib.parse, urllib.request
from datetime import datetime

QUERY = ('sum(rate(http_requests_total{namespace="app",status=~"5.."}[1m]))'
         ' / sum(rate(http_requests_total{namespace="app"}[1m]))')


def error_ratio(prom: str) -> float:
    url = f"{prom}/api/v1/query?" + urllib.parse.urlencode({"query": QUERY})
    with urllib.request.urlopen(url, timeout=5) as r:
        data = json.load(r)
    result = data["data"]["result"]
    return float(result[0]["value"][1]) if result else 0.0


def rollback(ns: str, dep: str) -> None:
    subprocess.run(["kubectl", "-n", ns, "rollout", "undo", f"deploy/{dep}"], check=True)
    subprocess.run(["kubectl", "-n", ns, "rollout", "status", f"deploy/{dep}",
                    "--timeout=120s"], check=True)


def main() -> int:
    p = argparse.ArgumentParser()
    p.add_argument("--prom", default="http://localhost:9090")
    p.add_argument("--namespace", default="app")
    p.add_argument("--deployment", default="devops-app")
    p.add_argument("--threshold", type=float, default=0.05)
    p.add_argument("--strikes", type=int, default=3)
    p.add_argument("--interval", type=int, default=15)
    a = p.parse_args()

    strikes = 0
    print(f"watching error ratio > {a.threshold:.0%} (strikes={a.strikes})")
    while True:
        try:
            ratio = error_ratio(a.prom)
        except Exception as e:  # Prometheus down etc. - never crash the watcher
            print(f"query failed: {e}")
            time.sleep(a.interval)
            continue
        strikes = strikes + 1 if ratio > a.threshold else 0
        print(f"{datetime.now():%H:%M:%S} error_ratio={ratio:.2%} strikes={strikes}")
        if strikes >= a.strikes:
            msg = f"{datetime.now().isoformat()} ratio={ratio:.2%} -> ROLLBACK {a.deployment}"
            print(msg)
            open("incidents.log", "a").write(msg + "\n")
            rollback(a.namespace, a.deployment)
            strikes = 0
        time.sleep(a.interval)


if __name__ == "__main__":
    sys.exit(main())
