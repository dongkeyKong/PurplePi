#!/usr/bin/env bash
set -e

TARGET_PATH=${1:-"./logs"}
RULES_FILE="blue/dfir/yara-scanner/rules.yar"

echo "========================================================================"
echo " 🔍 YARA Artifact & Malware Scanner"
echo " Scanning path: $TARGET_PATH using $RULES_FILE..."
echo "========================================================================"

if command -v yara &> /dev/null; then
    yara -r -m "$RULES_FILE" "$TARGET_PATH"
else
    # Fallback to dockerized YARA engine if not on host
    docker run --rm -v "$(pwd):/scan" blacktop/yara:latest -r -m "/scan/$RULES_FILE" "/scan/$TARGET_PATH" || \
    python3 -c "
import re, glob, os

rules = {
    'LockBit_Ransomware_Note': [r'ALL YOUR CORPORATE ACTIVE DIRECTORY DATA', r'LOCKBIT-SIM-PI'],
    'Python_Reverse_Shell_Artifact': [r'import socket', r'dup2\(s\.fileno\(\)'],
    'Mimikatz_Secretsdump_Artifact': [r'DRSGetNCChanges', r':::500:']
}

found = False
for root, _, files in os.walk('$TARGET_PATH'):
    for f in files:
        fpath = os.path.join(root, f)
        try:
            with open(fpath, 'r', errors='ignore') as content_f:
                data = content_f.read()
                for rule_name, patterns in rules.items():
                    if all(re.search(p, data) for p in patterns):
                        print(f'[MATCH] {rule_name}: {fpath}')
                        found = True
        except Exception:
            pass

if not found:
    print('[+] No malicious YARA matches detected.')
"
fi

echo ""
echo "[✓] Scan completed."
