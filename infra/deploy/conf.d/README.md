# conf.d

Extra Caddy sites, imported by the `Caddyfile` (`import conf.d/*.caddy`). Files here are
written on the server and are not committed. `infra/monitoring/install.sh` writes
`monitor.caddy` when `MONITOR_HOST` is set. An empty directory is fine.
