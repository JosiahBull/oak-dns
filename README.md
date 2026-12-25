# Oak DNS

Oak runs dnsmasq for private DNS over Tailscale. It waits for the configured IPv4
address on `tailscale0` and restarts dnsmasq if the interface is recreated.

## Configuration

Run the container in the network namespace that owns `tailscale0`. Mount your
private `dnsmasq.conf` read-only at `/config/dnsmasq.conf`. The image ships
without DNS records.

Set `DNS_BIND_IP` to Oak’s Tailscale IPv4 address and `DNS_HEALTH_NAME` to a
hostname that resolves only to that address. For example, with
`DNS_BIND_IP=100.64.0.10` and `DNS_HEALTH_NAME=oak.test`, use this minimal config
for local records only.

```ini
bind-interfaces
listen-address=100.64.0.10
no-resolv
host-record=oak.test,100.64.0.10
```

Run `oak-dns check` inside the container to verify that the address is present
and dnsmasq returns the expected answer.

## Build and test

```sh
docker build -t test-image .
sh test.sh
```

Pushes to `main` publish the tested amd64 image to `ghcr.io/josiahbull/oak-dns`
with both the commit SHA and `latest` tags.
