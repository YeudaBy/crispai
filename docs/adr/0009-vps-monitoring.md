# ADR-0009: Monitoring on the VPS with Prometheus, Loki and Grafana

- **Status:** Accepted
- **Date:** 2026-12-11

## Context
Staging runs on one OVH VPS-1 (2 vCPU, 4 GB RAM) with Docker Compose (`infra/deploy`). The app
containers have about 1.3 GB of memory limits, and the box also hosts a maintenance session. We
need dashboards, searchable logs, alert rules for health, errors, latency, disk, memory and
Postgres, and a way for a scheduled check to read the state every few hours. The app has no
`/metrics` endpoint yet (PLAN's OpenTelemetry and Sentry work is still ahead), but the API writes a
JSON access log with route, status and duration.

## Decision
Run a separate Compose project, `infra/monitoring`: **Prometheus** (metrics and alert rules),
**Loki** (logs), **Grafana** (dashboards), **Vector** (log shipping, and turning the API access log
into request metrics), plus node-exporter, cAdvisor, postgres-exporter and blackbox-exporter.
Caddy exposes its own metrics on an unpublished port. Grafana is reachable by SSH tunnel, or on
its own hostname behind Caddy with Grafana's login. Remote checks use a read-only Grafana token
through `check.py`.

## Alternatives considered
| Option | Pros | Cons |
|---|---|---|
| Elastic (ECK / Elasticsearch + Kibana) | Strong full-text search | ECK needs Kubernetes; Elasticsearch wants 1–2 GB heap on its own, too much for this box |
| VictoriaMetrics + VictoriaLogs | Lighter than Prometheus and Loki | Grafana needs a third-party plugin for VictoriaLogs; less familiar |
| Grafana Alloy in place of Vector and the exporters | One agent for logs and metrics | Its own config language; harder to test piece by piece |
| Hosted (Grafana Cloud, Better Stack, Sentry) | Nothing to run | Another account and vendor, data leaves the box, free tiers have limits |
| Prometheus `/metrics` in the API | Exact metrics in-process | New dependency and code; the access log already has what we need for now |

## Consequences
- About 650 MB of RAM in practice (Grafana is 400 MB of it) and around 1–2 GB of disk; retention is capped (30 days of
  metrics, 14 of logs).
- No notifications yet: alerts are read by the scheduled check. Alertmanager with email can be
  added once email sending works.
- When the API gets a real `/metrics` endpoint (OpenTelemetry), Prometheus can scrape it and the
  log-derived request metrics can be retired.
- Moving to a bigger or managed setup later keeps the same pieces (Prometheus rules, Loki, Grafana
  dashboards).
