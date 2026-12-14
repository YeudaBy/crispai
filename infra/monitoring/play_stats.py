"""Google Play numbers for Grafana: Android vitals, installs and ratings, as Prometheus metrics.

Runs as the `play-stats` service of the monitoring stack (docker-compose.yml), on the API image
because that already has pyjwt and httpx. Every few hours it reads, for com.yeudaby.crispai:

- Android vitals from the Play Developer Reporting API: crash rate, user-perceived crash rate,
  ANR rate and daily users, for the latest day Google has finished (usually one or two days ago).
- Installs and ratings from Play Console's monthly bulk reports in Cloud Storage
  (PLAY_REPORTS_BUCKET, the pubsite_prod_rev_... bucket), if that is set.

and serves them on :9599/metrics. Prometheus scrapes it every 30 s; the numbers change when the
next refresh finds newer data.

Credentials: the JSON key of a read-only service account, mounted at PLAY_KEY_FILE. An empty
or missing file means "not set up yet": the exporter still runs and reports
crispai_play_stats_configured 0. The key is never logged. Setup: README, "Google Play stats".

    python3 play_stats.py serve            # what the container runs
    python3 play_stats.py print            # one refresh, metrics to stdout (needs jwt + httpx)
"""

from __future__ import annotations

import csv
import io
import json
import os
import sys
import threading
import time
from collections.abc import Callable, Iterable
from datetime import UTC, datetime, timedelta
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer
from typing import Any

PACKAGE = os.environ.get("PLAY_PACKAGE", "com.yeudaby.crispai")
KEY_FILE = os.environ.get("PLAY_KEY_FILE", "/run/secrets/play_stats")
BUCKET = os.environ.get("PLAY_REPORTS_BUCKET", "").strip()
REFRESH_SECONDS = int(os.environ.get("PLAY_REFRESH_SECONDS", str(3 * 3600)))
PORT = int(os.environ.get("PLAY_STATS_PORT", "9599"))

REPORTING = "https://playdeveloperreporting.googleapis.com/v1beta1"
STORAGE = "https://storage.googleapis.com/storage/v1"
SCOPES = (
    "https://www.googleapis.com/auth/playdeveloperreporting "
    "https://www.googleapis.com/auth/devstorage.read_only"
)

# Reporting API metric set -> {API metric name: our metric name}.
VITALS: dict[str, dict[str, str]] = {
    "crashRateMetricSet": {
        "crashRate": "crash_rate",
        "userPerceivedCrashRate": "user_perceived_crash_rate",
        "crashRate7dUserWeighted": "crash_rate_7d",
        "distinctUsers": "daily_users",
    },
    "anrRateMetricSet": {
        "anrRate": "anr_rate",
        "userPerceivedAnrRate": "user_perceived_anr_rate",
        "anrRate7dUserWeighted": "anr_rate_7d",
    },
}

# Bulk report columns (lower-cased) -> our metric name. Play has renamed columns over the years,
# so each metric lists the names it may appear under; the first one present wins.
INSTALL_COLUMNS: dict[str, tuple[str, ...]] = {
    "active_device_installs": ("active device installs",),
    "daily_device_installs": ("daily device installs", "install events"),
    "daily_device_uninstalls": ("daily device uninstalls", "uninstall events"),
    "daily_device_upgrades": ("daily device upgrades", "update events"),
    "daily_user_installs": ("daily user installs",),
    "daily_user_uninstalls": ("daily user uninstalls",),
    "total_user_installs": ("total user installs",),
}
RATING_COLUMNS: dict[str, tuple[str, ...]] = {
    "rating_average": ("total average rating",),
    "rating_daily_average": ("daily average rating",),
}

