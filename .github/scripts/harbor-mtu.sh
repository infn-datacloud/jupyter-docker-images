#!/usr/bin/env bash
# Find an MTU that lets the runner reach the registry and set it on the route
# to that host only. Usage: harbor-mtu.sh <registry host>
set -euo pipefail
host="$1"
ip="$(getent ahostsv4 "$host" | awk 'NR == 1 {print $1}')"
read -r _ _ gw _ dev _ < <(ip -4 route get "$ip")

reachable() {
  for _ in 1 2 3; do
    curl -sS -o /dev/null --max-time 10 "https://$host/v2/" || return 1
  done
}

for mtu in 1500 1400 1300 1200; do
  sudo ip route replace "$ip/32" via "$gw" dev "$dev" mtu "$mtu" advmss "$((mtu - 40))"
  if reachable; then
    echo "$host ($ip): OK with MTU $mtu"
    exit 0
  fi
  echo "$host ($ip): no TLS with MTU $mtu"
done
echo "::error::$host is not reachable from this runner with any MTU"
exit 1
