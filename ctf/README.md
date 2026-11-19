# 🏁 Capture The Flag (CTF) Challenge Guide

The **Red vs Blue Pi** homelab contains 5 hidden cryptographic flags across the targets. Practice your adversary tactics to find and capture all five!

---

### How to Submit Flags
Inside your **Red Team Web Terminal** (`http://<pi-ip>:7681`), submit captured flags:
```bash
/workspace/submit-flag.sh FLAG{...}
```

---

### The 5 Challenges

| Challenge | Target | Difficulty | Objective |
| :--- | :--- | :--- | :--- |
| **Flag 1: The Perimeter Leak** | `http://172.20.20.20:8080` | Easy | Exploit the diagnostic command injection vector to read `/secret_flag.txt`. |
| **Flag 2: The Service Ticket** | `172.20.20.10` (Active Directory) | Medium | Kerberoast the `svc_sql` account and inspect its custom LDAP attributes or crack its password. |
| **Flag 3: The Pre-Auth Bypass** | `172.20.20.10` (Active Directory) | Medium | Harvest the AS-REP hash for `svc_backup` and crack the hashcat plaintext secret. |
| **Flag 4: Domain Takeover** | `172.20.20.10` (Active Directory) | Hard | Execute a DCSync replication attack and extract the Flag embedded in the NTDS database. |
| **Flag 5: The Covert Whisper** | Network Wire / Suricata Logs | Hard | Decode the base64 payload hidden in the DNS exfiltration tunnel queries. |
