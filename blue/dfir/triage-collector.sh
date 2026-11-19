#!/usr/bin/env bash
set -e

TIMESTAMP=$(date +"%Y%m%d_%H%M%S")
CASE_NAME="case_evidence_${TIMESTAMP}"
TRIAGE_DIR="./logs/triage/${CASE_NAME}"
ARCHIVE_NAME="./logs/triage/${CASE_NAME}.tar.gz"

mkdir -p "$TRIAGE_DIR"

echo "========================================================================"
echo " 🕵️ DFIR Live Endpoint Triage Collector"
echo " Acquiring volatile forensic artifacts across lab target containers..."
echo " Case ID: $CASE_NAME"
echo "========================================================================"

echo "[1/5] Collecting active system processes and tree..."
docker exec blue-web ps auxf > "$TRIAGE_DIR/web_processes.txt" 2>&1 || true
docker exec blue-dc ps auxf > "$TRIAGE_DIR/dc_processes.txt" 2>&1 || true

echo "[2/5] Collecting open network sockets and active connections..."
docker exec blue-web netstat -tulnp > "$TRIAGE_DIR/web_netstat.txt" 2>&1 || true
docker exec blue-dc netstat -tulnp > "$TRIAGE_DIR/dc_netstat.txt" 2>&1 || true

echo "[3/5] Extracting volatile shell histories & executed commands..."
docker exec blue-web sh -c "cat /root/.ash_history /root/.bash_history 2>/dev/null" > "$TRIAGE_DIR/web_shell_history.txt" || true

echo "[4/5] Extracting authentication & system logs..."
cp -r logs/suricata "$TRIAGE_DIR/suricata_logs" 2>/dev/null || true

echo "[5/5] Packaging forensic bundle and generating SHA256 integrity hash..."
tar -czf "$ARCHIVE_NAME" -C "./logs/triage" "$CASE_NAME"
sha256sum "$ARCHIVE_NAME" > "${ARCHIVE_NAME}.sha256"

rm -rf "$TRIAGE_DIR"

echo ""
echo "========================================================================"
echo "[✓] Forensic Evidence Package Created: $ARCHIVE_NAME"
echo "[✓] Evidence Integrity Hash: $(cat "${ARCHIVE_NAME}.sha256")"
echo "========================================================================"
