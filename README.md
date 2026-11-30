<div align="center">

```text
  ██████╗ ██╗   ██╗██████╗ ██████╗ ██╗     ███████╗██████╗ ██╗
  ██╔══██╗██║   ██║██╔══██╗██╔══██╗██║     ██╔════╝██╔══██╗██║
  ██████╔╝██║   ██║██████╔╝██████╔╝██║     █████╗  ██████╔╝██║
  ██╔═══╝ ██║   ██║██╔══██╗██╔═══╝ ██║     ██╔══╝  ██╔═══╝ ██║
  ██║     ╚██████╔╝██║  ██║██║     ███████╗███████╗██║     ██║
  ╚═╝      ╚═════╝ ╚═╝  ╚═╝╚═╝     ╚══════╝╚══════╝╚═╝     ╚═╝
```

### ⚡ THE POCKET CYBER RANGE ⚡
**Dual-Perspective Adversary Simulation & Autonomous Defense Grid for Raspberry Pi & ARM64 Linux**

[![Platform](https://img.shields.io/badge/PLATFORM-Raspberry%20Pi%204%2F5%20ARM64-6e40c9?style=flat-square&logo=raspberrypi&logoColor=white)](https://github.com/dongkeykong/PurplePi)
[![Footprint](https://img.shields.io/badge/RAM-%3C%202.5%20GB%20TOTAL-000000?style=flat-square&logo=linux&logoColor=lime)](https://github.com/dongkeykong/PurplePi)
[![Topology](https://img.shields.io/badge/MESH-7%20Isolated%20Containers-1f6feb?style=flat-square&logo=docker&logoColor=white)](https://github.com/dongkeykong/PurplePi)
[![MITRE](https://img.shields.io/badge/MITRE%20ATT%26CK-10%20Scenarios-d29922?style=flat-square&logo=target&logoColor=white)](https://github.com/dongkeykong/PurplePi)
[![License](https://img.shields.io/badge/LICENSE-CC%20BY--NC--SA%204.0-da3633?style=flat-square)](LICENSE)

<br/>

```text
[ 🔴 RED ATTACKER LAN: 172.20.10.0/24 ]
     Kali Linux (Port 7681) • 10 Scenarios • Speedrun Engine
                       │  (Virtual Docker Bridge - Zero Host LAN Leak)
                       ▼
[ 🛡️ BLUE VICTIM LAN: 172.20.20.0/24 ]
     Samba 4 AD DC • Web Node (:8080) • Suricata NIDS + Auto-SOAR (:8443)
```

<p align="center">
  <b>A complete enterprise corporate network under active siege—running in 2.3 GB RAM on a 4W credit card.</b><br/>
  Execute real Active Directory attacks on the left. Watch live Suricata alerts & SOAR containment on the right.
</p>

---

### ⚡ Instant Deployment (< 90s Spin-Up)

```bash
git clone https://github.com/dongkeykong/PurplePi.git
cd PurplePi
sudo ./setup.sh
```

**Live Web Console**: Open **`http://<pi-ip>:8443`** in your browser for the split-screen cyber range.

---

</div>

## 💡 Why PurplePi?

| Feature | Traditional Cyber Labs | 🟣 PurplePi |
| :--- | :--- | :--- |
| **Hardware** | \$1,000+ server rack / 64GB RAM | **\$45 – \$60 Raspberry Pi 4 / 5 (< 2.5 GB RAM)** |
| **Power** | 250W – 450W power draw | **3W – 5W (Runs on a 5V phone charger)** |
| **Spin-Up** | 3 to 6 hours of ISO downloads | **Sub-90-second instant spin-up via prebuilt images** |
| **View** | Siloed Red OR Blue | **Split-Screen Dual View (Attack & Detect side-by-side on `:8443`)** |
| **Safety** | May probe physical home LAN | **100% Air-Gapped Virtual Bridge (Zero home network leaks)** |
| **Active Directory** | Heavy Windows Server VM | **Native ARM64 Samba 4 AD DC (Real Kerberos, LDAP, MS-DRSR)** |

---

## 🖥️ Split-Screen Command Console (`:8443`)

No more tab switching. Everything runs in a single high-performance browser interface:

```text
┌──────────────────────────────┬──────────────────────────────┐
│ 🔴 RED OPERATOR TERMINAL     │ 🛡️ BLUE SOC THREAT STREAM    │
│  root@kali:/workspace#       │  [CRITICAL] DCSync Detected! │
│  ./choose-scenario.sh        │  Src: 172.20.10.100:445      │
│  [+] Kerberoast Ticket Dumped│  [SOAR] iptables DROP applied│
│  [+] MS-DRSR DCSync Success! ├──────────────────────────────┤
│                              │ 🪤 CANARY SSH DECEPTION FEED │
│                              │  [ALERT] Probe on port 2222! │
└──────────────────────────────┴──────────────────────────────┘
```

- **Quick-Actions Bar**:
  - `📦 Export Wireshark PCAP & Logs`: 1-click bundle of raw `eve.json`, honeypot logs, and live `.pcap` files.
  - `🏆 View Operator Certificate`: Unlocks a cryptographic Certificate of Mastery with SHA256 proof.

---

## 🎯 The 10-Stage Enterprise Killchain

Run `/workspace/choose-scenario.sh` in the Red terminal. Press `g` to toggle **[Guided Walkthrough Mode]**.

<details open>
<summary><b>▶ Click to Expand / Collapse the 10 Scenarios</b></summary>
<br/>

| # | Attack Scenario | MITRE ATT&CK | Description |
| :-: | :--- | :--- | :--- |
| **1** | **Web RCE & Reverse Shell** | `T1190` `T1059.004` | Diagnostic command injection delivering interactive reverse shell. |
| **2** | **AD Roasting Suite** | `T1558.003` `T1558.004` | AS-REP Roasting (`svc_backup`) and Kerberoasting (`svc_sql`). |
| **3** | **Password Spraying** | `T1110.003` | Low-and-slow authentication attempts via NetExec across domain targets. |
| **4** | **Lateral Movement (SMB)** | `T1021.002` `T1543.003` | Admin share discovery and remote command execution (`smbexec`). |
| **5** | **LockBit Ransomware** | `T1486` `T1489` | Foothold ➔ Cred Dump ➔ Ransom Note Drop. *(Triggers SOAR Quarantine!)* |
| **6** | **Edge Gateway Zero-Day** | `T1190` `T1048` | Ivanti/PAN-OS traversal with memory stage-2 dropper. *(Triggers SOAR!)* |
| **7** | **BloodHound AD Recon** | `T1087` `T1069` | Automated LDAP enumeration mapping domain ACL attack paths. |
| **8** | **AD CS Golden Certificate** | `T1649` | ESC1 template abuse minting rogue client authentication certificates. |
| **9** | **DCSync Replication** | `T1003.006` | Mimicking a Domain Controller via `MS-DRSR` to dump NTDS hashes. *(SOAR!)* |
| **10**| **Covert Exfiltration** | `T1048.003` | High-entropy base64 DNS tunneling and custom ICMP payload injection. |

**Simulation Engines**:
- **Option 11**: Full 10-Stage Enterprise Killchain (executed in sequence).
- **Option 12**: **Purple Chaos Daemon** (continuous automated background adversary traffic).
- **Option 13**: **3-Minute Incident Response Speedrun** (race against the clock to detect and contain an APT).

</details>

---

## 🛡️ Defender Hardening Workshop

Run the interactive remediation manager on the host:
```bash
chmod +x ./blue/remediate/remediation-lab.sh
./blue/remediate/remediation-lab.sh
```

<details>
<summary><b>▶ Click to View Hardening Challenges & DFIR Tools</b></summary>
<br/>

- **Challenge 1 (Web Defense)**: Patch command injection in `blue-web` with strict regex whitelisting. Re-run Scenario 1 to verify the exploit is blocked!
- **Challenge 2 (AD Pre-Auth)**: Enforce Kerberos Pre-Authentication on `svc_backup` via SAM LDIF modification.
- **Challenge 3 (SPN Rotation)**: Strip rogue Service Principal Names from `svc_sql` to neutralize Kerberoasting.
- **1-Click Reset**: Restores all victim targets back to default training state.

### 🧰 Digital Forensics & Incident Response (DFIR)
- **Live Host Triage Collector**: Run `./blue/dfir/triage-collector.sh` to extract process trees, listening sockets, and histories into a SHA256-hashed package.
- **YARA Artifact Hunter**: Run `./blue/dfir/yara-scanner/scan-artifacts.sh ./logs` to identify webshells and dropped notes.
- **Sigma Rules**: Vendor-neutral detection rules located in `blue/dfir/sigma-rules/`.
- **Packet Capture**: Run `./modules/forensics/capture-pcap.sh 60` to capture live promiscuous `.pcap` files.

</details>

---

## 🏆 Capture The Flag (CTF) Challenges

Five cryptographic flags are planted across the infrastructure:
```bash
/workspace/submit-flag.sh FLAG{...}
```

<details>
<summary><b>▶ Click to View the 5 CTF Targets</b></summary>
<br/>

| Flag | Target | Technique |
| :-: | :--- | :--- |
| **Flag 1** | `172.20.20.20:80` | Web command injection foothold (`/secret_flag.txt`) |
| **Flag 2** | `172.20.20.10:88` | Kerberoast `svc_sql` service ticket attribute discovery |
| **Flag 3** | `172.20.20.10:88` | AS-REP Roast hash extraction & offline hashcat cracking |
| **Flag 4** | `172.20.20.10:445` | DCSync replication dump of NTDS database |
| **Flag 5** | Network Wire / DNS | Decode base64 payload concealed inside DNS exfil queries |

</details>

---

## 🧪 Automated End-to-End Verification

Prove that all 10 adversary scenarios execute cleanly and trigger Suricata telemetry:
```bash
chmod +x ./tests/test-scenarios.sh
sudo ./tests/test-scenarios.sh
```

---

## ⚖️ Licensing & Commercial Terms

<details>
<summary><b>▶ Click to View Dual-Licensing Terms</b></summary>
<br/>

Protected under the **SecureBytez Dual-Licensing Agreement** (Copyright © 2026 SecureBytez & Jason Dong):
- **🎓 100% Free for Individuals & Home Labs**: Licensed under **CC BY-NC-SA 4.0**. Free for personal research, study, and non-commercial home labs.
- **💼 Commercial, Bootcamp & Institutional Licensing**: Any for-profit training bootcamp, academy, corporate cohort, or commercial vendor **must acquire a Commercial License**.
- **Inquiries**: Contact **[licensing@securebytez.com](mailto:licensing@securebytez.com)** or visit **[SecureBytez.com](https://securebytez.com)**.

👉 See full legal terms in **[LICENSE](LICENSE)**.

</details>

---

## 🧹 Teardown

```bash
sudo ./teardown.sh
```

---

<div align="center">
  <b>⭐ If PurplePi helped your cybersecurity journey, star this repository! ⭐</b><br/>
  Engineered by <a href="https://github.com/dongkeykong">@dongkeykong</a> & the <a href="https://securebytez.com">SecureBytez.com</a> team.
</div>
