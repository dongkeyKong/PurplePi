FROM kalilinux/kali-rolling:latest

ENV DEBIAN_FRONTEND=noninteractive

# Install essential CLI tools, native Kali packages for AD & network tooling,
# and system build dependencies for Python packages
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
    python3-dev \
    gcc \
    libffi-dev \
    libssl-dev \
    cargo \
    rustc \
    ttyd \
    hydra \
    smbclient \
    tcpdump \
    procps \
    jq \
    less \
    python3-impacket \
    python3-ldap3 \
    python3-requests \
    python3-bloodhound \
    && rm -rf /var/lib/apt/lists/*

# Install netexec (and virtualenv tools) using clean flags
ENV VIRTUAL_ENV=/opt/venv
RUN python3 -m venv --system-site-packages $VIRTUAL_ENV
ENV PATH="$VIRTUAL_ENV/bin:$PATH"

RUN pip install --no-cache-dir --upgrade pip setuptools wheel && \
    pip install --no-cache-dir --break-system-packages netexec || \
    pip install --no-cache-dir netexec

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
