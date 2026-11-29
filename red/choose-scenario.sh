#!/bin/bash

# Mode toggle: 0 = Fast Automated Execution, 1 = Guided Learning Walkthrough
GUIDED_MODE=0

run_scenario() {
    local num="$1"
    local script="$2"
    local name="$3"
    local mitre="$4"
    local desc="$5"
    local what_blue_sees="$6"

    clear
    echo "========================================================================"
    echo " 🎯 [SCENARIO $num] $name"
    echo " 🏷️  MITRE ATT&CK: $mitre"
    echo "========================================================================"
    
    if [ "$GUIDED_MODE" -eq 1 ]; then
        echo -e "\n📖 [OPERATIONAL OBJECTIVE]:"
        echo "   $desc"
        echo -e "\n🛡️  [WHAT BLUE TEAM SEES]:"
        echo "   $what_blue_sees"
        echo -e "\n------------------------------------------------------------------------"
        read -p "▶️  Press [Enter] to launch the offensive stage..."
        echo ""
    fi

    "$script"

    if [ "$GUIDED_MODE" -eq 1 ]; then
        echo -e "\n------------------------------------------------------------------------"
        echo "💡 [LEARNER ACTION ITEM]:"
        echo "   1. Switch to the Blue SOC Dashboard (http://<pi-ip>:8443)."
        echo "   2. Correlate the signature and source IP for this MITRE technique."
        echo "------------------------------------------------------------------------"
    fi

    read -p "Press [Enter] to return to the matrix menu..."
}

