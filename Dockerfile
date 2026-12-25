FROM alpine:3.23
RUN apk add --no-cache dnsmasq bind-tools libcap-utils && setcap cap_net_bind_service=ep /usr/sbin/dnsmasq && dnsmasq --version
COPY --chmod=0555 run.sh /usr/local/bin/oak-dns
USER 65534:65534
ENTRYPOINT ["/usr/local/bin/oak-dns"]
