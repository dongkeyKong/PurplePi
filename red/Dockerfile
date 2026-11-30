FROM kalilinux/kali-rolling:latest

ENV DEBIAN_FRONTEND=noninteractive
ENV DEBCONF_NONINTERACTIVE_SEEN=true

RUN set -eux; \
    echo "exit 101" > /usr/sbin/policy-rc.d; \
    chmod +x /usr/sbin/policy-rc.d; \
    apt-get update; \
    apt-get install -y --no-install-recommends \
        ca-certificates \
        curl \
        wget \
        git \
        nmap \
        netcat-openbsd \
        iproute2 \
        iputils-ping \
        dnsutils \
        python3 \
        python3-pip \
        python3-venv \
        python3-dev \
        gcc \
        libffi-dev \
        libssl-dev \
        ttyd \
        hydra \
        smbclient \
        tcpdump \
        procps \
        jq \
        less; \
    apt-get install -y --no-install-recommends \
        python3-impacket \
        python3-ldap3 \
        python3-requests || true; \
    rm -rf /var/lib/apt/lists/*; \
    rm -f /usr/sbin/policy-rc.d

ENV VIRTUAL_ENV=/opt/venv
RUN python3 -m venv --system-site-packages $VIRTUAL_ENV
ENV PATH="$VIRTUAL_ENV/bin:$PATH"

RUN pip install --no-cache-dir --upgrade pip setuptools wheel && \
    pip install --no-cache-dir netexec bloodhound requests ldap3 impacket || true

WORKDIR /workspace

COPY entrypoint.sh /entrypoint.sh
COPY attacks/ /workspace/attacks/
COPY scenarios/ /workspace/scenarios/
COPY choose-scenario.sh /workspace/choose-scenario.sh
COPY submit-flag.sh /workspace/submit-flag.sh

RUN chmod +x /entrypoint.sh /workspace/choose-scenario.sh /workspace/submit-flag.sh && \
    chmod -R +x /workspace/attacks/ /workspace/scenarios/

EXPOSE 7681

ENTRYPOINT ["/entrypoint.sh"]
