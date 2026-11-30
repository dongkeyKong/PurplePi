FROM debian:bookworm-slim

ENV DEBIAN_FRONTEND=noninteractive

# Configure apt to never start daemons during install in containers,
# and use printf to guarantee proper newlines in policy-rc.d
RUN printf '#!/bin/sh\nexit 101\n' > /usr/sbin/policy-rc.d && \
    chmod 755 /usr/sbin/policy-rc.d && \
    apt-get update && \
    apt-get install -y --no-install-recommends \
        suricata \
        iproute2 \
        procps \
        ca-certificates && \
    rm -rf /var/lib/apt/lists/* /usr/sbin/policy-rc.d

RUN mkdir -p /var/log/suricata /etc/suricata/rules

COPY suricata.yaml /etc/suricata/suricata.yaml
COPY local.rules /etc/suricata/rules/local.rules
COPY entrypoint.sh /entrypoint.sh

RUN chmod +x /entrypoint.sh

ENTRYPOINT ["/entrypoint.sh"]
