#!/bin/sh
set -eu

cfg=/config/dnsmasq.conf
ip=${DNS_BIND_IP:?set DNS_BIND_IP}
name=${DNS_HEALTH_NAME:?set DNS_HEALTH_NAME}

# A recreated tailscale0 can have the same address but a new interface index.
check_addr() {
  ip -o -4 addr show dev tailscale0 2>/dev/null |
    awk -v ip="$ip" '$4 == ip "/32" { print $1 }'
}

# Require both the local address and a single matching A record.
if [ "${1:-}" = check ]; then
  [ -n "$(check_addr)" ] &&
    [ "$(dig @"$ip" +tries=1 +time=2 +short "$name" A)" = "$ip" ]
  exit $?
fi

# Report configuration errors even if Tailscale isn't ready yet.
dnsmasq --test --conf-file="$cfg"

child=
stop_server() {
  if [ -n "$child" ]; then
    kill "$child" 2>/dev/null || true
    wait "$child" 2>/dev/null || true
    child=
  fi
}

trap 'stop_server; exit 0' INT TERM

# A hold file delays the first start only.
while [ -f /config/hold ]; do
  sleep 0.1
done

while :; do
  iface=$(check_addr)
  if [ -z "$iface" ]; then
    echo "Waiting for Oak Tailscale address"
    until [ -n "$iface" ]; do
      sleep 2
      iface=$(check_addr)
    done
  fi

  echo "Starting private DNS on tailscale0 (index $iface)"
  dnsmasq --keep-in-foreground --conf-file="$cfg" &
  child=$!

  # Stop the old listener before waiting for the address to return.
  while kill -0 "$child" 2>/dev/null; do
    sleep 2
    if [ "$iface" != "$(check_addr)" ]; then
      echo "Tailscale address or interface changed"
      stop_server
      break
    fi
  done

  # Only stop_server clears child. Any other exit should fail the container.
  if [ -n "$child" ]; then
    wait "$child" || exit $?
    exit 1
  fi
done
