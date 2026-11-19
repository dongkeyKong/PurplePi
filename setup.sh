#!/usr/bin/env bash
set -e

RED='\033[0;31m'
GREEN='\033[0;32m'
BLUE='\033[0;34m'
PURPLE='\033[0;35m'
YELLOW='\033[1;33m'
NC='\033[0m'

echo -e "${PURPLE}======================================================================${NC}"
echo -e "${PURPLE}  ____                       _        ____  _ ${NC}"
echo -e "${PURPLE} |  _ \ _   _ _ __ _ __  ___| | ___  |  _ \(_)${NC}"
echo -e "${PURPLE} | |_) | | | | '__| '_ \ / __| |/ _ \ | |_) | |${NC}"
echo -e "${PURPLE} |  __/| |_| | |  | |_) | (__| |  __/ |  __/| |${NC}"
echo -e "${PURPLE} |_|    \__,_|_|  | .__/ \___|_|\___| |_|   |_|${NC}"
echo -e "${PURPLE}                  |_|                         ${NC}"
echo -e "${YELLOW}           The Pocket Cyber Range for Raspberry Pi${NC}"
echo -e "${BLUE}     Created by Jason Dong (@dongkeykong) | SecureBytez.com${NC}"
echo -e "${PURPLE}======================================================================${NC}"

# Check for root / sudo
if [ "$EUID" -ne 0 ]; then
  echo -e "${RED}[!] Please run setup.sh as root or with sudo: sudo ./setup.sh${NC}"
  exit 1
fi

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

echo -e "${GREEN}[4/5] Building and launching PurplePi containers...${NC}"
docker compose build
docker compose up -d

# Discover Raspberry Pi local IP address
PI_IP=$(hostname -I | awk '{print $1}')
if [ -z "$PI_IP" ]; then
    PI_IP="<your-pi-ip>"
fi

echo -e "\n${PURPLE}======================================================================${NC}"
echo -e "${GREEN}[✓] PurplePi Deployed Successfully!${NC}"
echo -e "${PURPLE}======================================================================${NC}"
echo -e "  🔴 ${RED}Red Team Operator Web Shell:${NC}  http://${PI_IP}:7681"
echo -e "  🛡️ ${BLUE}Blue Team Live SOC Dashboard:${NC} http://${PI_IP}:8443"
echo -e "  🌐 ${YELLOW}Blue Target Web Application:${NC}   http://${PI_IP}:8080"
echo -e "  🏰 ${GREEN}Blue Active Directory DC:${NC}      172.20.20.10 (PURPLE.LAB)"
echo -e "${PURPLE}======================================================================${NC}"
echo -e "\n${YELLOW}Quick Start Guide:${NC}"
echo -e "  1. Open http://${PI_IP}:7681 in your browser to access the Kali shell."
echo -e "  2. In the Kali shell, run: ${GREEN}/workspace/choose-scenario.sh${NC}"
echo -e "  3. Open http://${PI_IP}:8443 to watch the Blue Team SOC fire real-time alerts!"
echo -e "\n${PURPLE}Official Repository: https://github.com/dongkeykong/PurplePi${NC}"
echo -e "${BLUE}Created by Jason Dong | SecureBytez.com${NC}"
echo -e "${PURPLE}======================================================================${NC}\n"
