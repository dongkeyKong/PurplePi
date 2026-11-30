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

[![Platform](https://img.shields.io/badge/PLATFORM-Raspberry%20Pi%204%20%2F%205%20%7C%20ARM64-6e40c9?style=for-the-badge&logo=raspberrypi&logoColor=white)](https://github.com/dongkeykong/PurplePi)
[![Footprint](https://img.shields.io/badge/RAM%20ENVELOPE-%3C%202.5%20GB%20TOTAL-000000?style=for-the-badge&logo=linux&logoColor=lime)](https://github.com/dongkeykong/PurplePi)
[![Architecture](https://img.shields.io/badge/TOPOLOGY-7--CONTAINER%20ISOLATED%20MESH-1f6feb?style=for-the-badge&logo=docker&logoColor=white)](https://github.com/dongkeykong/PurplePi)
[![MITRE ATT&CK](https://img.shields.io/badge/TACTICS-MITRE%20ATT%26CK%C2%AE%2010--STAGE-d29922?style=for-the-badge&logo=target&logoColor=white)](https://github.com/dongkeykong/PurplePi)
[![Dual-License](https://img.shields.io/badge/LICENSE-CC%20BY--NC--SA%204.0%20%2B%20COMMERCIAL-da3633?style=for-the-badge)](LICENSE)

<br/>

```
      [ 🔴 RED ATTACKER LAN: 172.20.10.0/24 ] ──► [ DOCKER VIRTUAL BRIDGE ] ──► [ 🛡️ BLUE VICTIM LAN: 172.20.20.0/24 ]
           • Kali Linux Headless (Port 7681)                                            • Samba 4 AD DC (172.20.20.10)
           • Impacket, NetExec, BloodHound                                              • Vulnerable Web Node (Port 8080)
           • 10 Weaponized Scenarios                                                    • Canary SSH Trap (Port 2222)
           • Automated Chaos Daemon                                                     • Suricata NIDS + Auto-SOAR (Port 8443)
```

<p align="center">
  <b>A complete enterprise corporate network under active siege—running in 2.3 GB of RAM on a 4-watt credit card.</b><br/>
  Execute real Active Directory roasting, lateral movement, and DCSync attacks on the left.<br/>
  Watch live Suricata packet inspection and automated SOAR firewall quarantines fire on the right.
</p>

---

[⚡ Quick Start](#-instant-deployment) • [🏗️ Architecture](#️-isolated-range-architecture) • [🎯 10-Stage Killchain](#-the-10-stage-enterprise-killchain) • [🛡️ Defender Workshop](#️-defender-hardening-workshop) • [🧰 Forensics Suite](#-forensic-triage--packet-capture) • [⚖️ License](#️-licensing--commercial-terms)

</div>

---

## ⚡ Why PurplePi Dominates Traditional Cyber Labs

Most cyber labs are bloated, fragile, and noisy. They demand **$1,000+ power-hungry server racks**, 64GB of RAM, and 40GB Windows Server evaluation VMs that expire every 90 days.

PurplePi was engineered from bare silicon up to be **deadly, silent, self-contained, and portable**:

| Vector | Traditional Enterprise Cyber Ranges | 🟣 PurplePi (The Pocket Cyber Range) |
| :--- | :--- | :--- |
| **Hardware Overhead** | \$800 – \$2,000 enterprise servers / 64GB RAM | **\$45 – \$60 Raspberry Pi 4 / 5 or any Linux box (< 2.5 GB RAM)** |
| **Power Consumption** | 200W – 450W power supply (spikes utility bills) | **3W – 5W (Runs 24/7 on a standard 5V phone charger)** |
| **Deployment Time** | 3 to 6 hours of ISO downloading & sysprep | **Sub-90-second instant spin-up via pre-compiled multi-arch images** |
| **Perspective** | Siloed (Red-only penetration test OR Blue-only SIEM) | **Dual-Perspective Split-Screen (Attack & Detect side-by-side on `:8443`)** |
| **Containment** | High risk of probing physical home network | **100% Air-Gapped Docker Bridge (Zero packet escape to home LAN)** |
| **Active Directory** | Requires bloated Windows Server x86 VM | **Native ARM64 Samba 4 AD DC (Real Kerberos, LDAP, and MS-DRSR)** |

---

## 🏗️ Isolated Range Architecture

PurplePi creates an impenetrable network sandbox on your Raspberry Pi. The offensive suite and victim infrastructure are completely isolated inside virtual Docker bridge networks:

```text
                                  [ Raspberry Pi Physical Host (Debian/Pi OS ARM64) ]
                                                           │
                                   [ Linux Kernel IP Forwarding (net.ipv4.ip_forward=1) ]
                           ┌───────────────────────────────┴───────────────────────────────┐
                           ▼                                                               ▼
        🔴 [ RED SUBNET: 172.20.10.0/24 ]                               🛡️ [ BLUE SUBNET: 172.20.20.0/24 ]
        ┌──────────────────────────────────────────┐                   ┌──────────────────────────────────────────┐
        │  Container: red-kali (172.20.10.100)     │                   │  blue-dc (172.20.20.10): Samba 4 AD DC   │
        │  • Interactive Terminal UI: Port 7681    │                   │  • Domain: PURPLE.LAB (Kerberos, LDAP)   │
        │  • Impacket, NetExec, BloodHound, Nmap   │                   │  blue-web (172.20.20.20): Web Target     │
        │  • 10 Weaponized Scenarios + CTF Engine  │                   │  • Corporate Diagnostic Tool (Port 8080) │
        │  • Purple Chaos Background Daemon        │                   │  canary-honeypot (172.20.20.30)          │
        │  • 3-Minute IR Speedrun Challenge        │                   │  • Decoy SSH Canary Trap (Port 2222)     │
        └──────────────────────────────────────────┘                   └──────────────────────────────────────────┘
                                                   ▲                                   │
                                                   │   [ Suricata NIDS Traffic Tap ]   │
                                                   └───────────────────────────────────┘
                                                                       │
                                                       ┌───────────────▼──────────────┐
                                                       │  blue-sensor: Suricata NIDS  │
                                                       │  blue-soar: iptables Auto-Q  │
                                                       │  blue-dashboard: Port 8443   │
                                                       └──────────────────────────────┘
```

> **🛡️ Strict Safety Invariant**: The attacking engine is programmatically hardcoded to target internal virtual IPs (`172.20.20.x`). The SOAR containment engine includes hardcoded subnet filters that will **never touch or blacklist your home router (`192.168.x.x`), your gaming PC, or your local gateway.**

---

## 🚀 Instant Deployment

### Option A: The Fast Spin-Up (Recommended)
Clone the repository and run the automated orchestrator. It pulls pre-compiled, optimized container layers from the GitHub Container Registry (GHCR) and launches the range in **under 90 seconds**:

```bash
git clone https://github.com/dongkeykong/PurplePi.git
cd PurplePi
sudo ./setup.sh
```

### Option B: Pre-Flight Hardware Diagnostic
Before running setup, verify your Pi's CPU architecture, available RAM, and port availability:
```bash
chmod +x doctor.sh setup.sh teardown.sh
./doctor.sh
```

---

## 🖥️ Live Operations Dashboard (`http://<pi-ip>:8443`)

Once deployed, open your browser to **`http://<pi-ip>:8443`**. 

PurplePi features a unified, split-screen command console so you never have to switch browser tabs:

```text
┌─────────────────────────────────────────────┬─────────────────────────────────────────────┐
│ 🔴 RED OPERATOR TERMINAL (Kali Linux)       │ 🛡️ BLUE TEAM SOC THREAT STREAM               │
│                                             │                                             │
│  root@kali-attacker:/workspace#             │  [CRITICAL] DCSync Directory Replication    │
│  ./choose-scenario.sh                       │  Src: 172.20.10.100:445 -> Dst: 172.20.20.10│
│  [+] Kerberoast Ticket Captured!            │  [SOAR TRIGGERED] iptables -I DROP applied  │
│  [+] NTDS.dit hashes dumped via MS-DRSR!    │                                             │
│                                             ├─────────────────────────────────────────────┤
│                                             │ 🪤 CANARY SSH DECEPTION FEED (Port 2222)    │
│                                             │  [PROBE] Unauthorized handshake logged!     │
└─────────────────────────────────────────────┴─────────────────────────────────────────────┘
```

- **Left Console**: Full, zero-latency, dark-mode Kali Linux terminal.
- **Right Console**: Real-time Suricata NIDS threat alert stream and Canary SSH honeypot monitor.
- **Quick-Actions Bar**: 
  - `📦 Export Wireshark PCAP & Logs`: 1-click bundle containing raw `eve.json`, honeypot logs, and `.pcap` files for offline Wireshark analysis.
  - `🏆 View Operator Certificate`: Unlocks a cryptographic **Certificate of Range Mastery** with a verifiable SHA256 signature upon capturing all 5 CTF flags.

---

## 🎯 The 10-Stage Enterprise Killchain

Open the Red Terminal and run `/workspace/choose-scenario.sh`:

```text
========================================================================
   ____           _  __     __  ____  _             ____  _ 
  |  _ \ ___   __| | \ \   / / | __ )| |_   _  ___ |  _ \(_)
  | |_) / _ \ / _` |  \ \ / /  |  _ \| | | | |/ _ \| |_) | |
  |  _ <  __/| (_| |   \ V /   | |_) | | |_| |  __/|  __/| |
  |_| \_\___| \__,_|    \_/    |____/|_|\__,_|\___||_|   |_|
           ENTERPRISE ADVERSARY SIMULATION MATRIX (1-10)
========================================================================
```

💡 **Interactive Guided Walkthrough**: Press `g` to toggle between **`[⚡ FAST AUTOMATED]`** and **`[🎓 GUIDED WALKTHROUGH]`**. Guided mode explains the operational objective, breaks down the MITRE ATT&CK technique, and prompts you step-by-step to correlate alerts with the Blue SOC dashboard!

```
[LEVEL 1: INITIAL FOOTHOLD & COMMON RECON]
  1) Scenario 1: Web Exploit & Reverse Shell ──────────► [T1190 / T1059.004]
  2) Scenario 2: Active Directory Roasting Suite ──────► [T1558.003 / T1558.004]
  3) Scenario 3: Internal Password Spraying ───────────► [T1110.003]
  4) Scenario 4: Lateral Movement via SMB (smbexec) ───► [T1021.002 / T1543.003]

[LEVEL 2: HEADLINE THREATS & INFRASTRUCTURE BREACH]
  5) Scenario 5: LockBit / Scattered Spider Chain ─────► [T1486 / T1489] ──► 🔥 SOAR QUARANTINE
  6) Scenario 6: Perimeter Gateway Zero-Day Breach ────► [T1190 / T1048] ──► 🔥 SOAR QUARANTINE
  7) Scenario 7: BloodHound AD Graph Reconnaissance ───► [T1087 / T1069]

[LEVEL 3: ADVANCED STEALTH & DIRECTORY DOMINANCE]
  8) Scenario 8: AD CS Golden Certificate Forgery ─────► [T1649]
  9) Scenario 9: DCSync Directory Replication Attack ──► [T1003.006]     ──► 🔥 SOAR QUARANTINE
 10) Scenario 10: Covert Exfiltration (DNS & ICMP) ────► [T1048.003]

