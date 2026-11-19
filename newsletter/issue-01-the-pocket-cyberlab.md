---
subject: "The $80 Pocket CyberLab: Practice Red vs. Blue on a Raspberry Pi"
preview_text: "You don't need a $2,000 enterprise server rack to master Active Directory attacks and SOC defense."
author: "SecureBytez Team"
site: "SecureBytez.com"
---

# 📬 SecureBytez Issue #1: The $80 Pocket CyberLab

Hey everyone, welcome back to **SecureBytez**!

If you’ve spent any time reading cybersecurity job descriptions lately, you’ve probably noticed the paradox:
> *"Wanted: Entry-level SOC Analyst with 3 years of hands-on Active Directory exploitation and detection engineering experience."*

So how do you actually get that experience without getting fired from your day job or racking up a $400 surprise AWS bill?

Most people will tell you to spin up a power-hungry rack server in your garage or set up four bulky 40GB virtual machines on your struggling laptop.

Today, we're changing that. 

Welcome to **Part 1 of our Hands-on CyberLab Series**, where we show you how to turn a single **Raspberry Pi 4 or 5** into a self-contained, enterprise-grade **Red Team vs. Blue Team proving ground**.

---

### The Architecture: Enterprise Simulation in 2.5 GB of RAM

Running traditional Windows Server VMs on an ARM-based Raspberry Pi used to be impossible without agonizingly slow QEMU emulation. 

Here's how we solved it using lightweight, native ARM64 Docker containers on isolated virtual subnets:

```text
                  [ Raspberry Pi Host (Raspberry Pi OS 64-bit) ]
                                        │
                 [ Virtual Network Bridge with Linux IP Forwarding ]
            ┌───────────────────────────┴───────────────────────────┐
            ▼                                                       ▼
  🔴 [ RED TEAM LAN: 172.20.10.0/24 ]                     🛡️ [ BLUE TEAM LAN: 172.20.20.0/24 ]
  • Headless Kali Linux (ARM64)                           • Samba 4 Active Directory DC (172.20.20.10)
  • Web Terminal UI (port 7681)                           • Vulnerable Internal Web Node (port 8080)
  • Impacket, NetExec, BloodHound                         • Suricata Network IDS + SOC Dashboard (port 8443)
                                                          • Canary Honeypot & Auto-Containment SOAR
```

### Why This Setup is a Game Changer:
1. **$0 Cloud Fees**: Runs 100% locally on your home desk.
2. **Instant Reset**: Made a mess? Run `./teardown.sh && ./setup.sh` and you have a pristine enterprise domain back in 30 seconds.
3. **No Heavy Clients**: You interact with the Kali attacker box and the Blue SOC dashboard directly through your web browser.

---

### Get It Running in 5 Minutes

Got a Raspberry Pi with 64-bit OS? Clone the official open-source project and launch:

```bash
git clone https://github.com/securebytez/RedVBluePi.git
cd RedVBluePi
chmod +x doctor.sh setup.sh
./doctor.sh        # Runs environmental checks (RAM, ports, CPU)
sudo ./setup.sh    # Builds and deploys the entire purple lab!
```

Once deployed, open your browser:
* **The Attacker Console (Kali Web Shell)**: `http://<your-pi-ip>:7681`
* **The SOC Defense Stream (Live Suricata Dashboard)**: `http://<your-pi-ip>:8443`
* **The Target Web Application**: `http://<your-pi-ip>:8080`

---

### What's Coming in Issue #2

In our next issue, we open up the terminal to execute our first real-world adversary attack: **The Active Directory Roasting Suite (AS-REP & Kerberoasting)**. We’ll show you how adversaries extract password hashes without touching disk, and how to spot the Kerberos ticket requests in Suricata logs before it’s too late.

Until next time, keep breaking, keep building, and stay secure!

— **The SecureBytez Team**  
*Read more deep dives at [SecureBytez.com](https://securebytez.com)*
