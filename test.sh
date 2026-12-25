#!/bin/sh
set -eu

# Check the entrypoint syntax without needing Tailscale or private records.
docker run --rm --network none \
  --entrypoint sh test-image -n /usr/local/bin/oak-dns

# Check that dnsmasq can run its config test with minimal privileges.
docker run --rm --network none \
  --read-only --cap-drop ALL --cap-add NET_BIND_SERVICE \
  --entrypoint dnsmasq test-image --test --conf-file=/dev/null
