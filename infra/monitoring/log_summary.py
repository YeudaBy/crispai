#!/usr/bin/env python3
"""Daily log summary for the Crispi server: errors and warnings per service, by email.

Reads Loki on this host (as check.py does), groups the last day's error and warning lines by
service and by message, and emails a short summary. Standard library only.

    python3 infra/monitoring/log_summary.py            build and send the summary
    python3 infra/monitoring/log_summary.py --print    print it instead of sending

The timer (systemd/crispai-log-summary.timer) runs it at 08:45 Israel time, Sunday to Friday.
Sunday's summary covers the two days since Friday's. Nothing is sent on Shabbat.

Mail settings come from infra/deploy/.env.prod (the Resend SMTP account the app already uses),
and the recipient from SUMMARY_TO in infra/monitoring/.env.monitoring (ALERT_EMAIL_TO is used
when SUMMARY_TO is empty).
"""

from __future__ import annotations

import argparse
import re
import smtplib
import ssl
import sys
from collections import Counter
from datetime import datetime
from email.message import EmailMessage
from email.utils import formatdate, make_msgid
from pathlib import Path
from typing import Any
from zoneinfo import ZoneInfo

from check import Source

ISRAEL = ZoneInfo("Asia/Jerusalem")
HERE = Path(__file__).resolve().parent
LEVELS = ("fatal", "error", "warning")
TOP_MESSAGES = 5
SAMPLE_LINES = 2000
MAX_CHARS = 220

# Parts of a log line that change from one occurrence to the next.
VARYING = [
    (re.compile(r"\b[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}\b", re.I), "<id>"),
    (re.compile(r"\d{4}-\d{2}-\d{2}[T ][\d:.]+(Z|[+-]\d{2}:?\d{2})?"), "<time>"),
    (re.compile(r"\b\d+(\.\d+)?\b"), "<n>"),
]


def is_shabbat(now: datetime) -> bool:
    """Friday from 15:00 to the end of Saturday, Israel time."""
    local = now.astimezone(ISRAEL)
    return local.weekday() == 5 or (local.weekday() == 4 and local.hour >= 15)


def window_hours(now: datetime) -> int:
    """24 hours, or 48 on Sunday so the summary covers Shabbat too."""
    return 48 if now.astimezone(ISRAEL).weekday() == 6 else 24


def read_env(path: Path) -> dict[str, str]:
    values: dict[str, str] = {}
    if not path.exists():
        return values
    for raw in path.read_text(encoding="utf-8").splitlines():
        line = raw.strip()
        if not line or line.startswith("#") or "=" not in line:
            continue
        key, value = line.split("=", 1)
        value = value.strip()
        if len(value) >= 2 and value[0] == value[-1] and value[0] in "\"'":
            value = value[1:-1]
        values[key.strip()] = value
    return values


def message_of(line: str) -> str:
    """The part of a log line that says what happened, with the varying bits blanked out."""
    text = line.strip()
    for pattern, replacement in VARYING:
        text = pattern.sub(replacement, text)
    for key in ('"event":', '"message":', '"msg":'):
        at = text.find(key)
        if at != -1:
            text = text[at:]
            break
    return text[:MAX_CHARS]


def summarize(src: Source, hours: int) -> dict[str, Any]:
    window = f"{hours}h"
    counts: dict[str, Counter[str]] = {}
    for row in src.get(
        src.loki,
        "/loki/api/v1/query",
        {
            "query": f'sum by (service, level) (count_over_time({{project="crispai", '
            f'level=~"{"|".join(LEVELS)}"}}[{window}]))'
        },
    )["result"]:
        metric = row["metric"]
        service = metric.get("service", "unknown")
        counts.setdefault(service, Counter())[metric.get("level", "error")] += int(
            float(row["value"][1])
        )

    top: dict[str, list[tuple[int, str, str]]] = {}
    lines = src.logs('{project="crispai", level=~"error|fatal|warning"}', hours, SAMPLE_LINES)
    grouped: dict[str, Counter[tuple[str, str]]] = {}
    for _ts, labels, line in lines:
        key = (labels.get("level", "error"), message_of(line))
        grouped.setdefault(labels.get("service", "unknown"), Counter())[key] += 1
    for service, messages in grouped.items():
        top[service] = [(n, level, msg) for (level, msg), n in messages.most_common(TOP_MESSAGES)]
    return {"hours": hours, "counts": counts, "top": top, "sampled": len(lines)}


