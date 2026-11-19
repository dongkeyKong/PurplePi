# 🛡️ The Security Expert's Command Arsenal: Blue Team & DFIR Field Manual

A high-yield cheat sheet of essential, field-tested commands for Digital Forensics, Incident Response (DFIR), log analysis, and host containment.

---

## 1. Live Host Incident Response & Triage (Linux)

### Process & Memory Inspection
```bash
# List all running processes with full command lines and parent PIDs
ps auxf

# Find processes running out of temporary directories (/tmp, /dev/shm, /var/tmp)
ls -la /proc/*/exe 2>/dev/null | grep -E "/tmp|/dev/shm|/var/tmp"

# View open files and network sockets owned by a specific suspicious PID
lsof -p <PID>

# Show active network connections with process name and listening sockets
ss -antp
```

### Persistence & Cron Verification
```bash
# Check all system and user cron directories
ls -la /etc/cron* /var/spool/cron/crontabs/

# List systemd timers (modern persistence mechanism replacing cron)
systemctl list-timers --all

# Inspect user account creation and recent root logins
last -n 20
grep -E "sudo:|Accepted " /var/log/auth.log | tail -n 25
```

---

## 2. Emergency Host Containment & Network Isolation

### iptables Emergency Containment
```bash
# Instant drop rule for a specific malicious IP
sudo iptables -I INPUT -s <ATTACKER_IP> -j DROP

# Block all outbound traffic to a suspicious C2 IP address
sudo iptables -I OUTPUT -d <MALICIOUS_IP> -j DROP

# Isolate a host completely while allowing only SOC management SSH (Port 22)
sudo iptables -F
sudo iptables -P INPUT DROP
sudo iptables -P FORWARD DROP
sudo iptables -A INPUT -p tcp --dport 22 -j ACCEPT
sudo iptables -A INPUT -m conntrack --ctstate ESTABLISHED,RELATED -j ACCEPT
```

---

## 3. SIEM & Log Forensics (Suricata / Syslog / JQ)

### Suricata EVE JSON Querying with JQ
```bash
# Stream real-time alerts only as they occur
tail -f /var/log/suricata/eve.json | jq -r 'select(.event_type=="alert") | "[\(.timestamp)] \(.alert.signature) (Src: \(.src_ip) -> Dest: \(.dest_ip))"'

# Find top 10 targeted ports in the last hour
jq -r 'select(.event_type=="alert") | .dest_port' /var/log/suricata/eve.json | sort | uniq -c | sort -nr | head -n 10

# Extract all HTTP requests that triggered signatures
jq -r 'select(.event_type=="http") | "\(.http.http_method) \(.http.hostname)\(.http.url) [Status: \(.http.status)]"' /var/log/suricata/eve.json
```

### Log Forensics with Grep & Awk
```bash
# Search for web shell metacharacter injection in Nginx/Apache logs
grep -E "(\||;|`|\$|>|<|curl|wget)" /var/log/nginx/access.log

# Extract unique IPs performing excessive failed SSH logins
grep "Failed password" /var/log/auth.log | awk '{print $(NF-3)}' | sort | uniq -c | sort -nr | head -n 15
```

---

## 4. Live Network Packet Analysis (tcpdump)

```bash
# Capture full packets on interface and write to PCAP file
tcpdump -i eth0 -nn -s 0 -w capture.pcap

# Sniff plaintext credentials (HTTP, FTP, Telnet, POP3, IMAP)
tcpdump -i any -nn -A -s 0 'port 80 or port 21 or port 23' | grep -iE 'USER|PASS|Authorization:'

# Detect high-volume SYN scans in real-time
tcpdump -i any 'tcp[tcpflags] & (tcp-syn) != 0 and tcp[tcpflags] & (tcp-ack) == 0' -n -c 50
```

---

## 5. File Integrity, Hashing & Forensic Artifacts

```bash
# Calculate SHA256 hashes of suspicious binaries
sha256sum /path/to/suspicious_file

# Check recently modified files in the system over the last 60 minutes
find / -mmin -60 -type f 2>/dev/null | grep -v "/proc\|/sys\|/dev"

# Extract readable ASCII/Unicode strings from an unknown binary
strings -a -n 8 /path/to/binary | grep -E "http://|https://|/bin/sh|cmd.exe|powershell"
```
