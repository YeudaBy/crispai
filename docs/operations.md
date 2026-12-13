# Operations

## Deployables
| Unit | Artifact | Scaling |
|---|---|---|
| `api` | Docker image `crispai-api` (uvicorn, run by gunicorn with uvicorn workers or `uvicorn --workers`) | Horizontal, stateless |
| `worker` | The same image, started with the `worker` command | Horizontal, one pool per queue |
| `beat` | The same image, started with the `beat` command | **Exactly one** replica |
| `web` | Next.js standalone image (or Vercel) | Horizontal / edge |
| `admin` | Next.js image | 1–2 replicas, restricted ingress |
| `mobile` | AAB through GitHub Actions (IPA later) | Store tracks |

Database migrations run as a **separate release job** (`alembic upgrade head`) before new API pods receive traffic. Because migrations are backward compatible, old pods keep working while the upgrade runs.

## CI/CD pipeline
1. **PR:** lint, typecheck, unit and integration tests, OpenAPI drift check, build, security scans, and a preview deploy (web).
2. **Merge to `main`:** build images (tagged with the git SHA), push them to the registry, run migrations on staging, deploy to staging, run smoke tests.
3. **Release tag:** promote the same images to production (no rebuild), run migrations, deploy gradually, run smoke tests, roll back automatically if error rates rise.
4. **Mobile:** Android releases are started by hand with the `Mobile release (Android)` workflow, which builds a signed AAB and uploads it to the chosen Play track (see [release-android.md](release-android.md)). iOS/TestFlight is not set up yet.

## Observability
- **Logs:** structured JSON to stdout, collected by the platform. Fields: `ts`, `level`, `event`, `request_id`, `trace_id`, `user_id` (hashed), `route`, `status`, `duration_ms`.
- **Traces:** OpenTelemetry SDK with automatic instrumentation for FastAPI, SQLAlchemy, httpx and Redis, exported over OTLP.
- **Metrics:** Prometheus `/metrics` (internal): RED metrics per route, DB pool usage, queue depth, task latency and failures, plus business counters (signups, recipes published, cooking sessions started and completed).
- **Errors:** Sentry in all apps, with release tracking and source maps or dSYMs uploaded from CI. PII scrubbing is on.

**Today (staging VPS):** [`infra/monitoring`](../infra/monitoring/README.md) runs Prometheus, Loki and Grafana on the server ([ADR-0009](adr/0009-vps-monitoring.md)). Request metrics come from the API's JSON access log through Vector until the API exposes `/metrics`; alert rules cover availability, 5xx, error logs, latency, containers, host and Postgres.

## SLOs and alerts
| SLO | Target | Alert |
|---|---|---|
| API availability (non-5xx, excluding 429) | 99.9 % / 30 days | Burn rate 14× over 1 h, or 6× over 6 h |
| API latency, p95 reads | < 200 ms | Above for 15 min |
| Job latency (`default` queue, enqueue to start) | p95 < 30 s | Above for 10 min |
| Image processing | 99 % within 60 s | Failure rate > 2 % |

**Error budget policy:** if the budget is spent, feature deploys freeze until reliability work brings it back.

## Backups and disaster recovery
- Today (single VPS): nightly `pg_dump` at 03:30, encrypted with gpg (AES-256), kept 7 days on the
  server and copied to an R2 bucket of its own (every dump for 14 days, then weekly for 8 weeks and
  monthly for 12 months). Media archives weekly while photos are on local disk. A backup runs
  before every automatic deploy. See [infra/backup](../infra/backup/README.md).
- **RPO** ≤ 24 h, **RTO** ≤ 1 h on the VPS. Move to WAL archiving or managed Postgres with PITR
  (14 days) when a day of lost data is too much.
- A restore drill runs automatically on the 1st of each month into a scratch database; results are
  in `~/crispai-backups/restore-drill.log` on the server.

## Runbooks (to be written in phase 6, in `docs/runbooks/`)
- `deploy-and-rollback.md` ✅ [written](runbooks/deploy-and-rollback.md)
- `db-restore.md` ✅ [written](runbooks/db-restore.md)
- `rotate-secrets.md` (JWT keys, OAuth secrets, DB password)
- `incident-response.md` (severity levels, communication, postmortem template)
- `moderation-escalation.md` (illegal content, legal requests)
- `queue-backlog.md`