HELP = {
    "crash_rate": "Share of daily users with a crash (Android vitals, latest finished day).",
    "user_perceived_crash_rate": "Share of daily users with a crash they saw (vitals).",
    "crash_rate_7d": "Crash rate over the last 7 days, weighted by users (vitals).",
    "daily_users": "Distinct users in the latest finished day, as counted by Android vitals.",
    "anr_rate": "Share of daily users with an ANR (app not responding) (vitals).",
    "user_perceived_anr_rate": "Share of daily users with an ANR they saw (vitals).",
    "anr_rate_7d": "ANR rate over the last 7 days, weighted by users (vitals).",
    "active_device_installs": "Devices with the app installed (Play installs report).",
    "daily_device_installs": "Device installs on the report's latest day.",
    "daily_device_uninstalls": "Device uninstalls on the report's latest day.",
    "daily_device_upgrades": "Device updates on the report's latest day.",
    "daily_user_installs": "Users who installed on the report's latest day.",
    "daily_user_uninstalls": "Users who uninstalled on the report's latest day.",
    "total_user_installs": "Users who ever installed the app.",
    "rating_average": "Average star rating over all time (Play ratings report).",
    "rating_daily_average": "Average of the ratings given on the report's latest day.",
}


# ── Parsing (pure, unit-tested) ──────────────────────────────────────────────


def latest_vitals_row(rows: Iterable[dict[str, Any]], names: dict[str, str]) -> dict[str, float]:
    """Values of the newest row that has any of `names`, plus its day as `day_seconds`."""
    best: tuple[datetime, dict[str, float]] | None = None
    for row in rows:
        start = row.get("startTime") or {}
        try:
            day = datetime(int(start["year"]), int(start["month"]), int(start["day"]), tzinfo=UTC)
        except (KeyError, TypeError, ValueError):
            continue
        values: dict[str, float] = {}
        for metric in row.get("metrics", []):
            ours = names.get(metric.get("metric", ""))
            raw = (metric.get("decimalValue") or {}).get("value")
            if ours and raw is not None:
                try:
                    values[ours] = float(raw)
                except ValueError:
                    continue
        if values and (best is None or day > best[0]):
            best = (day, values)
    if best is None:
        return {}
    return {**best[1], "day_seconds": best[0].timestamp()}


def decode_report(data: bytes) -> str:
    """Play's bulk reports are UTF-16 with a byte-order mark; older ones were UTF-8."""
    if data.startswith((b"\xff\xfe", b"\xfe\xff")):
        return data.decode("utf-16")
    return data.decode("utf-8-sig")


def latest_report_row(text: str, columns: dict[str, tuple[str, ...]]) -> dict[str, float]:
    """The last dated row of a Play overview CSV, as {our metric: value}, plus `day_seconds`."""
    reader = csv.DictReader(io.StringIO(text))
    header = {name.strip().lower(): name for name in reader.fieldnames or []}
    date_column = header.get("date")
    if date_column is None:
        return {}
    newest: tuple[datetime, dict[str, str]] | None = None
    for row in reader:
        try:
            day = datetime.strptime((row.get(date_column) or "").strip(), "%Y-%m-%d").replace(
                tzinfo=UTC
            )
        except ValueError:
            continue
        if newest is None or day >= newest[0]:
            newest = (day, row)
    if newest is None:
        return {}
    values: dict[str, float] = {}
    for ours, candidates in columns.items():
        for candidate in candidates:
            original = header.get(candidate)
            raw = (newest[1].get(original) or "").strip() if original else ""
            if raw:
                try:
                    values[ours] = float(raw.replace(",", ""))
                except ValueError:
                    pass
                break
    return {**values, "day_seconds": newest[0].timestamp()}


def newest_object(names: Iterable[str], prefix: str) -> str | None:
    """The newest monthly overview file, e.g. stats/installs/installs_<pkg>_202612_overview.csv."""
    matches = [n for n in names if n.startswith(prefix) and n.endswith("_overview.csv")]
    return max(matches) if matches else None


