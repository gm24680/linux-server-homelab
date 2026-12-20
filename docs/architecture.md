
# Homelab Architecture

## Overview

The lab started with an Ubuntu Server virtual machine. The current Ubuntu host runs on a repurposed PC, and I administer it from macOS Terminal over SSH.

The Ubuntu server runs Nginx to serve a webpage over HTTP. UFW controls which incoming connections are permitted.

## Architecture Diagram

The [infrastructure diagram](../README.md#infrastructure) shows the lab network, the Ubuntu host, and the scheduled health check.

## Components

- **Mac** for SSH administration and HTTP verification from the lab network.
- **Ubuntu Server** runs OpenSSH, UFW, Nginx, and systemd.
- **OpenSSH:** Provides encrypted remote terminal access.
- **UFW:** Applies firewall rules to incoming network traffic.
- **Nginx:** Serves the HTTP webpage on TCP port 80.
- **Health monitoring** uses a [systemd timer and service](monitoring.md) to probe Nginx over loopback and write results to the journal after installation.

## Verification

On the Ubuntu host, check the firewall policy, listening ports, Nginx configuration, and local response.

```bash
hostname
sudo ufw status verbose
sudo ss -tlnp
sudo nginx -t
systemctl is-active nginx
curl -I http://localhost
```

The local HTTP test returned `200 OK`. To check the network path, run `curl -I http://agents` from the Mac using the hostname or lab address that resolves to the Ubuntu host.
