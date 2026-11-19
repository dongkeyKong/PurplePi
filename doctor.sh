#!/usr/bin/env bash
set -e

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

echo -e "${BLUE}======================================================================${NC}"
echo -e "${YELLOW}       🩺 Red vs Blue Pi Pre-Flight Environmental Diagnostic        ${NC}"
echo -e "${BLUE}======================================================================${NC}"

FAILURES=0

# 1. Architecture Check
ARCH=$(uname -m)
echo -n "[1/5] Checking CPU Architecture ($ARCH)... "
if [[ "$ARCH" == "aarch64" || "$ARCH" == "arm64" ]]; then
    echo -e "${GREEN}[OK] Native ARM64 (Raspberry Pi 4/5 Compatible)${NC}"
elif [[ "$ARCH" == "x86_64" ]]; then
    echo -e "${YELLOW}[WARNING] x86_64 Host detected. Multi-arch images will build, but performance is optimized for Pi ARM64.${NC}"
else
    echo -e "${RED}[FAIL] Unsupported CPU architecture: $ARCH${NC}"
    FAILURES=$((FAILURES + 1))
fi

# 2. RAM Check
TOTAL_MEM=$(free -m 2>/dev/null | awk '/^Mem:/{print $2}' || echo "4096")
echo -n "[2/5] Checking System Memory (${TOTAL_MEM}MB)... "
if [ "$TOTAL_MEM" -ge 1800 ]; then
    echo -e "${GREEN}[OK] Sufficient RAM Available${NC}"
else
    echo -e "${RED}[FAIL] Low RAM! Need at least 2GB free. (Detected: ${TOTAL_MEM}MB)${NC}"
    FAILURES=$((FAILURES + 1))
fi

# 3. Docker & Compose Check
echo -n "[3/5] Checking Docker & Docker Compose Engine... "
if command -v docker &> /dev/null && docker compose version &> /dev/null; then
    echo -e "${GREEN}[OK] Docker and Docker Compose installed${NC}"
else
    echo -e "${YELLOW}[NOTE] Docker not installed. ./setup.sh will auto-install it.${NC}"
fi

# 4. Port Conflict Check (7681, 8080, 8443)
echo -n "[4/5] Checking Port Conflicts (7681, 8080, 8443)... "
CONFLICTS=""
for PORT in 7681 8080 8443; do
    if netstat -tuln 2>/dev/null | grep -q ":$PORT "; then
        CONFLICTS="$CONFLICTS $PORT"
    fi
done

if [ -z "$CONFLICTS" ]; then
    echo -e "${GREEN}[OK] All required ports free${NC}"
else
    echo -e "${RED}[FAIL] Port conflict detected on ports:$CONFLICTS${NC}"
    echo "       Please stop host services occupying these ports before running setup."
    FAILURES=$((FAILURES + 1))
fi

# 5. IP Forwarding Check
echo -n "[5/5] Checking Linux Kernel IP Forwarding... "
IP_FWD=$(sysctl -n net.ipv4.ip_forward 2>/dev/null || echo "0")
if [ "$IP_FWD" -eq 1 ]; then
    echo -e "${GREEN}[OK] Kernel routing enabled${NC}"
else
    echo -e "${YELLOW}[NOTE] IP Forwarding disabled. ./setup.sh will enable it automatically.${NC}"
fi

echo -e "${BLUE}======================================================================${NC}"
if [ "$FAILURES" -eq 0 ]; then
    echo -e "${GREEN}[✓] System passed pre-flight checks! Ready to run: sudo ./setup.sh${NC}"
else
    echo -e "${RED}[!] Diagnostic found $FAILURES critical issue(s). Address them before deploying.${NC}"
fi
echo -e "${BLUE}======================================================================${NC}\n"