show_menu() {
    clear
    local mode_str="[⚡ FAST AUTOMATED]"
    if [ "$GUIDED_MODE" -eq 1 ]; then
        mode_str="[🎓 GUIDED WALKTHROUGH]"
    fi

    cat << EOF
========================================================================
   ____           _  __     __  ____  _             ____  _ 
  |  _ \ ___   __| | \ \   / / | __ )| |_   _  ___ |  _ \(_)
  | |_) / _ \ / _\` |  \ \ / /  |  _ \| | | | |/ _ \| |_) | |
  |  _ <  __/| (_| |   \ V /   | |_) | | |_| |  __/|  __/| |
  |_| \_\___| \__,_|    \_/    |____/|_|\__,_|\___||_|   |_|
           ENTERPRISE ADVERSARY SIMULATION MATRIX (1-10)
                 CURRENT MODE: $mode_str
========================================================================
  [TRAINING MODE TOGGLE]
  g) Toggle Mode between [Fast Automated] and [Guided Walkthrough]

  [LEVEL 1: COMMON RECON & EXPLOITATION]
  1) Scenario 1: Web Exploit & Reverse Shell (Command Injection)
  2) Scenario 2: Active Directory Roasting (AS-REP & Kerberoasting)
  3) Scenario 3: Internal Password Spraying (NetExec)
  4) Scenario 4: Lateral Movement & Remote SMB Execution (smbexec)

  [LEVEL 2: ENTERPRISE & HEADLINE THREATS]
  5) Scenario 5: LockBit / Scattered Spider Ransomware Killchain
  6) Scenario 6: Perimeter Gateway Zero-Day Breach (Ivanti / PAN-OS)
  7) Scenario 7: BloodHound Active Directory Graph Reconnaissance

  [LEVEL 3: ADVANCED / STEALTH / RARE NATION-STATE]
  8) Scenario 8: AD CS / Golden Certificate Forgery (ESC1 Abuse)
  9) Scenario 9: DCSync Directory Replication Attack (Total Domain Takeover)
 10) Scenario 10: Covert Exfiltration via DNS & ICMP Tunnels

  [AUTOMATION & SIMULATION ENGINES]
 11) Run Full 10-Stage Enterprise Killchain (1 through 10 in Sequence)
 12) Start Purple Chaos Daemon (Continuous Automated Background Traffic)
 13) Launch Timed Incident Response Speedrun (3-Minute Live Challenge)

  [SECURITY EXPERT ARSENAL & REFERENCE]
 14) View Red Team Command Arsenal (Field Manual)
 15) Exit to Shell
========================================================================
EOF
    echo -n "Select an option [1-15 or 'g']: "
}

while true; do
    show_menu
    read -r choice
    case $choice in
        g|G)
            if [ "$GUIDED_MODE" -eq 0 ]; then
                GUIDED_MODE=1
            else
                GUIDED_MODE=0
            fi
            ;;
        1)
            run_scenario 1 \
                "/workspace/scenarios/scenario-1-web-rce.sh" \
                "Web Exploit & Reverse Shell" \
                "T1190 (Exploitation of Remote Service) -> T1059.004 (Unix Shell)" \
                "Injects unsanitized command delimiters (; && |) into HTTP GET parameters to gain an interactive reverse shell on the web container." \
                "Suricata alerts on shell metacharacters in HTTP URI. Netcat connects back on port 4444."
            ;;
        2)
            run_scenario 2 \
                "/workspace/scenarios/scenario-2-roasting.sh" \
                "Active Directory Roasting Suite (AS-REP & Kerberoasting)" \
                "T1558.004 (AS-REP Roasting) & T1558.003 (Kerberoasting)" \
                "Harvester pulls offline crackable hashes: GetNPUsers (DONT_REQ_PREAUTH users) & GetUserSPNs (service ticket Kerberos abuse)." \
                "Suricata alerts on rapid Kerberos TGS-REQ requests and rogue Kerberos pre-auth queries."
            ;;
        3)
            run_scenario 3 \
                "/workspace/scenarios/scenario-3-pass-spray.sh" \
                "Internal Password Spraying (NetExec)" \
                "T1110.003 (Password Spraying)" \
                "Performs low-and-slow authentication against all domain accounts using a single common seasonal password to avoid account lockouts." \
                "Suricata captures repeated rapid SMB/Kerberos authentication sessions across endpoints."
            ;;
        4)
            run_scenario 4 \
                "/workspace/scenarios/scenario-4-lateral-smb.sh" \
                "Lateral Movement & SMB Execution (smbexec)" \
                "T1021.002 (SMB/Windows Admin Shares) & T1543.003 (Windows Service)" \
                "Leverages cracked domain credentials to execute commands on remote endpoints via Windows IPC/Admin shares." \
                "Suricata alerts on administrative SMB write actions and remote execution patterns."
            ;;
        5)
            run_scenario 5 \
                "/workspace/scenarios/scenario-5-lockbit-ransomware.sh" \
                "LockBit / Scattered Spider Ransomware Killchain" \
                "T1486 (Data Encrypted for Impact) & T1489 (Service Stop)" \
                "Simulates multi-stage ransomware: drops extortion notes across target shares and simulates file encryption behavior." \
                "CRITICAL: SOAR Auto-Containment immediately fires, triggering automated iptables quarantine."
            ;;
        6)
            run_scenario 6 \
                "/workspace/scenarios/scenario-6-edgeware-zeroday.sh" \
                "Perimeter Gateway Zero-Day Breach (Ivanti / PAN-OS)" \
                "T1190 (Exploit Public-Facing App) & T1048 (Exfiltration)" \
                "Simulates zero-day path traversal and pipe-to-shell payloads modeled on major perimeter appliance advisories." \
                "Suricata flags remote stage2 execution; SOAR engine quarantines attacking source IP."
            ;;
        7)
            run_scenario 7 \
                "/workspace/scenarios/scenario-7-bloodhound-recon.sh" \
                "BloodHound Active Directory Graph Reconnaissance" \
                "T1087 (Account Discovery) & T1069 (Permission Groups Discovery)" \
                "Executes comprehensive LDAP domain enumeration to discover ACL attack paths to Domain Admins." \
                "Suricata triggers high-frequency LDAP query threshold alert (SID 1000007)."
            ;;
        8)
            run_scenario 8 \
                "/workspace/scenarios/scenario-8-adcs-golden-cert.sh" \
                "AD CS / Golden Certificate Forgery (ESC1 Abuse)" \
                "T1649 (Steal or Forge Authentication Certificates)" \
                "Requests an X.509 client certificate for Domain Admins using misconfigured Certificate Templates (ESC1)." \
                "Suricata and DC logs show anomalous certificate requests and Kerberos PKINIT exchanges."
            ;;
        9)
            run_scenario 9 \
                "/workspace/scenarios/scenario-9-dcsync-replication.sh" \
                "DCSync Directory Replication Attack" \
                "T1003.006 (OS Credential Dumping: DCSync / DRSUAPI)" \
                "Abuses GetNCChanges rights to mimic a Domain Controller and extract password hashes (including KRBTGT) over MS-DRSR." \
                "Suricata fires [CRITICAL DOMAIN BREACH]; SOAR triggers immediate perimeter quarantine."
            ;;
        10)
            run_scenario 10 \
                "/workspace/scenarios/scenario-10-dns-icmp-exfil.sh" \
                "Covert Exfiltration via DNS & ICMP Tunnels" \
                "T1048.003 (Exfiltration Over Alternative Protocol)" \
                "Encodes sensitive target data inside custom ICMP ping payloads and high-entropy DNS subdomain requests." \
                "Suricata alerts on large ICMP data payloads (>64 bytes) and high-entropy DNS tunnel lookups."
            ;;
        11)
            echo "[*] Running Full 10-Stage Enterprise Killchain..."
            for s in $(seq 1 10); do
                case $s in
                    1) /workspace/scenarios/scenario-1-web-rce.sh ;;
                    2) /workspace/scenarios/scenario-2-roasting.sh ;;
                    3) /workspace/scenarios/scenario-3-pass-spray.sh ;;
                    4) /workspace/scenarios/scenario-4-lateral-smb.sh ;;
                    5) /workspace/scenarios/scenario-5-lockbit-ransomware.sh ;;
                    6) /workspace/scenarios/scenario-6-edgeware-zeroday.sh ;;
                    7) /workspace/scenarios/scenario-7-bloodhound-recon.sh ;;
                    8) /workspace/scenarios/scenario-8-adcs-golden-cert.sh ;;
                    9) /workspace/scenarios/scenario-9-dcsync-replication.sh ;;
                    10) /workspace/scenarios/scenario-10-dns-icmp-exfil.sh ;;
                esac
                sleep 2
            done
            echo -e "\n[+] Full 10-Stage Killchain Complete!"
            read -p "Press [Enter] to return to menu..."
            ;;
        12) /workspace/scenarios/chaos-daemon.sh ;;
        13) /workspace/scenarios/speedrun-challenge.sh; read -p "Press [Enter] to return to menu..." ;;
        14)
            clear
            if command -v less &>/dev/null; then
                less /workspace/arsenal/red-team-cheatsheet.md
            else
                cat /workspace/arsenal/red-team-cheatsheet.md | head -n 45
            fi
            read -p "Press [Enter] to return to menu..."
            ;;
        15)
            echo "Exiting to bash shell..."
            break
            ;;
        *)
            echo "Invalid selection. Please choose 1-14 or 'g'."
            sleep 1
            ;;
    esac
done
