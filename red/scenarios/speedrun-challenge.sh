#!/bin/bash
set -e

# ==============================================================================
# 🟣 PurplePi: Timed Red vs Blue Incident Response Speedrun Challenge
# Simulates a live breach where the defender must race against the clock!
# ==============================================================================

RED='\033[0;31m'
GREEN='\033[0;32m'
BLUE='\033[0;34m'
YELLOW='\033[1;33m'
PURPLE='\033[0;35m'
NC='\033[0m'

clear
echo -e "${PURPLE}======================================================================${NC}"
echo -e "${PURPLE}   ⚡ PURPLEPI INCIDENT RESPONSE SPEEDRUN CHALLENGE                   ${NC}"
echo -e "${PURPLE}======================================================================${NC}"
echo -e " An advanced persistent threat actor has penetrated the perimeter!"
echo -e " You have ${YELLOW}180 SECONDS (3 MINUTES)${NC} to:"
echo -e "   1. Observe live attacks firing on the Blue SOC Dashboard (:8443)."
echo -e "   2. Identify the attack technique in Suricata NIDS telemetry."
echo -e "   3. Capture at least 1 flag and run the matching remediation."
echo -e "${PURPLE}======================================================================${NC}\n"

read -p "Press [Enter] when ready to start the clock..."

START_TIME=$(date +%s)
TIME_LIMIT=180

# Launch 3 random adversary attacks in background
SCENARIOS=(1 2 5 6 9)
RANDOM_SCENARIO=${SCENARIOS[$RANDOM % ${#SCENARIOS[@]}]}

echo -e "\n${RED}[!] ATTACK IN PROGRESS: APT has initiated a stealth attack chain...${NC}"
case $RANDOM_SCENARIO in
    1) /workspace/scenarios/scenario-1-web-rce.sh > /dev/null 2>&1 & ;;
    2) /workspace/scenarios/scenario-2-roasting.sh > /dev/null 2>&1 & ;;
    5) /workspace/scenarios/scenario-5-lockbit-ransomware.sh > /dev/null 2>&1 & ;;
    6) /workspace/scenarios/scenario-6-edgeware-zeroday.sh > /dev/null 2>&1 & ;;
    9) /workspace/scenarios/scenario-9-dcsync-replication.sh > /dev/null 2>&1 & ;;
esac

echo -e "${BLUE}[*] Threat telemetry is streaming to http://<pi-ip>:8443!${NC}"
echo -e "${YELLOW}[*] Clock is ticking! Inspect Suricata logs or submit captured flag...${NC}\n"

while true; do
    CURRENT_TIME=$(date +%s)
    ELAPSED=$((CURRENT_TIME - START_TIME))
    REMAINING=$((TIME_LIMIT - ELAPSED))

    if [ "$REMAINING" -le 0 ]; then
        echo -e "\n${RED}======================================================================${NC}"
        echo -e "${RED} ⏱️ TIME EXPIRED! The adversary completed their objectives.            ${NC}"
        echo -e " Review the logs on :8443 and try the speedrun challenge again!"
        echo -e "${RED}======================================================================${NC}\n"
        break
    fi

    echo -ne "\r⏳ Time Remaining: ${YELLOW}${REMAINING}s${NC} | Type flag or 'quit': "
    read -t 5 USER_INPUT || true

    if [ "$USER_INPUT" == "quit" ]; then
        echo -e "\nExiting Speedrun..."
        break
    elif [[ "$USER_INPUT" == FLAG* ]]; then
        /workspace/submit-flag.sh "$USER_INPUT"
        echo -e "\n${GREEN}======================================================================${NC}"
        echo -e "${GREEN} 🏆 SPEEDRUN COMPLETE! You successfully neutralized the incident!     ${NC}"
        echo -e " Completed in: $((TIME_LIMIT - REMAINING)) seconds."
        echo -e "${GREEN}======================================================================${NC}\n"
        break
    fi
done
