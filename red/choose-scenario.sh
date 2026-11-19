#!/bin/bash

show_menu() {
    clear
    cat << 'EOF'
========================================================================
   ____           _  __     __  ____  _             ____  _ 
  |  _ \ ___   __| | \ \   / / | __ )| |_   _  ___ |  _ \(_)
  | |_) / _ \ / _` |  \ \ / /  |  _ \| | | | |/ _ \| |_) | |
  |  _ <  __/| (_| |   \ V /   | |_) | | |_| |  __/|  __/| |
  |_| \_\___| \__,_|    \_/    |____/|_|\__,_|\___||_|   |_|
           ENTERPRISE ADVERSARY SIMULATION MATRIX (1-10)
========================================================================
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

  [SECURITY EXPERT ARSENAL & REFERENCE]
 13) View Red Team Command Arsenal (Field Manual)
 14) Exit to Shell
========================================================================
EOF
    echo -n "Select an option [1-14]: "
}

while true; do
    show_menu
    read -r choice
    case $choice in
        1) /workspace/scenarios/scenario-1-web-rce.sh; read -p "Press [Enter] to return..." ;;
        2) /workspace/scenarios/scenario-2-roasting.sh; read -p "Press [Enter] to return..." ;;
        3) /workspace/scenarios/scenario-3-pass-spray.sh; read -p "Press [Enter] to return..." ;;
        4) /workspace/scenarios/scenario-4-lateral-smb.sh; read -p "Press [Enter] to return..." ;;
        5) /workspace/scenarios/scenario-5-lockbit-ransomware.sh; read -p "Press [Enter] to return..." ;;
        6) /workspace/scenarios/scenario-6-edgeware-zeroday.sh; read -p "Press [Enter] to return..." ;;
        7) /workspace/scenarios/scenario-7-bloodhound-recon.sh; read -p "Press [Enter] to return..." ;;
        8) /workspace/scenarios/scenario-8-adcs-golden-cert.sh; read -p "Press [Enter] to return..." ;;
        9) /workspace/scenarios/scenario-9-dcsync-replication.sh; read -p "Press [Enter] to return..." ;;
        10) /workspace/scenarios/scenario-10-dns-icmp-exfil.sh; read -p "Press [Enter] to return..." ;;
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
        13)
            clear
            if command -v less &>/dev/null; then
                less /workspace/arsenal/red-team-cheatsheet.md
            else
                cat /workspace/arsenal/red-team-cheatsheet.md | head -n 45
            fi
            read -p "Press [Enter] to return to menu..."
            ;;
        14)
            echo "Exiting to bash shell..."
            break
            ;;
        *)
            echo "Invalid selection. Please choose 1-14."
            sleep 1
            ;;
    esac
done
