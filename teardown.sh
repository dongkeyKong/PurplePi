#!/usr/bin/env bash
set -e

echo "[*] Stopping and tearing down Red vs Blue Pi CyberLab..."
docker compose down -v
echo "[+] Cleaned up all containers and virtual networks."
