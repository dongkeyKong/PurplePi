# 🟣 PurplePi: The Pocket Cyber Range
### Dual-Sided Red vs. Blue Adversary Simulation for Raspberry Pi & ARM64 Linux
**Engineered by Jason Dong ([@dongkeykong](https://github.com/dongkeykong)) & [SecureBytez.com](https://securebytez.com)**  
*Official Repository*: [https://github.com/dongkeykong/PurplePi](https://github.com/dongkeykong/PurplePi)

---

<p align="center">
  <img src="https://img.shields.io/badge/Platform-Raspberry%20Pi%204%20%2F%205%20%7C%20Linux%20ARM64-6e40c9?style=for-the-badge&logo=raspberrypi&logoColor=white" alt="Platform">
  <img src="https://img.shields.io/badge/RAM%20Budget-%3C%202.5%20GB%20Total-238636?style=for-the-badge&logo=linux&logoColor=white" alt="RAM Budget">
  <img src="https://img.shields.io/badge/Architecture-7--Container%20Segmented%20Mesh-1f6feb?style=for-the-badge&logo=docker&logoColor=white" alt="Docker">
  <img src="https://img.shields.io/badge/Framework-MITRE%20ATT%26CK%C2%AE%20Aligned-f85149?style=for-the-badge" alt="MITRE">
  <img src="https://img.shields.io/badge/License-CC%20BY--NC--SA%204.0%20%2B%20Commercial-d29922?style=for-the-badge" alt="License">
</p>

<p align="center">
  <b>A complete, self-healing, air-gapped corporate cyber range that fits in your palm.</b><br>
  Dual-perspective threat emulation: execute real Active Directory and perimeter exploits on the left, watch live Suricata NIDS alerts on the right, and auto-quarantine attackers with SOAR firewall rules.
</p>

---

## ⚡ What Makes PurplePi Revolutionary?

Traditional cybersecurity labs demand **$1,000+ power-hungry server racks**, 64GB of RAM, and fragile 40GB Windows Server evaluation VMs. 

**PurplePi changes the game completely**:
- 🪶 **Pocket Footprint**: Runs effortlessly in **less than 2.5 GB of RAM** on a standard $45–$60 **Raspberry Pi 4 (4GB)**, **Pi 5 (4GB/8GB)**, or any 64-bit Linux box.
- ⚡ **Sub-90-Second Instant Spin-Up**: Pulls pre-compiled, optimized multi-arch ARM64 container layers from GitHub Container Registry (GHCR) with automatic local build fallback.
- 🛡️ **Zero Host Network Leakage**: Attacker and target containers live strictly on isolated virtual bridge subnets (`172.20.10.0/24` Red vs `172.20.20.0/24` Blue). It will **never** scan, poison, or disrupt your home Wi-Fi or connected smart home devices.
- 🔄 **The Complete Purple Team Loop**: **Attack ➔ Detect ➔ Contain ➔ Remediate ➔ Re-Verify**. Real Active Directory attacks trigger real Suricata telemetry and real SOAR containment.
- 🖥️ **Split-Screen Dual View (`:8443`)**: Watch cause and effect on a single screen. Red Team Kali shell on the left, live SOC alerts, Canary honeypot stream, and CTF progress on the right.

---

## 🏗️ Battle-Tested Architecture

```text
                        [ Raspberry Pi Physical Host (Pi OS / Debian ARM64) ]
                                                 │
                        [ Linux Virtual Docker Bridge (IP Forwarding Enabled) ]
                   ┌─────────────────────────────┴─────────────────────────────┐
                   ▼                                                           ▼
      🔴 [ RED TEAM LAN: 172.20.10.0/24 ]                         🛡️ [ BLUE TEAM LAN: 172.20.20.0/24 ]
      • Container: red-kali (172.20.10.100)                       • blue-dc (172.20.20.10): Samba 4 AD DC
      • Embedded Web Shell: Port 7681                             • blue-web (172.20.20.20): Web Target (Port 8080)
      • Attack Tools: Impacket, NetExec, BloodHound,              • canary-honeypot (172.20.20.30): SSH Trap (Port 2222)
               Nmap, Hydra, Scenarios Menu, Guided Walkthrough,   • blue-sensor: Suricata IDS sniffing bridge traffic
               10 Enterprise Scenarios, CTF Submitter             • blue-soar: Real-time iptables quarantine engine
                                                                  • blue-dashboard: SOC UI + Canary Feed (Port 8443)
                                                                  • blue/dfir: Triage collector, YARA, Sigma
                                                                  • blue/remediate: Guided Hardening Workshop
```

---

## 🚀 1-Command Fast Deployment

```bash
git clone https://github.com/dongkeykong/PurplePi.git
cd PurplePi
sudo ./setup.sh
```

*(Or inspect and run pre-flight environmental diagnostics first with `./doctor.sh`)*

### 🌐 Access Your Range (Browser Dashboard)

Once deployed, open your browser to the unified SOC dashboard:
- 🛡️ **Split-Screen Cyber Range & SOC Dashboard**: `http://<pi-ip>:8443`
  - *Features embedded Red Kali terminal on the left, live Suricata NIDS alerts on the right, Canary honeypot stream, real-time CTF scoreboard, and 1-click Wireshark PCAP bundle exporter.*
- 🌐 **Vulnerable Web Diagnostic Target**: `http://<pi-ip>:8080`
- 🔴 **Standalone Red Team Web Terminal**: `http://<pi-ip>:7681`

---

## 🎯 The 10 Enterprise Adversary Scenarios

Inside your Red Team terminal (`:7681` or inside the `:8443` split-view), run:
```bash
/workspace/choose-scenario.sh
```

💡 **Interactive Guided Walkthrough Mode**: Press `g` at the menu to toggle between **`[⚡ FAST AUTOMATED]`** and **`[🎓 GUIDED WALKTHROUGH]`**. Guided mode explains the operational objective, breaks down the MITRE ATT&CK technique, and prompts you step-by-step to correlate alerts with the Blue SOC dashboard!

| Level | # | Scenario Name | MITRE ATT&CK | Description |
| :---: | :---: | :--- | :--- | :--- |
| **L1** | **1** | **Web RCE & Reverse Shell** | `T1190` `T1059.004` | Diagnostic command injection delivering an interactive reverse shell. |
| **L1** | **2** | **AD Roasting Suite** | `T1558.003` `T1558.004` | AS-REP Roasting (`svc_backup`) and Kerberoasting (`svc_sql`). |
| **L1** | **3** | **Internal Password Spraying** | `T1110.003` | Low-and-slow authentication attempts across domain targets via NetExec. |
| **L1** | **4** | **Lateral Movement via SMB** | `T1021.002` `T1543.003` | Administrative share discovery and stealth remote command execution (`smbexec`). |
| **L2** | **5** | **LockBit Ransomware Killchain** | `T1486` `T1489` | Foothold ➔ Cred Dump ➔ Lateral Pivot ➔ Ransom Note Drop. *(Triggers SOAR!)* |
| **L2** | **6** | **Edge Gateway Zero-Day Breach** | `T1190` `T1048` | Ivanti/PAN-OS style path traversal with remote memory stage-2 dropper. *(Triggers SOAR!)* |
| **L2** | **7** | **BloodHound AD Graph Recon** | `T1087` `T1069` | Automated LDAP enumeration mapping domain ACL attack paths to Domain Admins. |
| **L3** | **8** | **AD CS / Golden Certificate Forgery** | `T1649` | ESC1 certificate template abuse minting rogue client authentication certificates. |
| **L3** | **9** | **DCSync Directory Replication** | `T1003.006` | Mimicking a Domain Controller via `MS-DRSR` to dump NTDS password hashes. *(Triggers SOAR!)* |
| **L3** | **10** | **Covert Exfiltration (DNS & ICMP)** | `T1048.003` | High-entropy base64 DNS tunneling and custom ICMP payload injection. |

### ⚡ Additional Simulation Engines:
- **Option 11**: Run the full 10-stage enterprise killchain end-to-end in sequence.
- **Option 12**: Start the **Purple Chaos Daemon** (continuous automated background adversary traffic).
- **Option 13**: **Timed Incident Response Speedrun** (Race against a 180-second clock to identify and contain a live APT breach).

---

## 🛡️ Defender Hardening & Remediation Workshop

Complete the true Purple Team lifecycle: **Attack ➔ Detect ➔ Contain ➔ Remediate ➔ Re-Verify**. Run the interactive remediation manager directly on the host:
```bash
chmod +x ./blue/remediate/remediation-lab.sh
./blue/remediate/remediation-lab.sh
```
- **Challenge 1**: Patch the command injection vulnerability in `blue-web` with strict regex input validation. Re-run Scenario 1 to verify the attack fails!
- **Challenge 2**: Remediate AS-REP Roasting on `svc_backup` by enforcing Kerberos Pre-Authentication via LDIF modification.
- **Challenge 3**: Mitigate Kerberoasting on `svc_sql` by removing rogue Service Principal Names.
- **1-Click Reset**: Restores all target environments back to their default vulnerable training state.

---

## 🧰 Professional DFIR & Forensics Suite

- **Live Host Triage Evidence Collector**: Run `./blue/dfir/triage-collector.sh` to acquire process trees, open sockets, and command histories into an investigator package sealed with a SHA256 integrity hash.
- **YARA Malware & Artifact Scanner**: Run `./blue/dfir/yara-scanner/scan-artifacts.sh ./logs` to hunt for webshells, dumped secrets, and ransomware notes.
- **Vendor-Neutral Sigma Rules**: Detection engineering rules ready for SIEM ingestion in `blue/dfir/sigma-rules/`.
- **1-Click Wireshark PCAP & Log Bundle**: Click the export button on the `:8443` dashboard to download a `.zip` containing raw `eve.json` alerts, Canary logs, and live `.pcap` packet captures.

---

## 🏆 Capture The Flag (CTF) Challenges

Five cryptographic flags are planted across the lab environment:
```bash
/workspace/submit-flag.sh FLAG{...}
```

| Flag | Target | Technique |
| :---: | :--- | :--- |
| **Flag 1** | `172.20.20.20:80` | Web command injection foothold (`/secret_flag.txt`) |
| **Flag 2** | `172.20.20.10:88` | Kerberoast `svc_sql` service ticket attribute discovery |
| **Flag 3** | `172.20.20.10:88` | AS-REP Roast hash extraction & offline hashcat cracking (`svc_backup`) |
| **Flag 4** | `172.20.20.10:445` | DCSync replication dump of NTDS database |
| **Flag 5** | Network Wire / DNS | Decode base64 payload concealed inside DNS exfiltration lookups |

🎓 *Capturing all 5 flags unlocks the cryptographic **Certificate of Range Mastery** with a verifiable SHA256 signature directly on the dashboard (`/certificate`).*

---

## 📊 Executive Incident Response Reporting

Generate a C-suite ready HTML incident response audit report based on live detection logs:
```bash
python3 reporting/generate_report.py
```
Outputs an executive audit report to `reporting/Incident_Report_<timestamp>.html` featuring MITRE ATT&CK breakdowns, timeline visualizations, and an executive remediation roadmap.

---

## 🧪 Automated End-to-End Verification

To programmatically prove and verify that all 10 adversary scenarios execute cleanly and trigger their respective Suricata detection alerts, run the automated test harness:

```bash
chmod +x ./tests/test-scenarios.sh
sudo ./tests/test-scenarios.sh
```
Executes each attack, verifies exit codes, and monitors `/var/log/suricata/eve.json` within a 6-second detection window.

---

## 🎓 Academic Syllabus & Certification Alignment

PurplePi is formally mapped to **CompTIA CySA+ (CS0-003)**, **NIST SP 800-61 Rev. 2**, and **(ISC)² CISSP** knowledge domains. Security professionals maintaining certifications can use PurplePi as an instructional testbed to earn **Continuing Education Units (CEUs / CPEs)**.

👉 See the complete syllabus mapping and copy-ready CEU application in **[CYSA_CEU_MAPPING.md](CYSA_CEU_MAPPING.md)**.

---

## ⚖️ Licensing & Commercial Use Terms

This project is protected by the **SecureBytez Dual-Licensing Agreement** (Copyright © 2026 SecureBytez & Jason Dong):

- **🎓 100% Free for Individual Learners & Home Labs**: Licensed under **Creative Commons Attribution-NonCommercial-ShareAlike 4.0 (CC BY-NC-SA 4.0)**. Free for personal study, individual home laboratories, academic self-study, and non-profit research.
- **💼 Commercial, Bootcamp & Institutional Licensing**: Any for-profit training bootcamp, cybersecurity academy, corporate training cohort, university charging tuition, or commercial vendor **must acquire a Commercial License**.
- **Commercial Inquiries & Cohort Licensing**: Contact **[licensing@securebytez.com](mailto:licensing@securebytez.com)** or visit **[SecureBytez.com](https://securebytez.com)**.

👉 See full legal terms in **[LICENSE](LICENSE)**.

---

## 🧹 Teardown

To stop the range, clean up virtual networks, and flush all SOAR containment rules:
```bash
sudo ./teardown.sh
```

---

<p align="center">
  <b>⭐ If PurplePi helped your cybersecurity journey, please star this repository! ⭐</b><br>
  Maintained with passion by <a href="https://github.com/dongkeykong">@dongkeykong</a> and the <a href="https://securebytez.com">SecureBytez.com</a> team.
</p>
