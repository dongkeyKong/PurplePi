#!/usr/bin/env bash
set -e

# ============================================================================
# 🟣 PurplePi: Blue Team Guided Remediation & Hardening Module
# Teaches the full Defend & Verify lifecycle:
#   1. Inspect vulnerable configuration
#   2. Apply production defense / security control
#   3. Re-test against Red Team scenario to verify mitigation
# ============================================================================

RED='\033[0;31m'
GREEN='\033[0;32m'
BLUE='\033[0;34m'
YELLOW='\033[1;33m'
PURPLE='\033[0;35m'
NC='\033[0m'

show_menu() {
    clear
    cat << EOF
========================================================================
   ____  _             ____                       _ _       _   _             
  | __ )| |_   _  ___ |  _ \ ___ _ __ ___   ___  __| (_) __ _| |_(_) ___  _ __  
  |  _ \| | | | |/ _ \| |_) / _ \ '_ \` _ \ / _ \/ _\` | |/ _\` | __| |/ _ \| '_ \ 
  | |_) | | |_| |  __/|  _ <  __/ | | | | |  __/ (_| | | (_| | |_| | (_) | | | |
  |____/|_|\__,_|\___||_| \_\___|_| |_| |_|\___|\__,_|_|\__,_|\__|_|\___/|_| |_|
            DEFENDER HARDENING & REMEDIATION WORKSHOP
========================================================================
  [REMEDIATION CHALLENGES]
  1) Remediate Web Perimeter: Patch Command Injection in Diagnostic Portal
  2) Remediate Active Directory: Harden AS-REP Roastable Account (Enforce Pre-Auth)
  3) Remediate Active Directory: Mitigate Kerberoasting (Rotate & Reset SPN)
  4) Reset All Target Environments to Default Vulnerable Training State
  5) View SOC Incident Response Playbook
  6) Exit
========================================================================
EOF
    echo -n "Select a remediation challenge [1-6]: "
}

remediate_web() {
    echo -e "\n${BLUE}[*] Challenge 1: Hardening the Web Diagnostic Portal against T1190...${NC}"
    echo "    Vulnerability: Direct concatenation of user input into shell=True subprocess execution."
    echo "    Remediation: Sanitize input by strictly validating IPv4 address syntax before ping."

    docker exec blue-web python3 -c '
code = """from flask import Flask, request, render_template_string
import subprocess
import re

app = Flask(__name__)

TEMPLATE = \"\"\"
<!DOCTYPE html>
<html>
<head>
    <title>Corp Network Diagnostic Portal [HARDENED]</title>
    <style>
        body { font-family: monospace; background: #0d1117; color: #58a6ff; padding: 40px; }
        .box { border: 1px solid #238636; padding: 20px; border-radius: 8px; max-width: 600px; }
        input[type=text] { width: 80%; padding: 8px; background: #161b22; color: #fff; border: 1px solid #30363d; }
        input[type=submit] { padding: 8px 15px; background: #238636; color: #fff; border: none; cursor: pointer; }
        pre { background: #161b22; padding: 15px; border-radius: 4px; color: #7ee787; overflow-x: auto; }
        .secure-badge { color: #2ea043; font-weight: bold; }
    </style>
</head>
<body>
    <div class="box">
        <h2>Corporate Intranet - Ping Diagnostic Tool <span class="secure-badge">[PATCHED]</span></h2>
        <p>Security Status: Input strictly validated to IPv4 characters only.</p>
        <form method="GET">
            <input type="text" name="host" placeholder="e.g. 172.20.20.10" value="{{ host or \'\' }}">
            <input type="submit" value="Ping Host">
        </form>
        {% if output %}
        <h3>Output:</h3>
        <pre>{{ output }}</pre>
        {% endif %}
    </div>
</body>
</html>
\"\"\"

@app.route("/", methods=["GET"])
def index():
    host = request.args.get("host")
    output = ""
    if host:
        # STRICT DEFENSE: Whitelist only valid IP characters
        if not re.match(r"^[0-9]{1,3}\.[0-9]{1,3}\.[0-9]{1,3}\.[0-9]{1,3}$", host.strip()):
            output = "SECURITY ERROR: Invalid host format! Only pure IPv4 addresses are permitted."
        else:
            try:
                # Safe execution with argument list (shell=False)
                output = subprocess.check_output(["ping", "-c", "2", host.strip()], stderr=subprocess.STDOUT, text=True)
            except Exception as e:
                output = str(e)
    return render_template_string(TEMPLATE, host=host, output=output)

if __name__ == "__main__":
    app.run(host="0.0.0.0", port=80)
"""
with open("/app/app.py", "w") as f:
    f.write(code)
'
    docker restart blue-web > /dev/null
    echo -e "${GREEN}[✓] SUCCESS: blue-web hardened! User input is now strictly regex-validated.${NC}"
    echo -e "    Test it: Re-run Scenario 1 in Red Terminal. Metacharacters (; && |) are now blocked!"
}