def render(summary: dict[str, Any], now: datetime) -> tuple[str, str]:
    counts: dict[str, Counter[str]] = summary["counts"]
    errors = sum(c["error"] + c["fatal"] for c in counts.values())
    warnings = sum(c["warning"] for c in counts.values())
    day = now.astimezone(ISRAEL).strftime("%a %d %b")
    if errors:
        state = f"{errors} errors, {warnings} warnings"
    elif warnings:
        state = f"no errors, {warnings} warnings"
    else:
        state = "all clear"
    subject = f"[Crispi] Daily log summary {day}: {state}"

    out = [f"Crispi server logs for the last {summary['hours']} hours: {state}.", ""]
    if not counts:
        out.append("No errors or warnings in any service.")
    else:
        out.append("Per service (errors / warnings):")
        order = sorted(counts, key=lambda s: (-(counts[s]["error"] + counts[s]["fatal"]), s))
        for service in order:
            c = counts[service]
            fatal = f", {c['fatal']} fatal" if c["fatal"] else ""
            out.append(f"  {service}: {c['error'] + c['fatal']} / {c['warning']}{fatal}")
        for service in order:
            messages = summary["top"].get(service)
            if not messages:
                continue
            out += ["", f"{service}, most frequent:"]
            out += [f"  {n}x [{level}] {msg}" for n, level, msg in messages]
        if summary["sampled"] >= SAMPLE_LINES:
            out += ["", f"(Most frequent messages are from the latest {SAMPLE_LINES} lines.)"]
    out += ["", "Details: Grafana, Logs dashboard. On the server: python3 infra/monitoring/check.py"]
    return subject, "\n".join(out) + "\n"


def send(subject: str, body: str, settings: dict[str, str]) -> None:
    to = settings.get("SUMMARY_TO") or settings.get("ALERT_EMAIL_TO")
    if not to:
        raise SystemExit("set SUMMARY_TO in infra/monitoring/.env.monitoring")
    host = settings.get("SMTP_HOST", "smtp.resend.com")
    password = settings.get("SMTP_PASSWORD", "")
    if not password or password == "change-me":
        raise SystemExit("SMTP_PASSWORD is not set in infra/deploy/.env.prod")
    msg = EmailMessage()
    msg["From"] = settings.get("SUMMARY_FROM") or settings.get("EMAIL_FROM") or "crispai@yeudaby.com"
    msg["To"] = to
    msg["Subject"] = subject
    msg["Date"] = formatdate(localtime=True)
    msg["Message-ID"] = make_msgid(domain="yeudaby.com")
    msg.set_content(body)
    port = int(settings.get("SMTP_PORT", "587"))
    with smtplib.SMTP(host, port, timeout=30) as smtp:
        if settings.get("SMTP_STARTTLS", "true").lower() != "false":
            smtp.starttls(context=ssl.create_default_context())
        smtp.login(settings.get("SMTP_USERNAME", "resend"), password)
        smtp.send_message(msg)


def main(argv: list[str] | None = None) -> int:
    parser = argparse.ArgumentParser(description=__doc__.split("\n\n")[0])
    parser.add_argument("--print", action="store_true", help="print instead of emailing")
    parser.add_argument("--hours", type=int, help="window (default 24, 48 on Sunday)")
    args = parser.parse_args(argv)
    now = datetime.now(ISRAEL)
    if is_shabbat(now) and not args.print:
        sys.stdout.write("Shabbat: no summary email\n")
        return 0
    try:
        summary = summarize(Source(), args.hours or window_hours(now))
    except Exception as exc:  # noqa: BLE001 - a summary that says monitoring is down still helps
        subject = "[Crispi] Daily log summary: could not read the logs"
        body = f"Loki could not be read: {exc}\nCheck the monitoring stack: docker ps.\n"
    else:
        subject, body = render(summary, now)
    if args.print:
        sys.stdout.write(f"Subject: {subject}\n\n{body}")
        return 0
    settings = {
        **read_env(HERE.parent / "deploy" / ".env.prod"),
        **{k: v for k, v in read_env(HERE / ".env.monitoring").items() if v},
    }
    send(subject, body, settings)
    sys.stdout.write(f"sent: {subject}\n")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())

