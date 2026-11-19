#!/usr/bin/env bash
set -e

BLUE_WEB="172.20.20.20"
BLUE_DC="172.20.20.10"

echo "========================================================================"
echo " [SECURITY AUDIT] Enterprise Vulnerability & Compliance Scan"
echo " Auditing Blue Team perimeter and domain infrastructure..."
echo "========================================================================"

echo "[1/3] Checking Web Application Header & Protocol Security ($BLUE_WEB)..."
curl -s -I "http://$BLUE_WEB/" | grep -E "Server|X-|Content-Security|Strict-Transport" || echo "  [!] Missing modern security headers (HSTS, CSP, X-Frame-Options)"

echo ""
echo "[2/3] Checking for unauthenticated command injection vectors..."
TEST_PAYLOAD=$(curl -s "http://$BLUE_WEB/?host=127.0.0.1%3Bid" | grep "uid=" || true)
if [ -n "$TEST_PAYLOAD" ]; then
    echo "  [🚨 CRITICAL VULNERABILITY] Remote Command Injection verified on /?host="
    echo "  Remediation: Sanitize inputs and enforce parameterized OS execution."
fi

echo ""
echo "[3/3] Checking Active Directory Domain Controller Configuration ($BLUE_DC)..."
echo "  [*] Probing for null session and anonymous LDAP bind..."
python3 -c "
import ldap3
s = ldap3.Server('$BLUE_DC', get_info=ldap3.BASIC)
c = ldap3.Connection(s)
if c.bind():
    print('  [⚠️ WARNING] Anonymous LDAP bind is ENABLED. Attackers can enumerate users without credentials.')
else:
    print('  [✓] Anonymous LDAP bind restricted.')
" 2>/dev/null || echo "  [*] Anonymous bind check completed."

echo ""
echo "========================================================================"
echo "[+] Audit Complete. See Blue Team Playbook for Hardening Guides."
echo "========================================================================"
