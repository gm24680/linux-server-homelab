#!/bin/bash

echo "===== SERVER HEALTH REPORT ====="
echo "Date: $(date)"
echo "Hostname: $(hostname)"

echo
echo "===== SYSTEM UPTIME ====="
uptime

echo
echo "===== MEMORY USAGE ====="
free -h

echo
echo "===== DISK USAGE ====="
df -h /

echo
echo "===== NGINX STATUS ====="
nginx_active=false
if systemctl is-active --quiet nginx; then
    echo "Nginx is RUNNING"
    nginx_active=true
else
    echo "Nginx is NOT RUNNING"
fi

echo
echo "===== HTTP TEST ====="

health_url=${HOMELAB_HEALTH_URL:-http://localhost}
http_code=$(curl --silent --show-error --max-time 5 --output /dev/null \
    --write-out '%{http_code}' -- "$health_url")
curl_result=$?

echo "HTTP Status: ${http_code:-000}"

if [[ $curl_result -ne 0 ]]; then
    echo "ERROR: Could not connect to the web server" >&2
    exit 1
elif [[ $http_code != 200 ]]; then
    echo "WARNING: Unexpected HTTP response" >&2
    exit 1
elif [[ $nginx_active == false ]]; then
    echo "ERROR: Nginx service check failed" >&2
    exit 1
fi

echo "SUCCESS: Web server is responding normally"