def render(state: dict[str, Any]) -> str:
    """Prometheus text format for the current state."""
    out: list[str] = []

    def gauge(name: str, value: float, labels: str = "", help_text: str = "") -> None:
        full = f"crispai_play_{name}"
        if help_text:
            out.append(f"# HELP {full} {help_text}")
            out.append(f"# TYPE {full} gauge")
        out.append(f"{full}{{{labels}}} {value:g}" if labels else f"{full} {value:g}")

    gauge("stats_configured", 1 if state.get("configured") else 0, help_text=(
        "1 when a Play service account key is mounted."))
    gauge("stats_bucket_configured", 1 if BUCKET else 0, help_text=(
        "1 when PLAY_REPORTS_BUCKET is set, so installs and ratings are read."))
    sources: dict[str, dict[str, Any]] = state.get("sources", {})
    if sources:
        out.append("# HELP crispai_play_stats_source_up 1 if the last refresh of a source worked.")
        out.append("# TYPE crispai_play_stats_source_up gauge")
        for source, info in sorted(sources.items()):
            out.append(f'crispai_play_stats_source_up{{source="{source}"}} {1 if info["ok"] else 0}')
        out.append("# HELP crispai_play_stats_last_success_seconds When a source last refreshed.")
        out.append("# TYPE crispai_play_stats_last_success_seconds gauge")
        for source, info in sorted(sources.items()):
            if info.get("last_success"):
                out.append(
                    f'crispai_play_stats_last_success_seconds{{source="{source}"}} '
                    f'{info["last_success"]:.0f}'
                )
    values: dict[str, float] = state.get("values", {})
    for name, value in sorted(values.items()):
        if name.endswith("_day_seconds"):
            gauge(name, value, help_text="Start of the day (UTC) the values come from.")
        else:
            gauge(name, value, help_text=HELP.get(name, name))
    return "\n".join(out) + "\n"


# ── Google APIs ──────────────────────────────────────────────────────────────


class Google:
    """A small client: service-account token, JSON GET/POST and raw downloads."""

    def __init__(self, key: dict[str, Any]) -> None:
        import httpx  # the API image has it; imported here so the tests need only the stdlib

        self.key = key
        self.http = httpx.Client(timeout=30)
        self._token = ""
        self._expires = 0.0

    def token(self) -> str:
        import jwt

        if self._token and time.time() < self._expires - 60:
            return self._token
        now = int(time.time())
        assertion = jwt.encode(
            {
                "iss": self.key["client_email"],
                "scope": SCOPES,
                "aud": self.key["token_uri"],
                "iat": now,
                "exp": now + 3600,
            },
            self.key["private_key"],
            algorithm="RS256",
        )
        response = self.http.post(
            self.key["token_uri"],
            data={"grant_type": "urn:ietf:params:oauth:grant-type:jwt-bearer", "assertion": assertion},
        )
        response.raise_for_status()
        body = response.json()
        self._token = body["access_token"]
        self._expires = now + int(body.get("expires_in", 3600))
        return self._token

    def call(self, method: str, url: str, **kwargs: Any) -> Any:
        response = self.http.request(
            method, url, headers={"Authorization": f"Bearer {self.token()}"}, **kwargs
        )
        if response.status_code >= 400:
            # Google's error message says what is missing (API off, no permission); no secrets.
            try:
                message = response.json()["error"]["message"]
            except (ValueError, KeyError, TypeError):
                message = response.text[:200]
            raise RuntimeError(f"{response.status_code} from {url.split('?')[0]}: {message}")
        return response


def fetch_vitals(google: Google) -> dict[str, float]:
    values: dict[str, float] = {}
    for metric_set, names in VITALS.items():
        base = f"{REPORTING}/apps/{PACKAGE}/{metric_set}"
        info = google.call("GET", base).json()
        latest = next(
            (f["latestEndTime"] for f in info.get("freshnessInfo", {}).get("freshnesses", [])
             if f.get("aggregationPeriod") == "DAILY"),
            None,
        )
        if not latest:
            continue
        end = datetime(int(latest["year"]), int(latest["month"]), int(latest["day"]))
        start = end - timedelta(days=7)

        def day(d: datetime) -> dict[str, Any]:
            return {"year": d.year, "month": d.month, "day": d.day,
                    "timeZone": {"id": "America/Los_Angeles"}}

        body = {
            "timelineSpec": {"aggregationPeriod": "DAILY", "startTime": day(start), "endTime": day(end)},
            "metrics": list(names),
        }
        rows = google.call("POST", f"{base}:query", json=body).json().get("rows", [])
        row = latest_vitals_row(rows, names)
        day_seconds = row.pop("day_seconds", None)
        values.update(row)
        if day_seconds is not None:
            values["vitals_day_seconds"] = max(values.get("vitals_day_seconds", 0), day_seconds)
    return values


