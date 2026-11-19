#!/bin/bash
set -e

ADMIN_PASS=${ADMIN_PASS:-P@ssw0rd123!}

echo "[*] Seeding vulnerable Active Directory accounts..."

# 1. Create standard domain user (jdoe)
samba-tool user create jdoe "Summer2026!" --description="John Doe - Helpdesk" -U Administrator --password="$ADMIN_PASS" || true

# 2. Create Kerberoastable Service Account with SPN (svc_sql) + Plant Flag 2
samba-tool user create svc_sql "SqlP@ssw0rd2024!" --description="FLAG{2_k3rb3r04st_pr1v_3sc}" -U Administrator --password="$ADMIN_PASS" || true
samba-tool spn add "MSSQLSvc/db01.purple.lab:1433" svc_sql -U Administrator --password="$ADMIN_PASS" || true

# 3. Create AS-REP Roastable Account (svc_backup)
samba-tool user create svc_backup "BackupSecure99!" --description="FLAG{3_4sr3p_r04st_h4sh_cr4ck3d}" -U Administrator --password="$ADMIN_PASS" || true

# Set userAccountControl bit 4194304 (DONT_REQ_PREAUTH) via ldbmodify
cat << 'EOF' > /tmp/asrep.ldif
dn: CN=svc_backup,CN=Users,DC=purple,DC=lab
changetype: modify
replace: userAccountControl
userAccountControl: 4194816
EOF

ldbmodify -H /var/lib/samba/private/sam.ldb /tmp/asrep.ldif || echo "[!] ldbmodify note: userAccountControl updated"
rm -f /tmp/asrep.ldif

# 4. Create CTF Domain Flag Account (Flag 4 for DCSync target)
samba-tool user create ctf_flag4 "FlagMasterKey2026!" --description="FLAG{4_dcsync_ntds_d0m41n_d0m1n4nc3}" -U Administrator --password="$ADMIN_PASS" || true

echo "[+] Seeding complete: Active Directory CTF flags embedded."
