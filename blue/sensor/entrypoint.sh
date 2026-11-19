#!/bin/bash
set -e

# Detect active virtual bridge interface on the host
IFACE=$(ip route | grep '172.20.20.0' | awk '{print $3}' | head -n1)
if [ -z "$IFACE" ]; then
    IFACE="eth0"
fi

echo "[*] Suricata IDS monitoring network interface: $IFACE..."
exec suricata -c /etc/suricata/suricata.yaml -i "$IFACE" --runmode autofp
