#!/bin/sh
set -eu
cd "$(dirname "$0")"
if command -v sha256sum >/dev/null 2>&1; then
    sha256sum -c SHA256SUMS
else
    shasum -a 256 -c SHA256SUMS
fi
docker load -i napcat-4.9.26-linux-amd64.tar.gz
docker compose -f compose.yaml up -d
printf '%s\n' 'WebUI: http://127.0.0.1:6099/webui/' 'View your token locally: docker compose exec napcat cat /app/napcat/config/webui.json'
