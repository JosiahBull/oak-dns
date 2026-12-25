# Oak DNS

Private DNS service on the Tailscale interface. Mount the private dnsmasq.conf under /config read-only, supply DNS_BIND_IP and DNS_HEALTH_NAME, and use the check subcommand for health checks. The image contains no site DNS records. The default branch publishes a tested amd64 image under latest and the Git revision.
