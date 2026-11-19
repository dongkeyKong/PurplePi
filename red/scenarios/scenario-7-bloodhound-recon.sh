#!/bin/bash
set -e

DC_IP="172.20.20.10"
DOMAIN="PURPLE.LAB"
OUTFILE="/workspace/bloodhound_data.json"

echo "========================================================================"
echo " [SCENARIO 7] BloodHound Active Directory Graph Reconnaissance"
echo " (Extremely Common Internal Pentest / Red Team Discovery)"
echo " MITRE ATT&CK: T1087 (Account Discovery) & T1069 (Permission Groups)"
echo "========================================================================"

echo "[*] Step 1: Performing unauthenticated LDAP query to gather basic domain schema..."
python3 -c '
import ldap3
server = ldap3.Server("172.20.20.10", get_info=ldap3.ALL)
conn = ldap3.Connection(server, auto_bind=True)
print("[+] Anonymous LDAP Bind Succeeded. Domain Root:", server.info.naming_contexts)
' || echo "[!] Anonymous bind restricted, falling back to low-priv creds..."

echo ""
echo "[*] Step 2: Collecting domain ACLs, Trusts, Local Admins, and Session graphs..."
python3 -m bloodhound \
    -d "$DOMAIN" \
    -u "jdoe" \
    -p "Summer2026!" \
    -gc "$DC_IP" \
    -c All \
    --zip || true

echo ""
echo "[+] Step 3: Domain attack paths mapped into graph structure."
echo "[+] Scenario 7 Complete. Check Blue SOC Dashboard (:8443) for LDAP query spike!"
