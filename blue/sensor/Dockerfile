FROM debian:bookworm-slim

ENV DEBIAN_FRONTEND=noninteractive
ENV DEBCONF_NONINTERACTIVE_SEEN=true

RUN set -eux; \
    echo "exit 101" > /usr/sbin/policy-rc.d; \
    chmod +x /usr/sbin/policy-rc.d; \
    dpkg-divert --local --rename --add /sbin/initctl; \
    ln -sf /bin/true /sbin/initctl; \
    apt-get update; \
    apt-get install -y --no-install-recommends \
        suricata \
        iproute2 \
        procps \
        ca-certificates; \
    rm -rf /var/lib/apt/lists/*; \
    rm -f /usr/sbin/policy-rc.d

RUN mkdir -p /var/log/suricata /etc/suricata/rules

COPY suricata.yaml /etc/suricata/suricata.yaml
COPY local.rules /etc/suricata/rules/local.rules
COPY entrypoint.sh /entrypoint.sh

RUN chmod +x /entrypoint.sh

ENTRYPOINT ["/entrypoint.sh"]
