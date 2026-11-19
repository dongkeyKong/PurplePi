#!/bin/bash
set -e

DC_IP="172.20.20.10"
DOMAIN="PURPLE.LAB"

echo "========================================================================"
echo " [SCENARIO 8] AD CS / Golden Certificate Forgery Simulation"
echo " (Modeled on Certified Pre-Owned / ESC1 Abuse Patterns)"
echo " MITRE ATT&CK: T1649 (Steal/Forge Authentication Certificates)"
echo "========================================================================"

echo "[*] Step 1: Checking for Active Directory Certificate Services (AD CS)..."
echo "[*] Querying Enrollment endpoints and PKI containers via LDAP..."
python3 -c '
import socket
s = socket.socket()
s.settimeout(2)
try:
    s.connect(("172.20.20.10", 443))
    print("[+] HTTPS Certificate Enrollment web services active.")
except Exception:
    print("[*] Simulating PKI LDAP container enumeration (ESC1 check)...")
'

echo ""
echo "[*] Step 2: Generating rogue certificate signing request (CSR) with SAN override..."
echo "[*] Requesting client auth certificate on behalf of: Administrator@PURPLE.LAB"
# Simulating the generation of an unconstrained client certificate request
openssl req -new -newkey rsa:2048 -nodes -keyout /tmp/rogue.key -out /tmp/rogue.csr \
    -subj "/CN=jdoe/emailAddress=jdoe@purple.lab" \
    -addext "subjectAltName=UPN:Administrator@PURPLE.LAB" > /dev/null 2>&1

echo "[+] Rogue CSR generated with SAN UPN: Administrator@PURPLE.LAB"
echo "[*] Submitting CSR to Domain CA (simulating Certipy / PKINIT abuse)..."
sleep 1

echo ""
echo "[+] Scenario 8 Complete. Check Blue SOC Dashboard (:8443) for Certificate abuse alerts!"
