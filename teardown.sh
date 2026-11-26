#!/usr/bin/env bash
set -e

echo "[*] Stopping and tearing down Red vs Blue Pi CyberLab..."

# 1. Clean up any SOAR auto-containment rules injected into DOCKER-USER chain
if command -v iptables &>/dev/null; then
    echo "[*] Cleaning up SOAR auto-containment iptables rules..."
    iptables -D DOCKER-USER -s 172.20.10.100 -j DROP 2>/dev/null || true
fi

# 2. Stop and remove all containers, networks, and volumes
docker compose down -v --remove-orphans

echo "[+] Cleaned up all containers, SOAR containment rules, and virtual networks."
