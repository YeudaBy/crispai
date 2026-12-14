# Monitoring and logs (single VPS)

Dashboards, logs and alert rules for the Docker Compose deployment in [`infra/deploy`](../deploy/README.md).
It runs as its own Compose project (`crispai-monitoring`) next to the app, so `deploy.sh` never
touches it. Why this stack and not another: [ADR-0009](../../docs/adr/0009-vps-monitoring.md).

```
containers' stdout ──► Vector ─┬─► Loki (logs, 14 days)
                               └─► log metrics: API requests by route/status/latency, log lines by level
node-exporter (host) · cAdvisor (containers) · postgres-exporter · blackbox (probes) · Caddy /metrics · API /metrics
                               └─► Prometheus (metrics 30 days, alert rules) ◄── Grafana (dashboards, Explore)
```

| Piece | Job | Memory limit |
|---|---|---|
| Prometheus | Scrapes every 30 s, keeps 30 days (capped at 4 GB), evaluates `prometheus/rules/` | 320 MB |
| Loki | Stores log lines, 14 days | 256 MB |
| Vector | Reads container logs from the Docker socket, ships them to Loki, counts them for Prometheus | 128 MB |
| Grafana | Dashboards in the *CrispAI* folder (see below), Explore, the alert list | 640 MB |
| cAdvisor | CPU, memory, restarts and OOM kills per container | 160 MB |
| node-exporter | Host CPU, memory, disk | 64 MB |
| postgres-exporter | Connections, transactions, size, deadlocks (read-only role `crispai_monitor`) | 64 MB |
| blackbox | Probes `api:8000/readyz` and `web:3000` inside, and `https://app.crispai.yeudaby.com` from outside (TLS expiry too) | 48 MB |
| play-stats | Google Play numbers (Android vitals, installs, ratings) from `play_stats.py`, on the API image | 96 MB |

Measured with a stand-in app it uses about 650 MB of RAM, Grafana 400 MB of it (the limits add up to 1.7 GB),
and a few percent of one CPU. Disk: around 1 GB for 30 days of metrics and a few hundred MB of
logs at staging traffic; both are capped by retention.

## Install

