#!/usr/bin/env bash
set -e

RED='\033[0;31m'
GREEN='\033[0;32m'
BLUE='\033[0;34m'
PURPLE='\033[0;35m'
YELLOW='\033[1;33m'
CYAN='\033[0;36m'
BOLD='\033[1m'
NC='\033[0m'

echo -e "${PURPLE}======================================================================${NC}"
echo -e "${PURPLE}  ____                       _        ____  _ ${NC}"
echo -e "${PURPLE} |  _ \ _   _ _ __ _ __  ___| | ___  |  _ \(_)${NC}"
echo -e "${PURPLE} | |_) | | | | '__| '_ \ / __| |/ _ \ | |_) | |${NC}"
echo -e "${PURPLE} |  __/| |_| | |  | |_) | (__| |  __/ |  __/| |${NC}"
echo -e "${PURPLE} |_|    \__,_|_|  | .__/ \___|_|\___| |_|   |_|${NC}"
echo -e "${PURPLE}                  |_|                         ${NC}"
echo -e "${YELLOW}${BOLD}           The Pocket Cyber Range for Raspberry Pi${NC}"
echo -e "${BLUE}     Created by Jason Dong (@dongkeykong) | SecureBytez.com${NC}"
echo -e "${PURPLE}======================================================================${NC}"

# Check for root / sudo
if [ "$EUID" -ne 0 ]; then
  echo -e "${RED}[!] Please run setup.sh as root or with sudo: sudo ./setup.sh${NC}"
  exit 1
fi

NON_INTERACTIVE=false
PULL_IMAGES=false
for arg in "$@"; do
    if [ "$arg" == "--non-interactive" ] || [ "$arg" == "--yes" ] || [ "$arg" == "-y" ]; then
        NON_INTERACTIVE=true
    fi
    if [ "$arg" == "--pull" ]; then
        PULL_IMAGES=true
    fi
done

PI_IP=$(hostname -I 2>/dev/null | awk '{print $1}')
if [ -z "$PI_IP" ]; then
    PI_IP="127.0.0.1"
fi

TOTAL_RAM_MB=$(free -m 2>/dev/null | awk '/^Mem:/{print $2}')
CPU_ARCH=$(uname -m 2>/dev/null || echo "unknown")

# ==============================================================================
# INTERACTIVE TERMINAL WIZARD (Runs if interactive terminal and not bypassed)
# ==============================================================================
if [ "$NON_INTERACTIVE" = false ] && [ -t 0 ]; then
    echo -e "\n${CYAN}${BOLD}┌─────────────────────────────────────────────────────────────┐${NC}"
    echo -e "${CYAN}${BOLD}│            🟣  PurplePi Range Setup Wizard                   │${NC}"
    echo -e "${CYAN}${BOLD}├─────────────────────────────────────────────────────────────┤${NC}"
    echo -e "${CYAN}${BOLD}│  Guided setup: press Enter to accept recommended defaults!  │${NC}"
    echo -e "${CYAN}${BOLD}└─────────────────────────────────────────────────────────────┘${NC}\n"

    # Step 1: Hardware & System Check
    echo -e "${GREEN}[Wizard 1/3] Hardware Compatibility Check:${NC}"
    echo -e "  CPU Architecture: ${BOLD}${CYAN}${CPU_ARCH}${NC}"
    if [ "$CPU_ARCH" != "aarch64" ] && [ "$CPU_ARCH" != "x86_64" ]; then
        echo -e "  ${YELLOW}⚠ Warning: Recommended architecture is aarch64 (Pi 4/5) or x86_64.${NC}"
    fi

    if [ -n "$TOTAL_RAM_MB" ]; then
        echo -e "  Total Detected RAM: ${BOLD}${CYAN}${TOTAL_RAM_MB} MB${NC}"
        if [ "$TOTAL_RAM_MB" -lt 1900 ]; then
            echo -e "  ${YELLOW}⚠ Notice: PurplePi uses ~2.5 GB RAM when all containers run. A 4GB+ Pi is recommended.${NC}"
        else
            echo -e "  ${GREEN}✔ RAM requirement verified!${NC}"
        fi
    fi

    echo -e "  Host IP: ${BOLD}${GREEN}${PI_IP}${NC}"
    read -r -p "  Confirm Host IP for Range URLs [${PI_IP}]: " INPUT_IP
    if [ -n "$INPUT_IP" ]; then
        PI_IP="$INPUT_IP"
    fi

    # Step 2: Deployment Mode Choice
    echo -e "\n${GREEN}[Wizard 2/3] Build vs Pull Strategy:${NC}"
    echo -e "  How would you like Docker to initialize your Cyber Range?"
    echo -e "    ${BOLD}[1]${NC} Build Locally (Default - builds custom ARM64/AMD64 containers on this Pi)"
    echo -e "    ${BOLD}[2]${NC} Pull Pre-built Images from Registry (Fastest - if images are available)"
    read -r -p "  Select build strategy [1-2, default: 1]: " BUILD_CHOICE
    if [ "$BUILD_CHOICE" == "2" ]; then
        PULL_IMAGES=true
    fi

    # Step 3: Confirmation
    echo -e "\n${GREEN}[Wizard 3/3] Ready to Launch:${NC}"
    echo -e "  • Web Terminal Shell: ${CYAN}http://${PI_IP}:7681${NC}"
    echo -e "  • Blue Team SOC UI:   ${CYAN}http://${PI_IP}:8443${NC}"
    echo -e "  • Target Diagnostic:  ${CYAN}http://${PI_IP}:8080${NC}"
    read -r -p "  Proceed with automated deployment? [Y/n]: " PROCEED_CHOICE
    if [ "$PROCEED_CHOICE" == "n" ] || [ "$PROCEED_CHOICE" == "N" ]; then
        echo -e "${YELLOW}[*] Setup cancelled by user.${NC}"
        exit 0
    fi
    echo ""