remediate_asrep() {
    echo -e "\n${BLUE}[*] Challenge 2: Remediating AS-REP Roasting on svc_backup...${NC}"
    echo "    Vulnerability: userAccountControl has DONT_REQ_PREAUTH flag enabled."
    echo "    Remediation: Enforce standard Kerberos Pre-Authentication on the account."

    docker exec blue-dc bash -c '
cat << "EOF" > /tmp/harden_asrep.ldif
dn: CN=svc_backup,CN=Users,DC=purple,DC=lab
changetype: modify
replace: userAccountControl
userAccountControl: 512
EOF
ldbmodify -H /var/lib/samba/private/sam.ldb /tmp/harden_asrep.ldif
rm -f /tmp/harden_asrep.ldif
'
    echo -e "${GREEN}[✓] SUCCESS: Kerberos Pre-Authentication enforced on svc_backup.${NC}"
    echo -e "    Test it: Re-run Scenario 2 in Red Terminal. GetNPUsers will fail to pull the hash!"
}

remediate_kerberoast() {
    echo -e "\n${BLUE}[*] Challenge 3: Mitigating Kerberoasting on svc_sql...${NC}"
    echo "    Vulnerability: Standard user account holds a Service Principal Name with weak password."
    echo "    Remediation: Remove SPN from standard user or enforce 25+ character AES-256 managed password."

    docker exec blue-dc bash -c '
samba-tool spn delete "MSSQLSvc/db01.purple.lab:1433" svc_sql -U Administrator --password="P@ssw0rd123!"
'
    echo -e "${GREEN}[✓] SUCCESS: Service Principal Name removed from svc_sql.${NC}"
    echo -e "    Test it: Re-run Scenario 2 in Red Terminal. GetUserSPNs will find zero roastable SPNs!"
}

reset_defaults() {
    echo -e "\n${YELLOW}[*] Resetting all targets to default vulnerable homelab state...${NC}"
    docker exec blue-dc /seed-vulnerabilities.sh
    docker exec blue-web python3 -c '
code = """from flask import Flask, request, render_template_string
import subprocess

app = Flask(__name__)

TEMPLATE = \"\"\"
<!DOCTYPE html>
<html>
<head>
    <title>Corp Network Diagnostic Portal</title>
    <style>
        body { font-family: monospace; background: #0d1117; color: #58a6ff; padding: 40px; }
        .box { border: 1px solid #30363d; padding: 20px; border-radius: 8px; max-width: 600px; }
        input[type=text] { width: 80%; padding: 8px; background: #161b22; color: #fff; border: 1px solid #30363d; }
        input[type=submit] { padding: 8px 15px; background: #238636; color: #fff; border: none; cursor: pointer; }
        pre { background: #161b22; padding: 15px; border-radius: 4px; color: #7ee787; overflow-x: auto; }
    </style>
</head>
<body>
    <div class="box">
        <h2>Corporate Intranet - Ping Diagnostic Tool</h2>
        <p>Target System: Blue Team Internal Diagnostic Node</p>
        <form method="GET">
            <input type="text" name="host" placeholder="e.g. 172.20.20.10" value="{{ host or \'\' }}">
            <input type="submit" value="Ping Host">
        </form>
        {% if output %}
        <h3>Output:</h3>
        <pre>{{ output }}</pre>
        {% endif %}
    </div>
</body>
</html>
\"\"\"

@app.route("/", methods=["GET"])
def index():
    host = request.args.get("host")
    output = ""
    if host:
        cmd = f"ping -c 2 {host}"
        try:
            output = subprocess.check_output(cmd, shell=True, stderr=subprocess.STDOUT, text=True)
        except subprocess.CalledProcessError as e:
            output = e.output
    return render_template_string(TEMPLATE, host=host, output=output)

if __name__ == "__main__":
    app.run(host="0.0.0.0", port=80)
"""
with open("/app/app.py", "w") as f:
    f.write(code)
'
    docker restart blue-web > /dev/null
    echo -e "${GREEN}[✓] Homelab targets reset to default vulnerable training state!${NC}"
}

while true; do
    show_menu
    read -r choice
    case $choice in
        1) remediate_web; read -p "Press [Enter] to return..." ;;
        2) remediate_asrep; read -p "Press [Enter] to return..." ;;
        3) remediate_kerberoast; read -p "Press [Enter] to return..." ;;
        4) reset_defaults; read -p "Press [Enter] to return..." ;;
        5)
            clear
            if command -v less &>/dev/null; then
                less blue/playbooks/soc-analyst-playbook.md
            else
                cat blue/playbooks/soc-analyst-playbook.md | head -n 45
            fi
            read -p "Press [Enter] to return..."
            ;;
        6)
            echo "Exiting..."
            break
            ;;
        *)
            echo "Invalid selection."
            sleep 1
            ;;
    esac
done
