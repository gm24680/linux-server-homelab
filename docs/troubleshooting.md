
# Nginx Troubleshooting Lab

## Objective

Practice diagnosing Nginx configuration, permissions, network reachability, and systemd scheduling on the lab server.

## Environment

- Ubuntu Server
- Nginx web server
- SSH remote administration
- systemd service manager

## Scenario 1: Invalid Nginx Directive

I created a separate Nginx configuration file containing an intentionally invalid directive.

Error:

```text
unknown directive "invalid_directive"
```

The configuration test identified the invalid directive and its line number.

**Resolution:** Removed the unsupported directive and tested the configuration again.

To reproduce this in a temporary directory, create a minimal configuration and run the syntax check.

```bash
lab_dir=$(mktemp -d)
cat > "$lab_dir/broken.conf" <<'NGINX'
error_log stderr;
pid nginx.pid;
events {}
invalid_directive on;
NGINX
nginx -t -e stderr -p "$lab_dir/" -c "$lab_dir/broken.conf"
```

Use the line number from the error to locate the directive. Remove it in a copy and verify that the syntax check succeeds.

```bash
nl -ba "$lab_dir/broken.conf"
sed '/^invalid_directive /d' "$lab_dir/broken.conf" > "$lab_dir/fixed.conf"
nginx -t -e stderr -p "$lab_dir/" -c "$lab_dir/fixed.conf"
```

## Scenario 2: File Permission Error

After correcting the syntax, the configuration test reported:

```text
open() "/run/nginx.pid" failed
(13: Permission denied)
```

The regular Linux user did not have permission to access the required system file.

**Resolution:** Configured a PID file path inside my home directory for the isolated test environment.

## Scenario 3: Duplicate Directives

While editing the test configuration, I encountered duplicate `events` and `pid` directives.

**Resolution:** Inspected the configuration using:

```bash
cat -n ~/nginx-lab/broken.conf
```

This helped verify the file contents and line numbers.

## Scenario 4: Access Log Permissions

The configuration test also encountered an access log permissions error:

```text
open() "/var/log/nginx/access.log" failed
(13: Permission denied)
```

I verified that running the configuration test with appropriate elevated permissions succeeded.

## Scenario 5: Local HTTP Works but the Mac Cannot Reach Nginx

On Ubuntu, check that Nginx is active and listening, then inspect the firewall rules.

```bash
systemctl is-active nginx
curl -I http://localhost
sudo ss -tlnp
sudo ufw status verbose
```

On the Mac, run `curl -I --max-time 5 http://agents` using the hostname or address that resolves on your lab network. If Ubuntu returns `200 OK` and the Mac times out, check the server address, whether Nginx listens on the lab interface, and whether UFW permits TCP 80 from the client. See the [firewall configuration lab](firewall-configuration.md).

## Scenario 6: Manual Check Passes and systemd Cannot Find the Timer

On `agents`, the manual health script returned HTTP 200 while `systemctl status homelab-health.timer` reported `Unit homelab-health.timer could not be found`. The manual run confirmed the web server was healthy. The systemd result showed that the named timer was unavailable on that host.

Check that you are on the intended host and that the system manager can see the timer.

```bash
hostname
systemctl list-unit-files homelab-health.timer homelab-health.service
```

Install the unit files from the checkout and verify the service and its next run. See the [monitoring runbook](monitoring.md#install-on-ubuntu).

If the timer is present but the service fails, inspect the last run and its journal.

```bash
systemctl show homelab-health.service -p Result -p ExecMainStatus
sudo journalctl -u homelab-health.service -n 25 --no-pager
```

`status=203/EXEC` points to a problem launching the script. Check that `/usr/local/libexec/homelab/health-check.sh` exists and is executable. If the script ran and reported an HTTP error, check Nginx and the local endpoint.

## Final Verification

I confirmed the working Nginx service was healthy using:

```bash
sudo nginx -t
systemctl is-active nginx
curl -I http://localhost
```

Results:

- Configuration test successful
- Nginx service active
- HTTP/1.1 200 OK

## Lessons Learned

1. Configuration syntax errors are different from operating system permission errors.
2. Nginx diagnostic messages help identify the cause and location of errors.
3. Testing configurations before applying them reduces the risk of service disruption.
4. Linux services, configuration files, logs, and permissions are interconnected.
5. A structured troubleshooting process is more effective than repeatedly restarting services.
