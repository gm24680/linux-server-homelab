# Automated Server Health Monitoring

`health-check.sh` reports system uptime, load averages, memory usage, and root filesystem usage. It exits with status `0` when the Nginx service is active and `http://localhost` returns HTTP 200. An inactive service, a failed request, or an unexpected response produces exit status `1`.

The system timer triggers `homelab-health.service` about every five minutes. The service runs once per trigger with a temporary system account and writes the report to the systemd journal.

## Install on Ubuntu

On an Ubuntu server with Nginx and `curl` installed, run these commands from the repo root. Start with the manual check to establish a baseline.

```bash
./scripts/health-check.sh
```

Install the script and both units. The fixed script location lets systemd run it from any server account or checkout location.

```bash
sudo install -D -m 0755 scripts/health-check.sh /usr/local/libexec/homelab/health-check.sh
sudo install -m 0644 systemd/homelab-health.service systemd/homelab-health.timer /etc/systemd/system/
sudo systemctl daemon-reload
sudo systemctl enable --now homelab-health.timer
```

After pulling updates, rerun the install commands to refresh the installed copies. If the timer definition changed, apply the new schedule with `sudo systemctl restart homelab-health.timer`.

## Verify the Service and Schedule

Start the service once and inspect the result.

```bash
sudo systemctl start homelab-health.service
systemctl show homelab-health.service -p Result -p ExecMainStatus
systemctl list-timers --all homelab-health.timer
sudo journalctl -u homelab-health.service -n 25 --no-pager
```

Expect `Result=success`, `ExecMainStatus=0`, and a report containing `HTTP Status: 200`. The service normally shows `inactive (dead)` between successful runs because it is a oneshot unit.

Use the timer's `NEXT` column to see when it is due. After that time, check that `LAST` advanced and the journal contains a new report. This confirms the timer ran the service independently of the manual start.

## Exercise the Failure Path

Pick an unused loopback port. This example uses `65534`. If `ss` shows a listener, pick another port for both commands.

```bash
ss -ltn 'sport = :65534'
HOMELAB_HEALTH_URL=http://127.0.0.1:65534 ./scripts/health-check.sh
printf 'Exit status: %s\n' "$?"
```

Expect HTTP status `000`, a connection error, and exit status `1`. Then rerun `./scripts/health-check.sh` to confirm the normal endpoint still returns HTTP 200.

To pause scheduled checks, run `sudo systemctl disable --now homelab-health.timer`.
