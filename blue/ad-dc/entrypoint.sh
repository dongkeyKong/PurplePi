#!/bin/bash
set -e

REALM=${REALM:-PURPLE.LAB}
DOMAIN=${DOMAIN:-PURPLE}
ADMIN_PASS=${ADMIN_PASS:-P@ssw0rd123!}

# Check if Samba AD is already provisioned
if [ ! -f /var/lib/samba/private/sam.ldb ]; then
    echo "[*] Provisioning fresh Samba 4 Active Directory domain: $REALM..."
    rm -f /etc/samba/smb.conf /etc/krb5.conf

    samba-tool domain provision \
        --use-rfc2307 \
        --realm="$REALM" \
        --domain="$DOMAIN" \
        --server-role=dc \
        --dns-backend=SAMBA_INTERNAL \
        --adminpass="$ADMIN_PASS"

    cp /var/lib/samba/private/krb5.conf /etc/krb5.conf

    # Start Samba in background briefly to seed vulnerable objects
    samba -D
    sleep 3
    /seed-vulnerabilities.sh
    pkill samba || true
    sleep 2
fi

echo "[+] Starting Samba 4 AD DC in foreground..."
exec samba -F -i -M single