[AUTOMATION ENGINES & WAR GAMES]
 11) Full 10-Stage Enterprise Killchain ──────────────► Runs stages 1-10 sequentially
 12) Purple Chaos Daemon ─────────────────────────────► Autonomous background adversary traffic
 13) ⏱️ 3-Minute Incident Response Speedrun ──────────► Race the clock to contain an active APT
```

---

## 🛡️ Defender Hardening Workshop

PurplePi is built for **Purple Teaming**: proving defenses work through continuous validation. Run the interactive remediation manager directly on the host:

```bash
chmod +x ./blue/remediate/remediation-lab.sh
./blue/remediate/remediation-lab.sh
```

- **Challenge 1 (Web Defense)**: Patch the remote command injection vulnerability in `blue-web` using strict regex whitelisting and non-shell subprocess execution. Re-run Scenario 1 to verify the exploit fails!
- **Challenge 2 (AD Pre-Auth)**: Remediate AS-REP Roasting on `svc_backup` by enforcing Kerberos Pre-Authentication (`DONT_REQ_PREAUTH` reset) via direct SAM LDIF modification.
- **Challenge 3 (SPN Rotation)**: Mitigate Kerberoasting on `svc_sql` by stripping rogue Service Principal Names.
- **1-Click Environment Reset**: Instantly restore all victim targets back to their default training state.

---

## 🧰 Forensic Triage & Packet Capture

- **Live Host Triage Collector**: Run `./blue/dfir/triage-collector.sh` to extract process trees, listening sockets, kernel parameters, and bash histories into a `.tar.gz` archive sealed with a SHA256 integrity hash.
- **YARA Artifact Hunter**: Run `./blue/dfir/yara-scanner/scan-artifacts.sh ./logs` to identify dropped webshells, DCSync dumps, and extortion notes across storage volumes.
- **Vendor-Neutral Sigma Rules**: Detection engineering templates ready for SIEM correlation located in `blue/dfir/sigma-rules/`.
- **Packet Capture Forensics**: Run `./modules/forensics/capture-pcap.sh 60` to capture live promiscuous PCAPs across the Docker virtual bridge.

---

## 🏆 Capture The Flag (CTF) Challenges

Five cryptographic flags are planted across the infrastructure. Hunt them down and submit them in the terminal:
```bash
/workspace/submit-flag.sh FLAG{...}
```

```
[FLAG 1] The Perimeter Foothold ──────► Exploit Web command injection to exfiltrate /secret_flag.txt
[FLAG 2] The Service Ticket ──────────► Kerberoast svc_sql and inspect custom LDAP attributes
[FLAG 3] The Pre-Auth Bypass ────────► Harvest svc_backup AS-REP hash and crack with Hashcat mode 18200
[FLAG 4] Total Domain Dominance ─────► Execute DCSync MS-DRSR replication and dump the ctf_flag4 hash
[FLAG 5] The Covert Whisper ─────────► Sniff network wire & decode base64 data inside DNS tunnel queries
```

---

## 🧪 Automated End-to-End Verification

Prove that all 10 adversary scenarios execute cleanly and trigger their respective Suricata detection alerts with the built-in test suite:

```bash
chmod +x ./tests/test-scenarios.sh
sudo ./tests/test-scenarios.sh
```
Executes each offensive script inside `red-kali`, polls `/var/log/suricata/eve.json` within a 6-second detection window, and outputs an executive pass/fail matrix.

---

## ⚖️ Licensing & Commercial Terms

PurplePi is protected under the **SecureBytez Dual-Licensing Agreement** (Copyright © 2026 SecureBytez & Jason Dong):

- **🎓 100% Free for Individual Learners & Home Labs**: Licensed under **Creative Commons Attribution-NonCommercial-ShareAlike 4.0 (CC BY-NC-SA 4.0)**. Completely free for personal research, independent study, and non-commercial home laboratories.
- **💼 Commercial, Bootcamp & Institutional Licensing**: Any for-profit training bootcamp, cybersecurity academy, corporate training cohort, university charging tuition, or commercial vendor **must acquire a Commercial License**.
- **Commercial Inquiries**: Contact **[licensing@securebytez.com](mailto:licensing@securebytez.com)** or visit **[SecureBytez.com](https://securebytez.com)**.

👉 See full legal terms in **[LICENSE](LICENSE)**.

---

## 🧹 Clean Teardown

To stop the range, clean up virtual networks, and flush all SOAR containment rules:
```bash
sudo ./teardown.sh
```

---

<div align="center">
  <b>⭐ If PurplePi leveled up your cybersecurity game, give it a star on GitHub! ⭐</b><br/>
  Engineered with passion by <a href="https://github.com/dongkeykong">@dongkeykong</a> & the <a href="https://securebytez.com">SecureBytez.com</a> team.
</div>
