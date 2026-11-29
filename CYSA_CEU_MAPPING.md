# 🎓 Industry Certification & Academic Syllabus Mapping
### PurplePi: Dual-Sided Red vs. Blue Pocket Cyber Range
**Architect**: Jason Dong ([@dongkeykong](https://github.com/dongkeykong)) | [SecureBytez.com](https://securebytez.com)  
**Standard Frameworks**: **MITRE ATT&CK®**, **NIST SP 800-61 Rev. 2**, **CompTIA CySA+ (CS0-003)**, **(ISC)² CISSP / SSCP**, **GIAC GCIH / GCIA**

---

## 📋 Purpose & Accreditation Context

This document is provided for **academic instructors, cohort trainers, and practicing security analysts** who use **PurplePi** as an instructional cyber range or for **Continuing Education Unit (CEU / CPE)** recertification credits.

PurplePi provides a live, repeatable, observable adversary simulation testbed that maps directly to industry-standard cybersecurity knowledge domains and certification objectives.

---

## 🏛️ CompTIA CySA+ (CS0-003) Domain & CEU Alignment

For certified analysts maintaining the **CompTIA Cybersecurity Analyst (CySA+)** credential, creating, deploying, or training on PurplePi satisfies the **Continuing Education Units (CEUs)** criteria under **Publishing Technical Works / Creating Instructional Materials** (eligible for up to 20–40 CEUs).

| CS0-003 Exam Domain | Domain Weight | Exam Objectives Tested | PurplePi Live Implementation |
| :--- | :---: | :--- | :--- |
| **Domain 1.0: Security Operations** | **33%** | • 1.1 Network architecture concepts<br>• 1.2 Malicious activity indicators<br>• 1.3 Tools & techniques for threat detection<br>• 1.4 Threat hunting & intelligence | • Suricata Network Intrusion Detection System (NIDS) with custom rule sets (`blue/sensor/local.rules`).<br>• Real-time SOC Threat Stream and Deception Feed (`blue/siem/dashboard.py`).<br>• Decoy Canary SSH Honeypot (`modules/honeypot/honeypot.py`) on port 2222.<br>• Real-time JQ / EVE JSON stream analysis. |
| **Domain 2.0: Vulnerability Management** | **30%** | • 2.1 Vulnerability scanning methods<br>• 2.2 Vulnerability analysis<br>• 2.3 Remediation & mitigation strategies<br>• 2.4 Vulnerability lifecycle concepts | • Automated Vulnerability Management Audit Module (`modules/vuln-audit/audit-environment.sh`).<br>• LDAP attribute misconfiguration analysis on Samba 4 AD DC (`DONT_REQ_PREAUTH`, weak SPNs).<br>• Interactive Defender Hardening & Remediation Workshop (`blue/remediate/remediation-lab.sh`). |
| **Domain 3.0: Incident Response and Management** | **20%** | • 3.1 Incident response lifecycle & comms<br>• 3.2 Incident response procedures<br>• 3.3 Indicators of compromise (IoCs)<br>• 3.4 Digital forensics techniques | • Automated Security Orchestration, Automation, and Response (SOAR) Engine (`modules/soar/auto_containment.py`) with firewall quarantine.<br>• Live Host Forensic Evidence Triage Collector (`blue/dfir/triage-collector.sh`) with SHA256 integrity sealing.<br>• YARA Malware & Exploit Scanner (`blue/dfir/yara-scanner/scan-artifacts.sh`).<br>• Network PCAP forensics (`modules/forensics/capture-pcap.sh`). |
| **Domain 4.0: Reporting and Communication** | **17%** | • 4.1 Reporting importance<br>• 4.2 Metrics & communication channels<br>• 4.3 Producing operational & executive reports | • Executive Incident Reporting Engine (`reporting/generate_report.py`) generating C-suite HTML audit reports.<br>• Field manuals and playbooks (`blue/playbooks/soc-analyst-playbook.md`, `arsenal/blue-team-cheatsheet.md`). |

---

## 🔬 Practical Scenario & MITRE ATT&CK Matrix Alignment

| Scenario | MITRE ATT&CK | CySA+ Objective | Telemetry & Artifact Generated | SOAR / Defensive Countermeasure |
| :--- | :--- | :--- | :--- | :--- |
| **1. Web RCE** | `T1190`, `T1059.004` | 1.2, 1.3, 3.3 | Shell metacharacters logged in HTTP URI stream; socket connection on port 4444. | Strict input regex whitelisting in `remediation-lab.sh`. |
| **2. AD Roasting** | `T1558.003`, `T1558.004` | 1.2, 2.2, 2.3 | TGS-REQ Kerberos traffic spike on port 88; AS-REP hashcat hashes. | Enforce Kerberos Pre-Auth (`DONT_REQ_PREAUTH` reset) & SPN rotation. |
| **3. Pass Spray** | `T1110.003` | 1.2, 1.3 | High-frequency SMB authentication attempts across unique accounts. | Account lockout threshold policy & IP rate limiting. |
| **4. Lateral SMB** | `T1021.002`, `T1543.003` | 1.3, 3.2 | Windows admin share file writes and named pipe execution over port 445. | Disable SMBv1, isolate admin shares, restrict lateral RPC. |
| **5. Ransomware** | `T1486`, `T1489` | 1.3, 3.2, 3.3 | Rapid file modifications, `RESTORE_FILES_INFO.txt` dropped in network shares. | **SOAR Auto-Containment**: `iptables DROP` on attacking source IP. |
| **6. Edge Zero-Day** | `T1190`, `T1048` | 1.2, 1.4, 3.3 | Anomalous path traversal, remote stage2 download (`curl ... \| sh`). | **SOAR Quarantine**: Perimeter gateway exploit detection rule triggers. |
| **7. BloodHound** | `T1087`, `T1069` | 1.3, 2.1 | Heavy LDAP query volume on port 389 querying domain object ACLs. | Suricata threshold rule (count 25 in 10s); LDAP query monitoring. |
| **8. AD CS (ESC1)** | `T1649` | 1.2, 2.2 | PKI directory search under `CN=Public Key Services`; SAN UPN mismatch. | Audit certificate templates, disable `CT_FLAG_ENROLLEE_SUPPLIES_SUBJECT`. |
| **9. DCSync** | `T1003.006` | 1.2, 3.3 | `DRSGetNCChanges` replication packets originating from a non-DC endpoint. | **SOAR Quarantine**: Flagged as `[CRITICAL DOMAIN BREACH]`. |
| **10. Covert Exfil** | `T1048.003` | 1.3, 3.3 | ICMP payload size >64 bytes; high-entropy base64 DNS queries. | Suricata DNS tunnel alert (SID 1000009) & deep packet inspection. |

---

## 📝 CompTIA CEU Submission Form Data (Copy & Paste Ready)

For analysts submitting this work to the **CompTIA Continuing Education (CE) Portal**:

- **Activity Type**: Create Instructional Materials / Publish Technical Work
- **Title**: PurplePi: Open-Source Pocket Cyber Range & Incident Response Testbed for ARM64 Edge Devices
- **Description**: Designed and engineered an open-source, dual-sided Red vs. Blue cybersecurity homelab running on lightweight ARM64 Docker containers. Engineered MITRE ATT&CK adversary emulation scenarios, custom Suricata NIDS detection signatures, an automated SOAR firewall containment engine, an endpoint digital forensics triage collector, and a CySA+-aligned hardening workshop.
- **Audience / Impact**: Cybersecurity analysts, SOC operators, students, and home laboratory practitioners seeking hands-on, closed-loop experience in detection engineering, threat hunting, and incident response.
- **URL**: `https://github.com/dongkeykong/PurplePi`
- **Relevance to CySA+ CS0-003**: Covers all 4 domains: Security Operations (Suricata NIDS, threat hunting), Vulnerability Management (AD configuration audits, remediation), Incident Response (triage collection, YARA scanning, SOAR containment), and Reporting (automated C-suite HTML audit generation).
