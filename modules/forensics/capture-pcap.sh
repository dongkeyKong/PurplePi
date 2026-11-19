#!/usr/bin/env bash
set -e

DURATION=${1:-30}
TIMESTAMP=$(date +"%Y%m%d_%H%M%S")
PCAP_DIR="./logs/pcaps"
PCAP_FILE="$PCAP_DIR/traffic_capture_${TIMESTAMP}.pcap"

mkdir -p "$PCAP_DIR"

echo "========================================================================"
echo " [FORENSICS] Live Network Packet Capture (PCAP Collector)"
echo " Capturing all traffic across Red & Blue virtual subnets for ${DURATION}s..."
echo "========================================================================"

# Identify the bridge interface or default docker bridge
docker run --rm --net=host -v "$(pwd)/logs/pcaps:/pcaps" tcpdump/tcpdump \
    -i any "net 172.20.0.0/16" -G "$DURATION" -W 1 -w "/pcaps/traffic_capture_${TIMESTAMP}.pcap" || true

echo ""
echo "[+] Packet Capture Saved: $PCAP_FILE"
echo "[*] You can copy this PCAP file to your workstation and open in Wireshark:"
echo "    wireshark $PCAP_FILE"
