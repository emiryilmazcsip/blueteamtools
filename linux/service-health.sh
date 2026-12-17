#!/usr/bin/env bash
# Check systemd state and a local TCP connection for each service:port pair.
set -euo pipefail
if (($#==0)); then echo 'Usage: bash service-health.sh service:port [service:port ...]' >&2; exit 2; fi
for item in "$@"; do
  [[ $item =~ ^[A-Za-z0-9_.@-]+:[0-9]+$ ]] || { echo "Invalid service:port: $item" >&2; exit 2; }
  service=${item%:*}; port=${item##*:}
  state=$(systemctl is-active "$service" 2>/dev/null || true)
  # The short TCP timeout keeps checks fast when a service is down.
  if timeout 2 bash -c 'exec 3<>/dev/tcp/127.0.0.1/$1' _ "$port" 2>/dev/null; then tcp=open; else tcp=closed; fi
  printf '%-25s service=%-12s local-tcp-%s=%s\n' "$service" "${state:-unknown}" "$port" "$tcp"
done
