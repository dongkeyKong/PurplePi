import socket
import threading
import json
import time

LOG_FILE = "/var/log/suricata/honeypot.log"

def log_event(ip, event_type, details):
    entry = {
        "timestamp": time.strftime("%Y-%m-%d %H:%M:%S"),
        "event_type": "honeypot_interaction",
        "src_ip": ip,
        "type": event_type,
        "details": details
    }
    print(f"[HONEYPOT ALERT] {json.dumps(entry)}")
    try:
        with open(LOG_FILE, "a") as f:
            f.write(json.dumps(entry) + "\n")
    except Exception:
        pass

def handle_client(client_socket, client_address):
    src_ip = client_address[0]
    log_event(src_ip, "connection", "Canary SSH Port 2222 probed")
    try:
        # Send SSH banner simulation
        client_socket.sendall(b"SSH-2.0-OpenSSH_8.9p1 Ubuntu-3ubuntu0.6\r\n")
        client_socket.settimeout(5)
        data = client_socket.recv(1024)
        if data:
            log_event(src_ip, "credentials_attempt", data.decode(errors="ignore").strip())
        client_socket.sendall(b"Permission denied (publickey,password).\r\n")
    except Exception:
        pass
    finally:
        client_socket.close()

def main():
    server = socket.socket(socket.AF_INET, socket.SOCK_STREAM)
    server.setsockopt(socket.SOL_SOCKET, socket.SO_REUSEADDR, 1)
    server.bind(("0.0.0.0", 2222))
    server.listen(10)
    print("[*] Canary SSH Honeypot listening on port 2222...")
    while True:
        client, addr = server.accept()
        t = threading.Thread(target=handle_client, args=(client, addr))
        t.daemon = True
        t.start()

if __name__ == "__main__":
    main()
