#!/usr/bin/env python3
"""Health report for the CrispAI server, from Prometheus and Loki. Standard library only.

On the server (no arguments needed):
    python3 infra/monitoring/check.py

From anywhere, through Grafana with a read-only token (see README, "Remote checks"):
    GRAFANA_URL=https://monitor.example.com GRAFANA_TOKEN=glsa_... python3 check.py

Options: --hours N (window for counts and error lines, default 6), --json.
Exit code: 0 healthy, 1 something needs a look, 2 monitoring itself could not be read.
"""

from __future__ import annotations

import argparse
import json
import os
import sys
import time
import urllib.error
import urllib.parse
import urllib.request
from typing import Any

APP_CONTAINERS = ("api", "worker", "web", "postgres", "valkey", "caddy")
MAX_ERROR_LINES = 15
MAX_LINE_CHARS = 300


class Source:
    def __init__(self) -> None:
        grafana = os.environ.get("GRAFANA_URL", "").rstrip("/")
        token = os.environ.get("GRAFANA_TOKEN", "")
        if grafana:
            if not token:
                raise SystemExit("GRAFANA_URL is set but GRAFANA_TOKEN is not")
            self.prom = f"{grafana}/api/datasources/proxy/uid/prometheus"
            self.loki = f"{grafana}/api/datasources/proxy/uid/loki"
            self.headers = {"Authorization": f"Bearer {token}"}
        else:
            self.prom = os.environ.get("PROMETHEUS_URL", "http://127.0.0.1:9090")
            self.loki = os.environ.get("LOKI_URL", "http://127.0.0.1:3100")
            self.headers = {}

    def get(self, base: str, path: str, params: dict[str, str]) -> Any:
        url = f"{base}{path}?{urllib.parse.urlencode(params)}"
        req = urllib.request.Request(url, headers={**self.headers, "Accept": "application/json"})
        with urllib.request.urlopen(req, timeout=20) as resp:  # noqa: S310 (fixed http/https bases)
            body = json.load(resp)
        if body.get("status") != "success":
            raise RuntimeError(f"{path}: {body.get('error', body)}")
        return body["data"]

    def query(self, expr: str) -> list[dict[str, Any]]:
        result: list[dict[str, Any]] = self.get(self.prom, "/api/v1/query", {"query": expr})["result"]
        return result

    def scalar(self, expr: str) -> float | None:
        result = self.query(expr)
        return float(result[0]["value"][1]) if result else None

    def alerts(self) -> list[dict[str, Any]]:
        alerts: list[dict[str, Any]] = self.get(self.prom, "/api/v1/alerts", {})["alerts"]
        return alerts

    def logs(self, expr: str, hours: float, limit: int) -> list[tuple[str, dict[str, str], str]]:
        now = time.time_ns()
        data = self.get(
            self.loki,
            "/loki/api/v1/query_range",
            {
                "query": expr,
                "start": str(now - int(hours * 3600e9)),
                "end": str(now),
                "limit": str(limit),
                "direction": "backward",
            },
        )
        lines = [
            (ts, stream["stream"], line)
            for stream in data["result"]
            for ts, line in stream["values"]
        ]
        lines.sort(key=lambda item: int(item[0]), reverse=True)
        return lines[:limit]


def delta(selector: str, window: str, by: str = "") -> str:
    """Growth of a counter over the window, counting series that were created inside it.

    increase() ignores the first sample of a new series, and the log-derived counters only appear
    with their first event, so the first error of a route would read as zero.
    """
    grouping = f" by ({by})" if by else ""
    return f"sum{grouping} (clamp_min({selector} - ({selector} offset {window} or {selector} * 0), 0))"


