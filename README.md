# 🟣 PurplePi: The Pocket Cyber Range
### Dual-Sided Red vs. Blue Adversary Simulation for Raspberry Pi
**Created by Jason Dong ([@dongkeykong](https://github.com/dongkeykong)) & [SecureBytez.com](https://securebytez.com)**  
**Official Repository**: [https://github.com/dongkeykong/PurplePi](https://github.com/dongkeykong/PurplePi)

A lightweight, automated, all-in-one **Red Team vs. Blue Team cybersecurity homelab** tailored specifically for the **Raspberry Pi (Pi 4 or Pi 5, 4GB/8GB)** and 64-bit Linux environments. 

Runs entirely inside lightweight ARM64-native Docker containers with segmented virtual subnets, consuming less than **2.5 GB of RAM**.

---

## ⚖️ Licensing & Commercial Use Terms

This project is protected by the **SecureBytez Dual-Licensing Agreement** (Copyright © 2026 SecureBytez & Jason Dong):

- **🎓 100% Free for Individual Learners & Home Labs**: Licensed under **Creative Commons Attribution-NonCommercial-ShareAlike 4.0 (CC BY-NC-SA 4.0)**. Free for personal study, individual home laboratories, academic self-study, and non-profit research.
- **💼 Commercial, Bootcamp & Institutional Licensing**: Any for-profit training bootcamp, cybersecurity academy, corporate training cohort, university charging tuition, or commercial vendor **must acquire a Commercial License**.
- **Commercial Inquiries & Cohort Licensing**: Contact **[licensing@securebytez.com](mailto:licensing@securebytez.com)** or visit **[SecureBytez.com](https://securebytez.com)**.

👉 See full legal terms in **[LICENSE](LICENSE)**.

---

## 🏗️ Architecture & Network Isolation

PurplePi is strictly isolated within virtual Docker bridges to guarantee **zero risk of scanning, poisoning, or disrupting your local home router or connected smart home devices**:

```text
                        [ Raspberry Pi Host (Pi OS / Debian ARM64) ]
                                             │
                        [ Virtual Docker Network Bridge (IP Forwarding) ]
                   ┌──────────────────────────┴──────────────────────────┐
                   ▼                                                     ▼
      🔴 [ RED TEAM LAN: 172.20.10.0/24 ]                   🛡️ [ BLUE TEAM LAN: 172.20.20.0/24 ]
      • Container: red-kali (172.20.10.100)                 • blue-dc (172.20.20.10): Samba 4 AD DC
      • Web Terminal UI: http://<pi-ip>:7681                • blue-web (172.20.20.20): Web Target (Port 8080)
      • Tools: Impacket, NetExec, BloodHound,               • canary-honeypot (172.20.20.30): SSH Trap (Port 2222)
               Nmap, Hydra, ttyd, Scenarios Menu,           • blue-sensor: Suricata IDS sniffing traffic
               Red Command Arsenal, CTF Engine              • blue-soar: Automatic IP containment engine
                                                            • blue-dashboard: SOC UI + Canary Feed (Port 8443)
                                                            • blue/dfir: Forensic Triage, YARA, Sigma
                                                            • blue/remediate: Hardening Workshop
```

---

## 🩺 Environmental Pre-Flight Diagnostic

Before deploying, run the built-in diagnostic checker to verify RAM, CPU architecture, and port availability:
```bash
chmod +x doctor.sh setup.sh teardown.sh
./doctor.sh
```

---

## 🚀 1-Command Installation (Interactive Guided Setup)

PurplePi features a guided in-terminal setup wizard that inspects CPU architecture and RAM, configures isolated Docker bridges, and launches the range without manual configuration:

```bash
git clone https://github.com/dongkeykong/PurplePi.git
cd PurplePi
sudo ./setup.sh
```

> **Automated / Headless Deployments**: Run `sudo ./setup.sh --non-interactive` or `sudo ./setup.sh -y` to deploy silently using default settings!

Once running, access the services in your browser:
- 🛡️ **Blue Team Split-Screen Range & SOC Dashboard**: `http://<pi-ip>:8443`
  - *Includes embedded Red Team Kali Terminal (`:7681`), Suricata NIDS telemetry, Canary SSH Honeypot feed, CTF scoreboard, and Wireshark PCAP bundle exporter.*
- 🌐 **Vulnerable Web Diagnostic Target**: `http://<pi-ip>:8080`
- 🔴 **Direct Red Web Terminal (Standalone)**: `http://<pi-ip>:7681`

---

## 🎯 The 10 Adversary Scenarios (Common to Rare)

Open `http://<pi-ip>:7681` (Red Team Web Terminal) and run:
```bash
/workspace/choose-scenario.sh
```

💡 **Interactive Guided Walkthrough Mode**: Press `g` to toggle between **[Fast Automated]** and **[Guided Walkthrough]**. Guided mode breaks down the operational objective, the MITRE ATT&CK technique, and what the Blue Team SOC observes before launching each stage!

- **Scenario 1: Web Exploit & Reverse Shell (`T1190`, `T1059.004`)**: Command injection leading to an interactive reverse shell.
- **Scenario 2: Active Directory Roasting Suite (`T1558.003`, `T1558.004`)**: AS-REP Roasting (`svc_backup`) and Kerberoasting (`svc_sql`).
- **Scenario 3: Internal Password Spraying (`T1110.003`)**: Low-and-slow authentication attempts across domain targets via NetExec.
- **Scenario 4: Lateral Movement via SMB (`T1021.002`)**: Remote admin command execution via Windows administrative shares.
- **Scenario 5: LockBit / Scattered Spider Ransomware Chain (`T1486`)**: Multi-stage attack chain ending with dropped ransom notes.
- **Scenario 6: Perimeter Gateway Zero-Day Breach (`T1190`, `T1048`)**: Modeled on **Ivanti / PAN-OS** edge appliance command injection.
- **Scenario 7: BloodHound Active Directory Graph Recon (`T1087`, `T1069`)**: Automated LDAP graph discovery mapping domain attack paths.
- **Scenario 8: AD CS / Golden Certificate Forgery (`T1649`)**: ESC1 PKI template abuse generating rogue client certificates.
- **Scenario 9: DCSync Directory Replication Attack (`T1003.006`)**: Mimicking a Domain Controller via `MS-DRSR` to extract NTDS hashes.
- **Scenario 10: Covert Exfiltration via DNS & ICMP Tunnels (`T1048.003`)**: Data exfiltration through ICMP payloads and encoded DNS lookups.

---

## 🛡️ Defender Hardening & Remediation Workshop

PurplePi closes the complete security engineering loop: **Attack ➔ Detect ➔ Contain ➔ Remediate ➔ Re-Verify**. Run the interactive remediation manager on the host:
```bash
chmod +x ./blue/remediate/remediation-lab.sh
./blue/remediate/remediation-lab.sh
```
- **Challenge 1**: Patch the command injection vulnerability in the Web Diagnostic Portal. Re-run Scenario 1 to verify the attack fails!
- **Challenge 2**: Remediate AS-REP Roasting on `svc_backup` by enforcing Kerberos Pre-Authentication.
- **Challenge 3**: Mitigate Kerberoasting on `svc_sql` by removing rogue Service Principal Names.
- **Reset State**: 1-click restoration back to default vulnerable training state.

---

## 🕵️ Professional DFIR & Incident Response Toolkit

- **Live Endpoint Evidence Collector**: Run `./blue/dfir/triage-collector.sh` to acquire process trees, netstat connections, and command histories into an investigator `.tar.gz` package with SHA256 integrity hash.
- **YARA Malware & Artifact Scanner**: Run `./blue/dfir/yara-scanner/scan-artifacts.sh ./logs` to hunt for ransom notes, reverse shell scripts, and secretsdump artifacts.
- **Sigma Detection Engineering**: Vendor-neutral detection rules in **[blue/dfir/sigma-rules/](blue/dfir/sigma-rules/)**.

---

## 🏆 Capture The Flag (CTF) Challenges

Five cryptographic flags are planted across the lab environment. Find them and submit them in the terminal:
```bash
/workspace/submit-flag.sh FLAG{...}
```
👉 See **[ctf/README.md](ctf/README.md)** for hints and challenge objectives!

---

## 📊 Executive Incident Reporting

Generate a professional, C-suite ready HTML incident response audit report based on live detection logs:
```bash
python3 reporting/generate_report.py
```
Outputs an executive report to `reporting/Incident_Report_<timestamp>.html` with event timelines, unique attack signatures, and an executive remediation roadmap.

---

## 📚 The Security Expert's Command Arsenal

The lab includes field-tested command reference manuals:
- ⚔️ **[Red Team Command Arsenal](arsenal/red-team-cheatsheet.md)**: Nmap profiles, NetExec spraying, Impacket one-liners, Hashcat modes, and privilege escalation.
- 🛡️ **[Blue Team & DFIR Command Arsenal](arsenal/blue-team-cheatsheet.md)**: Host triage, emergency iptables isolation, Suricata jq parsing, and tcpdump sniffing.

---

## 🧩 Advanced Homelab Modules

- **🪤 Deception Engineering**: Decoy SSH canary trap (`172.20.20.30:2222`) logging probe attempts to `/var/log/suricata/honeypot.log` and streaming directly to the Blue SOC UI.
- **⚡ SOAR Auto-Containment**: Listens to live alerts and automatically drops attacking IPs via `iptables DROP` when ransomware or DCSync occurs (with strict subnet safety guards).
- **🔬 Packet Capture & Forensics**: Run `./modules/forensics/capture-pcap.sh 60` to capture live `.pcap` files for Wireshark inspection.
- **📋 Vulnerability Management Audit**: Run `./modules/vuln-audit/audit-environment.sh` to check for security misconfigurations.

---

## 🧪 Automated End-to-End Scenario Verification

To programmatically prove and verify that all 10 adversary scenarios execute successfully and trigger their respective Suricata detection alerts, run the automated test harness:

```bash
chmod +x ./tests/test-scenarios.sh
sudo ./tests/test-scenarios.sh
```
The test suite executes each scenario inside `red-kali`, monitors `/var/log/suricata/eve.json` for matching detection signatures within a 6-second detection window, and outputs an executive pass/fail matrix.

---

## 🧹 Teardown

To stop the lab and free all resources:
```bash
sudo ./teardown.sh
```
