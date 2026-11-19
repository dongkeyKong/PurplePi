# 🛡️ Blue Team SOC Analyst Playbook

This playbook guides students and enthusiasts through investigating, detecting, and remediating the automated attacks triggered by the Red Team in **Red vs Blue Pi**.

---

## 🔍 Investigation Matrix: Alerts to TTPs

| Scenario | Triggered Alert | Relevant Artifact / Log File | MITRE ATT&CK ID |
| :--- | :--- | :--- | :--- |
| **1: Web Injection** | `[EXPLOIT DETECTED] Shell Metacharacter / Command Injection` | `/var/log/suricata/eve.json` (HTTP URI) | T1190, T1059 |
| **2: Roasting Suite**| `[KERBEROS ABUSE] Kerberos Service Ticket Request` | `/var/log/suricata/eve.json` (Port 88) | T1558.003, T1558.004 |
| **3: Password Spray**| `[RECON DETECTED] Rapid SMB Connection` | Samba logs (`/var/log/samba/`) | T1110.003 |
| **4: Lateral Movement**| `[RED TEAM ACTIVITY] SYN Scan / SMB Activity` | Suricata EVE + SMB pipe activity | T1021.002 |

---

## 📘 Scenario 1: Web Exploit & Reverse Shell

### 1. Alert Triage
Open the **Blue Team SOC Dashboard** (`http://<pi-ip>:8443`):
- Look for alert: `[EXPLOIT DETECTED] Shell Metacharacter / Command Injection in HTTP Request`.
- Note the Source IP (`172.20.10.100`) and Destination (`172.20.20.20:80`).

### 2. Forensic Log Inspection
Examine the raw Suricata EVE JSON log entry on the host:
```bash
grep "EXPLOIT DETECTED" logs/suricata/eve.json | tail -n 1 | jq .
```
Notice the decoded HTTP payload containing: `; id; uname -a; whoami` or the Python socket reverse shell.

### 3. Blue Team Hardening & Remediation
Open `blue/web/app.py`:
- Replace raw `subprocess.check_output(cmd, shell=True)` with parameterized input execution:
  ```python
  import ipaddress
  # Strict IP validation prevents arbitrary command execution
  try:
      clean_ip = str(ipaddress.ip_address(host.strip()))
      subprocess.check_output(["ping", "-c", "2", clean_ip])
  except ValueError:
      return "Invalid IP address provided."
  ```

---

## 📘 Scenario 2: Active Directory Roasting Defense

### 1. What Happened?
The adversary performed:
- **AS-REP Roasting**: Extracted a Kerberos AS-REP hash for `svc_backup` because `Do not require Kerberos preauthentication` was set.
- **Kerberoasting**: Requested an RC4/AES encrypted TGS service ticket for `svc_sql` by querying its Service Principal Name (`MSSQLSvc/db01.purple.lab:1433`).

### 2. Blue Team Remediation in Samba AD
To remediate these vulnerabilities directly on the Active Directory Domain Controller:

1. **Fix the AS-REP Vulnerable User**:
   Remove the `DONT_REQ_PREAUTH` flag so Kerberos pre-authentication is enforced:
   ```bash
   docker exec -it blue-dc samba-tool user setexpiry svc_backup --days=30
   # Re-enable pre-auth flag in userAccountControl
   ```
2. **Harden Service Accounts Against Kerberoasting**:
   - Change `svc_sql` password to a 25+ character complex password (rendering offline dictionary cracking computationally infeasible).
   - Use Group Managed Service Accounts (gMSA) in production environments.

---

## 📘 Scenario 3: Password Spray Detection & Response

### 1. Detection Pattern
In `logs/suricata/eve.json`:
- Multiple short-lived TCP handshakes to port 445 within a 5-second interval.
- In `/var/log/samba/log.smbd`: Repeated `NT_STATUS_LOGON_FAILURE` events across distinct usernames from the same host.

### 2. Active Defense (Automated IP Containment)
To simulate automated firewall containment (SOAR style), drop traffic from the attacking Red IP:
```bash
# Add host-level drop rule for the attacking IP
sudo iptables -I DOCKER-USER -s 172.20.10.100 -j DROP
```
Verify the attacker gets connection timeouts immediately in their terminal. To unblock:
```bash
sudo iptables -D DOCKER-USER -s 172.20.10.100 -j DROP
```

---

## 📘 Scenario 4: Lateral Movement & Remote SMB Execution

### 1. Detection Artifacts
- The use of administrative shares (`ADMIN$`, `C$`, `IPC$`) by non-standard management accounts.
- Inspect Suricata SMB transaction logs in `eve.json` looking for `smbexec` or `psexec` named pipe creations (e.g., `\PIPE\svcctl`).

### 2. Hardening Measures
- Implement **Network Segmentation**: Block port 445 between standard client endpoints (Workstation-to-Workstation SMB blocking).
- Enforce **Restricted Admin Mode** for remote connections.
