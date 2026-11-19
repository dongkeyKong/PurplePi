#!/usr/bin/env bash
set -e

RED='\033[0;31m'
GREEN='\033[0;32m'
BLUE='\033[0;34m'
YELLOW='\033[1;33m'
NC='\033[0m'

echo -e "${BLUE}======================================================================${NC}"
echo -e "${RED}       ____           _  __     __  ____  _             ${NC}"
echo -e "${RED}      |  _ \ ___   __| | \ \   / / | __ )| |_   _  ___  ${NC}"
echo -e "${GREEN}      | |_) / _ \ / _` |  \ \ / /  |  _ \| | | | |/ _ \ ${NC}"
echo -e "${BLUE}      |  _ <  __/| (_| |   \ V /   | |_) | | |_| |  __/ ${NC}"
echo -e "${BLUE}      |_| \_\___| \__,_|    \_/    |____/|_|\__,_|\___| ${NC}"
echo -e "${YELLOW}           Raspberry Pi Portable CyberLab (Red vs Blue)${NC}"
echo -e "${BLUE}     Created by Jason Dong (@dongkeykong) | SecureBytez.com${NC}"
echo -e "${BLUE}======================================================================${NC}"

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

echo -e "${GREEN}[4/5] Building and launching Red vs Blue containers...${NC}"
docker compose build
docker compose up -d

# Discover Raspberry Pi local IP address
PI_IP=$(hostname -I | awk '{print $1}')
if [ -z "$PI_IP" ]; then
    PI_IP="<your-pi-ip>"
fi

echo -e "\n${BLUE}======================================================================${NC}"
echo -e "${GREEN}[✓] Red vs Blue Pi Deployed Successfully!${NC}"
echo -e "${BLUE}======================================================================${NC}"
echo -e "  🔴 ${RED}Red Team Operator Web Shell:${NC}  http://${PI_IP}:7681"
echo -e "  🛡️ ${BLUE}Blue Team Live SOC Dashboard:${NC} http://${PI_IP}:8443"
echo -e "  🌐 ${YELLOW}Blue Target Web Application:${NC}   http://${PI_IP}:8080"
echo -e "  🏰 ${GREEN}Blue Active Directory DC:${NC}      172.20.20.10 (PURPLE.LAB)"
echo -e "${BLUE}======================================================================${NC}"
echo -e "\n${YELLOW}Quick Start Guide:${NC}"
echo -e "  1. Open http://${PI_IP}:7681 in your browser to access the Kali shell."
echo -e "  2. In the Kali shell, run: ${GREEN}/workspace/choose-scenario.sh${NC}"
echo -e "  3. Open http://${PI_IP}:8443 to watch the Blue Team SOC fire real-time alerts!"
echo -e "\n${BLUE}Official Repository: https://github.com/dongkeykong/RedVBluePi${NC}"
echo -e "${BLUE}Created by Jason Dong | SecureBytez.com${NC}"
echo -e "${BLUE}======================================================================${NC}\n"
