#!/bin/bash
set -e

# Setup route to Blue network through host gateway
ip route add 172.20.20.0/24 via 172.20.10.1 2>/dev/null || true

cat << 'EOF'
======================================================================
  ____           _   __     __   ____  _                _     
 |  _ \ ___   __| |  \ \   / /  | __ )| |_   _  ___    | |    __ _ _ __  
 | |_) / _ \ / _` |   \ \ / /   |  _ \| | | | |/ _ \   | |   / _` | '_ \ 
 |  _ <  __/| (_| |    \ V /    | |_) | | |_| |  __/   | |__| (_| | |_) |
 |_| \_\___| \__,_|     \_/     |____/|_|\__,_|\___|   |_____\__,_| .__/ 
                                                                  |_|    
 Red Team Operator Terminal (Kali Linux ARM64 Native)
 Target Blue Domain: PURPLE.LAB (172.20.20.10)
 Target Web App:     http://172.20.20.20 (or host:8080)
 
 [!] Launch Interactive Scenarios Menu by typing:
     /workspace/choose-scenario.sh
======================================================================
EOF

# Start web terminal server on port 7681
exec ttyd -p 7681 -t fontSize=16 -t theme='{"background": "#1e1e1e"}' bash
