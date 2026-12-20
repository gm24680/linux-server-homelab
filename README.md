
# Linux Server Administration & Network Security Homelab

## Project Overview

This project documents my experience deploying, configuring, and troubleshooting an Ubuntu Server.

The goal was to develop practical skills in Linux administration, networking, web server management, and system security.

## Technologies Used

- Ubuntu Server
- SSH / OpenSSH
- UFW Firewall
- Nginx
- systemd / systemctl
- journalctl
- Linux command-line utilities

## Infrastructure

I deployed Ubuntu Server on my old PC and configured remote access over SSH.

The server hosts an Nginx web service accessible over HTTP within my lab network.

```mermaid
flowchart TD
    Client["Mac on lab network"]
    subgraph Server["Ubuntu Server on a repurposed PC"]
        UFW["UFW firewall"]
        SSH["OpenSSH"]
        Nginx["Nginx website"]
        Timer["systemd health timer"]
        Service["Health check service"]
        Journal["systemd journal"]
        UFW -->|TCP 22| SSH
        UFW -->|TCP 80| Nginx
        Timer --> Service
        Service -->|Local HTTP| Nginx
        Service --> Journal
    end
    Client --> UFW
```

See the [architecture notes](docs/architecture.md) for the host and network checks.

## Implementation

### Remote Administration
- Configured SSH access to the Ubuntu server.
- Verified remote access from macOS Terminal.

### Network Security
- Enabled UFW with a default-deny incoming policy.
- Configured rules permitting SSH (TCP 22) and HTTP (TCP 80).
- Tested web connectivity with different firewall rules.

### Web Server Administration
- Installed and configured Nginx.
- Hosted a local HTTP webpage.

- Managed Nginx using systemctl.
- Verified connectivity using curl and ss.

### Troubleshooting
- Inspected service logs using journalctl.
- Investigated Nginx configuration errors.
- Identified file-permission errors during configuration testing.
- Validated configurations using nginx -t.

## Verification
- Confirmed Nginx was running.
- Verified HTTP/1.1 200 OK using curl.
- Validated the production Nginx configuration successfully.

The [firewall configuration lab](docs/firewall-configuration.md) and [troubleshooting exercises](docs/troubleshooting.md) cover Nginx configuration errors, local and remote connectivity, and a missing systemd timer.

## Automated Server Health Monitoring

Developed a Bash script to collect server health information, including:

- System uptime and load averages
- Memory and disk utilization
- Nginx service availability
- HTTP response status

The repo provides a systemd oneshot service and a five-minute timer. The check succeeds when Nginx is active and the local endpoint returns HTTP 200.

### Running the Script

```bash
./scripts/health-check.sh
```

### Installing and Verifying the Timer

The [monitoring runbook](docs/monitoring.md) shows how to install the units on Ubuntu, check the next run, and confirm the result in the journal.

## Next Steps

- Capture a successful timer-triggered run on the current Ubuntu host.
- Run the controlled HTTP failure exercise and record the exit status.

## Future Improvements

- Add automated failure notifications.
- Implement CPU, memory, and disk usage thresholds.
- Expand monitoring to multiple servers.
- Explore Docker and cloud infrastructure.
