---
subject: "Deception & Self-Healing: Building an Autonomous SOC on a Pi"
preview_text: "Stop staring at alerts. Here's how to build honeypot canaries and auto-quarantine attackers with SOAR."
author: "SecureBytez Team"
site: "SecureBytez.com"
---

# 📬 SecureBytez Issue #5: Deception & Self-Healing SOAR

Hey everyone, welcome back to **SecureBytez**!

Most junior security analysts spend their days drowning in alert fatigue—clicking through hundreds of false alarms in a SIEM queue.

Top-tier security engineering teams do something very different:
1. **Deception Engineering**: They lay tripwires (honeypots) that generate zero false positives.
2. **SOAR (Security Orchestration, Automation, and Response)**: They write autonomous playbooks that contain threats in milliseconds before a human analyst even reads the alert.

In this issue, we show you how our **Raspberry Pi CyberLab** implements both!

---

### 1. The Canary SSH Honeypot (Zero False-Positive Tripwire)

Imagine placing an internal server on your network that has no legitimate business purpose. No employee should ever connect to it.

If any packet touches that server, **it is 100% malicious reconnaissance or lateral movement**.

In **Red vs Blue Pi**, we run `canary-honeypot` at `172.20.20.30:2222`. 

When an attacker runs Nmap across the Blue subnet:
- The honeypot welcomes them with an authentic Ubuntu SSH banner: `SSH-2.0-OpenSSH_8.9p1`.
- When they attempt common credentials (e.g. `root:admin` or `admin:password`), the python daemon records:
  - Exact source IP
  - Attempted usernames and passwords
  - Timestamp
- Writes the record directly into `/var/log/suricata/honeypot.log`.

---

### 2. The Auto-Containment SOAR Engine

Detecting a ransomware file drop or DCSync attack is great. But by the time an analyst opens their dashboard, the entire subnet could already be encrypted.

Enter our **`blue-soar` container**:
- It tails the live Suricata `eve.json` event stream in real-time.
- When an alert matches critical signatures:
  - `[RANSOMWARE ACTIVITY DETECTED]`
  - `[CRITICAL DOMAIN BREACH]` (DCSync)
  - `[EDGE PERIMETER EXPLOIT]`
- The SOAR engine immediately executes:
  ```bash
  iptables -I INPUT -s <ATTACKER_IP> -j DROP
  ```
- **Result**: The attacking Kali container is instantly quarantined at the Linux kernel firewall level in under **0.5 seconds**. The attacker’s shells hang and further network requests timeout.

---

### Try It Yourself

1. Launch the Kali web terminal (`:7681`) and run **Scenario 5 (LockBit Ransomware Killchain)** from `/workspace/choose-scenario.sh`.
2. As soon as the script drops the ransom note, observe the terminal output freeze.
3. Check the host logs:
   ```bash
   docker logs blue-soar
   ```
   You’ll see:
   ```text
   [🚨 SOAR AUTO-RESPONSE] High-Severity Attack Detected! Quarantining IP: 172.20.10.100...
   [🛡️ SOAR SUCCESS] Host 172.20.10.100 isolated via iptables DROP policy.
   ```

---

### What This Means for Your Career

When interviewing for a Cyber Security Engineering or SOC role, explaining that you built an automated SOAR containment engine and deployed decoy deception networks on a Raspberry Pi proves practical operational competence.

Grab the code and build your own today on [GitHub](https://github.com/securebytez/RedVBluePi)!

Until next time, stay automated and stay secure!

— **The SecureBytez Team**  
*Read more deep dives at [SecureBytez.com](https://securebytez.com)*
