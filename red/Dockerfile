FROM kalilinux/kali-rolling:latest

ENV DEBIAN_FRONTEND=noninteractive

# Install essential CLI tools, Python, network tools, and ttyd (web terminal)
RUN apt-get update && apt-get install -y --no-install-recommends \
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
    ttyd \
    hydra \
    smbclient \
    tcpdump \
    procps \
    jq \
    less \
    && rm -rf /var/lib/apt/lists/*

# Install modern Active Directory attack tools via pipx / python venv
ENV VIRTUAL_ENV=/opt/venv
RUN python3 -m venv $VIRTUAL_ENV
ENV PATH="$VIRTUAL_ENV/bin:$PATH"

RUN pip install --no-cache-dir \
    impacket \
    netexec \
    bloodhound \
    requests \
    ldap3

WORKDIR /workspace

# Copy helper scripts, scenarios, menu selector, and CTF submitter
COPY entrypoint.sh /entrypoint.sh
COPY attacks/ /workspace/attacks/
COPY scenarios/ /workspace/scenarios/
COPY choose-scenario.sh /workspace/choose-scenario.sh
COPY submit-flag.sh /workspace/submit-flag.sh

RUN chmod +x /entrypoint.sh /workspace/choose-scenario.sh /workspace/submit-flag.sh && \
    chmod -R +x /workspace/attacks/ /workspace/scenarios/

EXPOSE 7681

ENTRYPOINT ["/entrypoint.sh"]