fi

# ==============================================================================
# CORE DEPLOYMENT STEPS
# ==============================================================================

echo -e "\n${GREEN}[1/5] Checking Docker & Docker Compose prerequisites...${NC}"
if ! command -v docker &> /dev/null; then
    echo -e "${YELLOW}[*] Installing Docker engine...${NC}"
    curl -fsSL https://get.docker.com -o get-docker.sh
    sh get-docker.sh
    rm -f get-docker.sh
    usermod -aG docker "$SUDO_USER" 2>/dev/null || true
fi

# Ensure docker compose plugin exists
if ! docker compose version &> /dev/null; then
    echo -e "${YELLOW}[*] Installing Docker Compose plugin...${NC}"
    apt-get update && apt-get install -y docker-compose-plugin
fi

echo -e "${GREEN}[2/5] Creating log and persistence directories...${NC}"
mkdir -p logs/suricata logs/triage logs/pcaps
chmod -R 777 logs/

echo -e "${GREEN}[3/5] Enabling IP Forwarding between virtual subnets...${NC}"
sysctl -w net.ipv4.ip_forward=1
if ! grep -q "^net.ipv4.ip_forward=1" /etc/sysctl.conf 2>/dev/null; then
    echo "net.ipv4.ip_forward=1" >> /etc/sysctl.conf
fi

echo -e "${GREEN}[4/5] Initializing PurplePi Cyber Range containers...${NC}"
echo -e "${CYAN}[*] Checking for pre-built container images (GitHub Container Registry)...${NC}"
if docker compose pull 2>/dev/null; then
    echo -e "${GREEN}[✓] Prebuilt images loaded successfully! Launching range in seconds...${NC}"
    docker compose up -d
else
    echo -e "${YELLOW}[!] Prebuilt image pull skipped or offline. Building locally from Dockerfiles...${NC}"
    docker compose build
    docker compose up -d
fi

echo -e "\n${PURPLE}======================================================================${NC}"
echo -e "${GREEN}${BOLD}[✓] PurplePi Deployed Successfully!${NC}"
echo -e "${PURPLE}======================================================================${NC}"
echo -e "  🔴 ${RED}${BOLD}Red Team Operator Web Shell:${NC}  http://${PI_IP}:7681"
echo -e "  🛡️ ${BLUE}${BOLD}Blue Team Live SOC Dashboard:${NC} http://${PI_IP}:8443"
echo -e "  🌐 ${YELLOW}${BOLD}Blue Target Web Application:${NC}   http://${PI_IP}:8080"
echo -e "  🏰 ${GREEN}${BOLD}Blue Active Directory DC:${NC}      172.20.20.10 (PURPLE.LAB)"
echo -e "${PURPLE}======================================================================${NC}"
echo -e "\n${YELLOW}${BOLD}Quick Start Guide (Getting Your Hands Dirty):${NC}"
echo -e "  1. Open ${CYAN}http://${PI_IP}:7681${NC} in your browser to access the Kali shell."
echo -e "  2. In the Kali shell, run: ${GREEN}${BOLD}/workspace/choose-scenario.sh${NC}"
echo -e "  3. Open ${CYAN}http://${PI_IP}:8443${NC} in a second window to watch the SOC fire real-time alerts!"
echo -e "\n${PURPLE}Official Repository: https://github.com/dongkeykong/PurplePi${NC}"
echo -e "${BLUE}Created by Jason Dong | SecureBytez.com${NC}"
echo -e "${PURPLE}======================================================================${NC}\n"
