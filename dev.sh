#!/usr/bin/env bash
set -euo pipefail

cd "$(dirname "$0")"

START_PORT=8000
MAX_ATTEMPTS=50

port_in_use() {
  local port="$1"
  if command -v lsof >/dev/null 2>&1; then
    lsof -i "TCP:${port}" -sTCP:LISTEN >/dev/null 2>&1
  else
    (exec 3<>"/dev/tcp/127.0.0.1/${port}") 2>/dev/null && { exec 3<&-; exec 3>&-; return 0; } || return 1
  fi
}

port="$START_PORT"
attempt=0
while port_in_use "$port"; do
  attempt=$((attempt + 1))
  if [ "$attempt" -ge "$MAX_ATTEMPTS" ]; then
    echo "Could not find a free port after checking ${START_PORT}-${port}." >&2
    exit 1
  fi
  port=$((port + 1))
done

url="http://localhost:${port}"
echo "Serving Triangle Vision at ${url}"

if command -v open >/dev/null 2>&1; then
  ( sleep 0.5 && open "$url" ) &
fi

exec python3 -m http.server "$port"
