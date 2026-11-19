import time
import json
import os
import subprocess
import ipaddress

EVE_LOG = "/var/log/suricata/eve.json"
CONTAINED_IPS = set()

# High-severity alert signatures that trigger automatic firewall containment
CRITICAL_TRIGGERS = [
    "RANSOMWARE ACTIVITY DETECTED",
    "CRITICAL DOMAIN BREACH",
    "EDGE PERIMETER EXPLOIT"
]

# Strict isolation safeguard: ONLY drop IPs within the Red container subnet!
# Never drop LAN/WAN, router, or loopback traffic.
INTERNAL_RED_SUBNET = ipaddress.ip_network("172.20.10.0/24")

def block_ip(ip_str):
    if not ip_str or ip_str in CONTAINED_IPS:
        return
    try:
        ip_obj = ipaddress.ip_address(ip_str)
        if ip_obj not in INTERNAL_RED_SUBNET:
            print(f"[!] SAFETY GUARD: Refusing to block {ip_str} (Outside internal lab range 172.20.10.0/24)")
            return
    except ValueError:
        return

    print(f"\n[🚨 SOAR AUTO-RESPONSE] High-Severity Attack Detected! Quarantining IP: {ip_str}...")
    try:
        # Injects iptables rule into DOCKER-USER chain to specifically isolate the attacker container
        subprocess.run(["iptables", "-I", "DOCKER-USER", "-s", ip_str, "-j", "DROP"], check=True)
        CONTAINED_IPS.add(ip_str)
        print(f"[🛡️ SOAR SUCCESS] Container {ip_str} safely quarantined inside lab boundary.")
    except Exception as e:
        print(f"[!] SOAR Error applying iptables rule: {e}")

def monitor_alerts():
    print("[*] SOAR Auto-Containment Engine running with Strict Subnet Safety Guards...")
    if not os.path.exists(EVE_LOG):
        while not os.path.exists(EVE_LOG):
            time.sleep(2)

    with open(EVE_LOG, "r") as f:
        f.seek(0, 2)
        while True:
            line = f.readline()
            if not line:
                time.sleep(1)
                continue
            try:
                data = json.loads(line.strip())
                if data.get("event_type") == "alert":
                    signature = data.get("alert", {}).get("signature", "")
                    src_ip = data.get("src_ip", "")
                    for trigger in CRITICAL_TRIGGERS:
                        if trigger in signature:
                            block_ip(src_ip)
            except Exception:
                pass

if __name__ == "__main__":
    monitor_alerts()
