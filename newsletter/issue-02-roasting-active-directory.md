---
subject: "Roasting the Domain: How Attackers Plunder Active Directory on a Pi"
preview_text: "Cracking service accounts with zero domain privileges, and the Suricata signatures that catch them."
author: "SecureBytez Team"
site: "SecureBytez.com"
---

# 📬 SecureBytez Issue #2: Roasting Active Directory

Hey everyone, welcome back to **SecureBytez**!

In **Issue #1**, we set up our $80 Raspberry Pi CyberLab. Today, we put on our Red Team hats and dive into one of the most reliable, ubiquitous tactics seen in internal penetration tests: **Active Directory Roasting**.

If you've ever wondered how attackers gain elevated domain privileges starting with little or no access, this is how.

---

### The Two Flavors of Roasting

#### 1. AS-REP Roasting (Zero Credentials Required!)
* **The Vulnerability**: Some user accounts have the setting *"Do not require Kerberos preauthentication"* turned on.
* **The Exploit**: An attacker doesn't even need a valid password. They simply ask the Domain Controller for an AS-REP ticket for that user (`svc_backup`). The DC obliges and responds with an encrypted ticket encrypted with that user's password hash.
* **The Command**:
  ```bash
  python3 -m impacket.examples.GetNPUsers "PURPLE.LAB/" \
      -usersfile /workspace/attacks/userlist.txt \
      -format hashcat -dc-ip 172.20.20.10 -no-pass
  ```
* **The Catch**: The attacker takes that response offline and cracks it at high speed with `hashcat` or `john` without triggering account lockouts!

#### 2. Kerberoasting (Requires Standard Low-Priv Domain User)
* **The Vulnerability**: Service Principal Names (SPNs) assigned to regular domain accounts (`svc_sql`).
* **The Exploit**: Any valid domain user (like `jdoe`) can legitimately ask the DC for a Kerberos Service Ticket (TGS-REQ) for any service.
* **The Command**:
  ```bash
  python3 -m impacket.examples.GetUserSPNs "PURPLE.LAB/jdoe:Summer2026!" \
      -request -dc-ip 172.20.20.10 -outputfile /workspace/kerberoast.hashes
  ```
* Because that service ticket is encrypted with the service account’s password, the attacker can again crack it offline!

---

### The Blue Team Perspective: Catching the Roast

How does a SOC analyst spot this in the telemetry?

In our **Red vs Blue Pi** lab, our Suricata sensor watches the Kerberos traffic on port 88. 

When you run Scenario 2 from `/workspace/choose-scenario.sh`, glance at your **Blue SOC Dashboard** (`http://<pi-ip>:8443`):

```text
[KERBEROS ABUSE] Kerberos Service Ticket Request (Possible Kerberoasting)
Src: 172.20.10.100:45281 ➔ Dest: 172.20.20.10:88
```

#### Forensic JQ Query
Run this on the host to see the exact timestamp and IP:
```bash
jq -r 'select(.alert.signature | contains("KERBEROS")) | "\(.timestamp) [\(.alert.signature)] \(.src_ip)"' logs/suricata/eve.json
```

---

### The Fix: How to Remediate
1. **Never disable Kerberos pre-authentication** unless legacy compatibility strictly mandates it.
2. **25+ Character Passwords for Service Accounts**: Offline dictionary attacks rely on common words and predictable patterns (`SqlP@ssw0rd!`). Enforcing long, randomized 25+ character passwords makes offline cracking mathematically infeasible.
3. **Use Group Managed Service Accounts (gMSA)**: Let Windows automatically rotate complex 128-character service passwords.

---

### Challenge of the Week: Capture Flag #2 & #3!
If you're running the lab:
- Crack the AS-REP hash for `svc_backup` to reveal **Flag 3**.
- Inspect the description attribute on `svc_sql` to grab **Flag 2**.
- Submit both flags via `/workspace/submit-flag.sh FLAG{...}`!

In **Issue #3**, we break down a full multi-stage **LockBit Ransomware Killchain** from perimeter breach to dropped ransom note.

Until next time, stay sharp!

— **The SecureBytez Team**  
*Read more deep dives at [SecureBytez.com](https://securebytez.com)*
