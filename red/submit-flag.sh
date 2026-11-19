#!/bin/bash
SCORE_FILE="/workspace/ctf/.score.txt"
mkdir -p /workspace/ctf
touch "$SCORE_FILE"

FLAG="$1"

if [ -z "$FLAG" ]; then
    echo "Usage: /workspace/submit-flag.sh <FLAG{...}>"
    echo ""
    echo "Current Score: $(wc -l < "$SCORE_FILE" | tr -d ' ')/5 Flags Captured"
    exit 1
fi

declare -A VALID_FLAGS=(
    ["FLAG{1_w3b_1nj3ct10n_pwn3d}"]="Flag 1: Web Perimeter Foothold (Command Injection)"
    ["FLAG{2_k3rb3r04st_pr1v_3sc}"]="Flag 2: Kerberos Service Ticket Compromise (svc_sql)"
    ["FLAG{3_4sr3p_r04st_h4sh_cr4ck3d}"]="Flag 3: AS-REP Roasting Offline Decryption (svc_backup)"
    ["FLAG{4_dcsync_ntds_d0m41n_d0m1n4nc3}"]="Flag 4: DCSync Directory Replication Extraction"
    ["FLAG{5_c0v3rt_dns_3xf1l_c4ptur3d}"]="Flag 5: Covert DNS Tunnel Decryption"
)

if [[ -n "${VALID_FLAGS[$FLAG]}" ]]; then
    if grep -qF "$FLAG" "$SCORE_FILE"; then
        echo -e "\n[!] You have ALREADY captured this flag!"
    else
        echo "$FLAG" >> "$SCORE_FILE"
        echo -e "\n========================================================"
        echo -e "  🎉 CORRECT! ${VALID_FLAGS[$FLAG]}"
        echo -e "========================================================"
    fi
else
    echo -e "\n[-] INCORRECT FLAG! Keep hunting..."
fi

CAPTURED=$(wc -l < "$SCORE_FILE" | tr -d ' ')
echo -e "\n🏆 CTF Progress: [$CAPTURED/5] Flags Solved"
if [ "$CAPTURED" -eq 5 ]; then
    echo -e "\n🌟 CONGRATULATIONS! You have completed the entire Red vs Blue CyberLab Challenge!"
fi