def fetch_report(google: Google, kind: str, columns: dict[str, tuple[str, ...]]) -> dict[str, float]:
    prefix = f"stats/{kind}/{kind}_{PACKAGE}_"
    listing = google.call("GET", f"{STORAGE}/b/{BUCKET}/o", params={"prefix": prefix}).json()
    name = newest_object((item["name"] for item in listing.get("items", [])), prefix)
    if name is None:
        return {}
    from urllib.parse import quote

    data = google.call("GET", f"{STORAGE}/b/{BUCKET}/o/{quote(name, safe='')}",
                       params={"alt": "media"}).content
    row = latest_report_row(decode_report(data), columns)
    day_seconds = row.pop("day_seconds", None)
    if day_seconds is not None:
        row[f"{kind}_day_seconds"] = day_seconds
    return row


# ── Refresh loop and server ──────────────────────────────────────────────────


def load_key() -> dict[str, Any] | None:
    try:
        text = open(KEY_FILE, encoding="utf-8").read().strip()
    except OSError:
        return None
    if not text:
        return None
    key = json.loads(text)
    if not {"client_email", "private_key", "token_uri"} <= key.keys():
        raise ValueError(f"{KEY_FILE} is not a service account key")
    return key


def refresh(state: dict[str, Any], log: Callable[[str], None]) -> None:
    try:
        key = load_key()
    except (ValueError, json.JSONDecodeError) as exc:
        state["configured"] = False
        log(f"cannot use the key file: {exc.__class__.__name__}")
        return
    state["configured"] = key is not None
    if key is None:
        return
    google = Google(key)
    jobs: list[tuple[str, Callable[[], dict[str, float]]]] = [("vitals", lambda: fetch_vitals(google))]
    if BUCKET:
        jobs.append(("installs", lambda: fetch_report(google, "installs", INSTALL_COLUMNS)))
        jobs.append(("ratings", lambda: fetch_report(google, "ratings", RATING_COLUMNS)))
    sources = state.setdefault("sources", {})
    values = state.setdefault("values", {})
    for source, job in jobs:
        try:
            values.update(job())
            sources[source] = {"ok": True, "last_success": time.time()}
        except Exception as exc:  # report and keep the last good numbers
            previous = sources.get(source, {})
            sources[source] = {"ok": False, "last_success": previous.get("last_success")}
            log(f"{source}: {exc}")


def log_line(message: str) -> None:
    print(json.dumps({"level": "warning", "event": "play_stats", "message": message}), flush=True)


def serve() -> None:
    state: dict[str, Any] = {}
    lock = threading.Lock()

    def loop() -> None:
        while True:
            fresh: dict[str, Any] = {}
            with lock:
                fresh = {"sources": dict(state.get("sources", {})),
                         "values": dict(state.get("values", {}))}
            refresh(fresh, log_line)
            with lock:
                state.clear()
                state.update(fresh)
            time.sleep(REFRESH_SECONDS)

    threading.Thread(target=loop, daemon=True).start()

    class Handler(BaseHTTPRequestHandler):
        def do_GET(self) -> None:  # noqa: N802 (http.server's name)
            if self.path != "/metrics":
                self.send_error(404)
                return
            with lock:
                body = render(state).encode()
            self.send_response(200)
            self.send_header("Content-Type", "text/plain; version=0.0.4")
            self.send_header("Content-Length", str(len(body)))
            self.end_headers()
            self.wfile.write(body)

        def log_message(self, *args: Any) -> None:  # scrapes every 30 s would be noise
            pass

    ThreadingHTTPServer(("0.0.0.0", PORT), Handler).serve_forever()  # noqa: S104 (monitoring network only)


def main() -> None:
    command = sys.argv[1] if len(sys.argv) > 1 else "serve"
    if command == "serve":
        serve()
    elif command == "print":
        state: dict[str, Any] = {}
        refresh(state, lambda m: print(m, file=sys.stderr))
        sys.stdout.write(render(state))
    else:
        sys.exit("usage: play_stats.py [serve|print]")


if __name__ == "__main__":
    main()
