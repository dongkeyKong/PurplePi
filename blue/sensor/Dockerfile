FROM debian:bookworm-slim

ENV DEBIAN_FRONTEND=noninteractive

# In Debian bookworm-slim multi-arch QEMU builds, suricata triggers systemd daemon post-installs.
# We create a dummy /usr/sbin/policy-rc.d so service start calls exit 101 cleanly without failing apt.
RUN echo '#!/bin/sh\nexit 101' > /usr/sbin/policy-rc.d && \
    chmod +x /usr/sbin/policy-rc.d && \
    apt-get update && apt-get install -y --no-install-recommends \
    suricata \
    iproute2 \
    procps \
    ca-certificates \
    && rm -rf /var/lib/apt/lists/* /usr/sbin/policy-rc.d

RUN mkdir -p /var/log/suricata /etc/suricata/rules

COPY suricata.yaml /etc/suricata/suricata.yaml
COPY local.rules /etc/suricata/rules/local.rules
COPY entrypoint.sh /entrypoint.sh

RUN chmod +x /entrypoint.sh

ENTRYPOINT ["/entrypoint.sh"]
