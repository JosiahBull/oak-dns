#!/bin/sh
set -eu
docker run --rm --network none --entrypoint sh test-image -n /usr/local/bin/oak-dns
docker run --rm --network none --read-only --cap-drop ALL --cap-add NET_BIND_SERVICE --entrypoint dnsmasq test-image --test --conf-file=/dev/null