def report(src: Source, hours: float) -> dict[str, Any]:
    window = f"{int(hours * 60)}m"
    out: dict[str, Any] = {"window_hours": hours, "problems": []}
    problems: list[str] = out["problems"]

    firing = [a for a in src.alerts() if a.get("state") == "firing"]
    out["firing_alerts"] = [
        {
            "name": a["labels"].get("alertname"),
            "severity": a["labels"].get("severity"),
            "summary": a.get("annotations", {}).get("summary", ""),
            "since": a.get("activeAt"),
        }
        for a in firing
    ]
    problems += [f"alert {a['name']} ({a['severity']}): {a['summary']}" for a in out["firing_alerts"]]

    probes = {
        f"{r['metric'].get('job')} {r['metric'].get('instance')}": r["value"][1] == "1"
        for r in src.query('probe_success{job=~"probe-.+"}')
    }
    out["probes"] = probes
    problems += [f"probe failing: {name}" for name, ok in probes.items() if not ok]
    if not probes:
        problems.append("no probe results (blackbox exporter or Prometheus scraping is down)")

    seen = {r["metric"].get("name") for r in src.query('container_last_seen{name=~"crispai-.+"}')}
    missing = [c for c in APP_CONTAINERS if f"crispai-{c}-1" not in seen]
    out["containers_missing"] = missing
    problems += [f"container not running: {c}" for c in missing]

    down = [r["metric"].get("job") for r in src.query("up == 0")]
    out["scrape_targets_down"] = down
    problems += [f"monitoring target down: {j}" for j in down]

    restarts = {
        r["metric"].get("name"): int(float(r["value"][1]))
        for r in src.query(f'changes(container_start_time_seconds{{name=~"crispai-.+"}}[{window}]) > 0')
    }
    out["container_restarts"] = restarts

    out["api_requests"] = round(src.scalar(delta("crispai_api_requests_total", window)) or 0)
    out["api_5xx"] = round(src.scalar(delta('crispai_api_requests_total{status_class="5xx"}', window)) or 0)
    out["site_5xx"] = round(
        src.scalar(delta('caddy_http_request_duration_seconds_count{server="site", code=~"5.."}', window)) or 0
    )
    p95 = src.scalar(
        f"histogram_quantile(0.95, sum by (le) (rate(crispai_api_request_duration_seconds_bucket[{window}])))"
    )
    out["api_p95_ms"] = None if p95 is None or p95 != p95 else round(p95 * 1000)
    errors_by_service = {
        r["metric"].get("service"): round(float(r["value"][1]))
        for r in src.query(
            delta('crispai_log_events_total{project="crispai", level=~"error|fatal"}', window, by="service") + " >= 1"
        )
    }
    out["error_log_lines"] = errors_by_service

    disk_free = src.scalar(
        'min(node_filesystem_avail_bytes{mountpoint="/", fstype!~"tmpfs|overlay"}'
        ' / node_filesystem_size_bytes{mountpoint="/", fstype!~"tmpfs|overlay"})'
    )
    mem_avail = src.scalar("node_memory_MemAvailable_bytes / node_memory_MemTotal_bytes")
    load = src.scalar('1 - avg(rate(node_cpu_seconds_total{mode="idle"}[15m]))')
    cert_days = src.scalar('(min(probe_ssl_earliest_cert_expiry{job="probe-public"}) - time()) / 86400')
    out["host"] = {
        "disk_free_pct": None if disk_free is None else round(disk_free * 100),
        "ram_available_pct": None if mem_avail is None else round(mem_avail * 100),
        "cpu_busy_pct_15m": None if load is None else round(load * 100),
        "tls_cert_days_left": None if cert_days is None else round(cert_days),
    }

    lines = src.logs('{project="crispai", level=~"error|fatal"}', hours, MAX_ERROR_LINES)
    out["recent_error_lines"] = [
        {
            "time": time.strftime("%Y-%m-%d %H:%M:%SZ", time.gmtime(int(ts) / 1e9)),
            "service": labels.get("service"),
            "level": labels.get("level"),
            "line": line[:MAX_LINE_CHARS],
        }
        for ts, labels, line in lines
    ]
    return out


def render(out: dict[str, Any]) -> str:
    h = out["host"]
    rows = [
        "CrispAI health: " + ("OK" if not out["problems"] else f"{len(out['problems'])} problem(s)"),
        f"Window: last {out['window_hours']:g} h",
    ]
    rows += [f"  ! {p}" for p in out["problems"]]
    rows.append(
        f"API: {out['api_requests']} requests, {out['api_5xx']} 5xx, p95 "
        + (f"{out['api_p95_ms']} ms" if out["api_p95_ms"] is not None else "n/a")
        + f". Site 5xx at Caddy: {out['site_5xx']}."
    )
    errs = out["error_log_lines"]
    rows.append(
        "Error log lines: " + (", ".join(f"{s} {n}" for s, n in sorted(errs.items())) if errs else "none")
    )
    if out["container_restarts"]:
        rows.append(
            "Restarts: " + ", ".join(f"{n} x{c}" for n, c in sorted(out["container_restarts"].items()))
        )
    rows.append(
        f"Host: disk {h['disk_free_pct']}% free, RAM {h['ram_available_pct']}% available, "
        f"CPU {h['cpu_busy_pct_15m']}% busy (15 min), TLS certificate {h['tls_cert_days_left']} days left."
    )
    if out["recent_error_lines"]:
        rows.append("Latest error lines (newest first):")
        rows += [f"  {e['time']} {e['service']}: {e['line']}" for e in out["recent_error_lines"]]
    return "\n".join(rows)


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--hours", type=float, default=6)
    parser.add_argument("--json", action="store_true")
    args = parser.parse_args()

    try:
        out = report(Source(), args.hours)
    except (urllib.error.URLError, RuntimeError, KeyError, TimeoutError) as exc:
        print(f"CrispAI health: monitoring could not be read ({exc})", file=sys.stderr)
        return 2
    print(json.dumps(out, indent=2) if args.json else render(out))
    # Error lines alone (without a firing alert) are worth reading but are not a failure.
    return 1 if out["problems"] else 0


if __name__ == "__main__":
    sys.exit(main())