The app must be running first (`infra/deploy/deploy.sh`, with this repo's Caddyfile: it adds
Caddy's metrics and the `conf.d` import). Then, on the server:

```bash
cd ~/crispai && git pull
infra/deploy/deploy.sh             # picks up the Caddyfile and the conf.d mount
infra/monitoring/install.sh        # first run creates .env.monitoring with fresh secrets
python3 infra/monitoring/check.py  # health report
```

`install.sh` is safe to run again; it updates the stack, the Postgres role and Caddy's
`conf.d/monitor.caddy`, restarts Vector and reloads Prometheus when their config changed, and
puts `play-stats` on the API image the app runs now. `infra/deploy/deploy.sh` runs it at the end of every deploy
(by hand or automatic) once monitoring is installed, so a merged change to dashboards, Vector or
Prometheus reaches the server with the next deploy. A failure there is logged to
`~/crispai-monitoring-refresh.log` and does not fail the app deploy. Secrets live in `infra/monitoring/.env.monitoring` (git-ignored, mode 600).

### Opening Grafana

- **Through an SSH tunnel** (works right away, nothing public):
  `ssh -L 3001:127.0.0.1:3001 ubuntu@<server>`, then open http://localhost:3001.
- **On its own hostname** (needs a DNS record): add an `A` record such as
  `monitor.crispai.yeudaby.com` → the server's IP, set `MONITOR_HOST=monitor.crispai.yeudaby.com` in
  `.env.monitoring`, run `install.sh` again. Caddy gets the certificate. Grafana is never served
  under the app's own origin, so a bug in one cannot read the other's pages.

Log in as `admin` with `GRAFANA_ADMIN_PASSWORD` from `.env.monitoring`. Anonymous access and
sign-up are off; repeated wrong passwords lock the login for a few minutes. Changing the
password in `.env.monitoring` later has no effect (Grafana keeps it in its database): use
`docker compose -f infra/monitoring/docker-compose.yml exec grafana grafana cli admin reset-admin-password`.

## What raises an alert

Rules are in [`prometheus/rules/crispai.yml`](prometheus/rules/crispai.yml). *Critical* means
visitors are affected now; *warning* means look today.

| Area | Alerts |
|---|---|
| Availability | `SiteDown` (public probe, 3 min), `ServiceProbeFailing` (api `/readyz` or web, 2 min), `ContainerMissing`, `ContainerRestarting`, `ContainerOOMKilled`, `TargetDown`, `LogPipelineStalled` |
| Errors | `ApiHighErrorRate` (> 5 % 5xx), `ApiServerErrors` (any 5xx, by route), `EdgeServerErrors` (any 5xx at Caddy, web pages too), `ErrorLogs` (error/fatal lines from api, worker, web, caddy), `PostgresFatal` |
| Performance | `ApiSlow` (p95 > 500 ms), `ContainerMemoryNearLimit` (> 90 % of `mem_limit`) |
| Host | `HostDiskLow`, `HostDiskWillFill`, `HostMemoryLow`, `HostOOMKill`, `HostCpuHigh`, `TlsCertExpiringSoon` |
| Postgres | `PostgresDown`, `PostgresConnectionsHigh`, `PostgresDeadlocks` |
| Storage | `StorageCountFailing` (the API cannot list the bucket for 1 h), `R2FreeStorageNearlyUsed` (> 80 % of R2's free 10 GB) |

Alerts show in Grafana under *Alerting → Alert rules* (the Prometheus data source) and in
`check.py`. Nothing sends notifications yet; the scheduled check reads them (below). Email or a
chat webhook can be added later with Alertmanager or a Grafana contact point.

How log lines get a level: JSON logs (API, worker, Caddy, Grafana) use their `level` field; plain
text (Next.js, Postgres) is matched for `error`, `fatal`/`panic` and `warn`. The API access log
(`"event": "request"`) becomes `crispai_api_requests_total{route,method,status_class}` and
`crispai_api_request_duration_seconds`, with `/healthz` and `/readyz` left out.

The API serves its own metrics at `api:8000/metrics` (job `api`). Caddy does not route that path,
so it is reachable only inside the server. `crispi_storage_info{backend,bucket}` says where photos
are kept (`s3` for R2, `local` for this disk); `crispi_storage_objects` and `crispi_storage_bytes`
come from a full listing of the store, at most every 15 minutes (one R2 list call per 1,000
objects), with `crispi_storage_listing_success` and `_timestamp_seconds` for that listing; and
`crispi_media_items{status}` counts uploads by processing status. *Crispi storage and media*
shows them. Deploy the app before reloading Prometheus with this job, or `TargetDown` fires until
it is. The same endpoint counts people and recipes from the database: `crispi_users{status}`,
`crispi_users_joined{window}` and `crispi_users_seen{window}` (signed in or refreshed a session,
for `1d`, `7d` and `30d`), and `crispi_recipes{status}`; deleted ones are left out.

## Dashboards

All are provisioned from `grafana/dashboards/` into the *CrispAI* folder and tagged `crispai`, and
each has a *Crispi* bar at the top that links to the others. Edit the JSON in the repo; changes
made in Grafana's editor are not saved.

| Dashboard | Path | What it answers |
|---|---|---|
| *Crispi overview* (home) | `/d/crispai-overview` | Is everything up, and the few numbers worth a daily look |
| *Crispi API and errors* | `/d/crispai-api` | Requests, latency, busiest routes, error and warning logs |
| *Crispi traffic and users* | `/d/crispai-traffic` | People seen and joined, recipes, traffic by platform, the public probe |
| *Crispi infrastructure* | `/d/crispai-infra` | Containers, host CPU, memory and disk, Postgres |
| *Crispi storage and media* | `/d/crispai-storage` | Photo storage, uploads by status, database size |
| *Crispi Android and Play* | `/d/crispai-android` | The Android app in use and Google Play numbers |
| *Crispi logs* | `/d/crispai-logs` | Searching the logs |

## Android dashboard

*Crispi Android and Play* (`/d/crispai-android`) has two parts.

**The app in use**, from the API's access log, with no new access needed. The Android app sends
`X-Crispi-Client: android/<version>` on every API call (the release build sets the version with
`--dart-define=APP_VERSION`). The API validates it and logs `client` and `app_version`; anything
else is logged as `other`, except builds from before the header, which send only Dart's default
User-Agent and show as `android` with version `none`. It names no user or device. Vector turns it into
`crispai_app_requests_total{client,app_version,status_class}`: requests by version, version mix,
errors the app gets. The worker's `push_sent` log lines become `crispai_push_devices_total` and
`crispai_push_tokens_removed_total`.

**Google Play**, from `play_stats.py` (the `play-stats` service), every 3 hours:

| Source | Metrics | Needs |
|---|---|---|
| Play Developer Reporting API | `crispai_play_crash_rate`, `_user_perceived_crash_rate`, `_crash_rate_7d`, `_anr_rate`, `_user_perceived_anr_rate`, `_anr_rate_7d`, `_daily_users` (latest finished day) | the key below |
| Play bulk reports in Cloud Storage | `crispai_play_active_device_installs`, `_total_user_installs`, `_daily_device_installs`, `_daily_device_uninstalls`, `_rating_average`, `_rating_daily_average` | the key and `PLAY_REPORTS_BUCKET` |

Google shows vitals only once enough people use the app, and a day or two late; until then
those panels say *No data*. `crispai_play_stats_configured` and `crispai_play_stats_source_up`
say whether it is set up and working; the container's log says why a source failed.

### Google Play stats: setup

Use a read-only service account, not the one that publishes releases, because this key lives on
the server.

1. In Google Cloud (the project that holds the Play service accounts), enable the
   **Google Play Developer Reporting API**, create a service account such as `crispai-play-stats`
   and a JSON key for it.
2. In Play Console, *Users and permissions → Invite new users*, invite the service account's
   email with only **View app information and download bulk reports (read-only)**, for Crispi.
3. For installs and ratings: in Play Console, *Download reports → Statistics*, copy the Cloud
   Storage URI. The bucket is the `pubsite_prod_rev_...` part. Set
   `PLAY_REPORTS_BUCKET=pubsite_prod_rev_...` in `.env.monitoring`.
4. On the server, put the key in place and apply:

   ```bash
   cd ~/crispai/infra/monitoring
   cat > secrets/play-stats.json        # paste the key, then Ctrl-D
   ./install.sh                         # or wait for the next deploy
   docker compose -f docker-compose.yml --env-file .env.monitoring logs play-stats
   ```

   To check without waiting: `docker compose -f docker-compose.yml --env-file .env.monitoring
   exec play-stats python /opt/play_stats.py print`.

Permissions can take up to a day to reach the API after the invite. Remove the key with
`: > secrets/play-stats.json` and a restart of `play-stats`; revoke it in Google Cloud.

## Checking health

`check.py` prints a short report and exits 0 (healthy), 1 (something needs a look) or 2
(monitoring could not be read). It needs only Python 3.

```bash
python3 infra/monitoring/check.py              # on the server, last 6 hours
python3 infra/monitoring/check.py --hours 24 --json
```

### Remote checks

From another machine, `check.py` reads the same data through Grafana's API with a read-only
(Viewer) token. That needs Grafana on its own hostname (above).

```bash
infra/monitoring/install.sh token   # on the server: writes secrets/grafana-viewer.token (never printed)
GRAFANA_URL=https://monitor.crispai.yeudaby.com GRAFANA_TOKEN=glsa_... python3 infra/monitoring/check.py
```

The token can read dashboards and run queries, nothing else. Keep it in a secret store (an
environment variable of the machine that runs the check), never in the repo or a chat. Revoke it
in Grafana under *Administration → Service accounts → health-check*.

### Daily log summary email

`log_summary.py` reads the last day's errors and warnings from Loki, counts them per service,
lists the most frequent messages of each, and emails that from the app's Resend account
(`EMAIL_FROM` and `SMTP_*` in `infra/deploy/.env.prod`) to `SUMMARY_TO` in `.env.monitoring`.
A systemd timer sends it at 08:45 Israel time, Sunday to Friday; Sunday's covers the two days
since Friday's, and nothing is sent on Shabbat. The subject starts with
`[Crispi] Daily log summary`.

```bash
python3 infra/monitoring/log_summary.py --print   # see it without sending
infra/monitoring/install-summary.sh               # install the timer and send one now
infra/monitoring/install-summary.sh remove
```

## Change things

- **Alert rules:** edit `prometheus/rules/crispai.yml`, add a case to `prometheus/tests/`, then
  test and reload:

  ```bash
  docker run --rm --entrypoint promtool -v "$PWD/infra/monitoring/prometheus:/p:ro" -w /p/tests \
    prom/prometheus:v3.16.0 test rules crispai_test.yml
  curl -X POST http://127.0.0.1:9090/-/reload      # on the server
  ```

- **Dashboards:** provisioned read-only from `grafana/dashboards/*.json`. Change a copy in
  Grafana (*Save as*), export its JSON, replace the file, and Grafana reloads it within a minute.
- **Retention:** `--storage.tsdb.retention.*` in `docker-compose.yml` and `retention_period` in
  `loki/loki.yml`.

## Uninstall

```bash
cd ~/crispai/infra/monitoring
docker compose -f docker-compose.yml --env-file .env.monitoring down      # add -v to delete the data
rm -f ../deploy/conf.d/monitor.caddy && docker exec crispai-caddy-1 caddy reload --config /etc/caddy/Caddyfile
```

The Postgres role stays; drop it with `DROP ROLE crispai_monitor;` if wanted.

## Security notes

- No monitoring port is published to the internet. Grafana, Prometheus and Loki listen on
  `127.0.0.1` for tunnels and `check.py`; Grafana is public only through Caddy when `MONITOR_HOST` is set.
- Vector and cAdvisor read the Docker socket (read-only mount, but the Docker API itself is not
  read-only) and cAdvisor runs privileged to read cgroups. Both are pinned, widely used images
  with no open ports.
- Prometheus, blackbox, postgres-exporter and Grafana join the app network (`172.30.42.0/24`) to
  reach Caddy, the probes, Postgres and to be reached by Caddy. None of them sends `X-Forwarded-*`.
- Logs carry no PII by the API's own rule (`docs/security.md`); the same holds in Loki.
