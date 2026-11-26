import socket
import threading
import json
import time
import os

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
        os.makedirs(os.path.dirname(LOG_FILE), exist_ok=True)
        with open(LOG_FILE, "a") as f:
            f.write(json.dumps(entry) + "\n")
    except Exception as e:
        print(f"[!] Honeypot log error: {e}")

def handle_client(client_socket, client_address):
    src_ip = client_address[0]
    log_event(src_ip, "connection", f"Canary SSH port 2222 probed from {src_ip}:{client_address[1]}")
    try:
        # Send standard RFC OpenSSH banner
        client_socket.sendall(b"SSH-2.0-OpenSSH_8.9p1 Ubuntu-3ubuntu0.6\r\n")
        client_socket.settimeout(6)
        
        # Read initial packet / client version string
        data = client_socket.recv(2048)
        if data:
            # Clean non-printable bytes safely
            clean_str = "".join([c if (32 <= ord(c) < 127) else f"\\x{ord(c):02x}" for c in data.decode("latin1", errors="replace")])
            log_event(src_ip, "client_payload", clean_str[:120])
            
        # Send generic SSH auth failure notice
        client_socket.sendall(b"Permission denied (publickey,password).\r\n")
    except socket.timeout:
        pass
    except Exception as e:
        log_event(src_ip, "error", str(e))
    finally:
        try:
            client_socket.shutdown(socket.SHUT_RDWR)
        except Exception:
            pass
        client_socket.close()

def main():
    server = socket.socket(socket.AF_INET, socket.SOCK_STREAM)
    server.setsockopt(socket.SOL_SOCKET, socket.SO_REUSEADDR, 1)
    try:
        server.bind(("0.0.0.0", 2222))
        server.listen(25)
        print("[*] Canary SSH Honeypot listening on 0.0.0.0:2222...")
        while True:
            client, addr = server.accept()
            t = threading.Thread(target=handle_client, args=(client, addr))
            t.daemon = True
            t.start()
    except Exception as e:
        print(f"[!] Honeypot critical server failure: {e}")
    finally:
        server.close()

if __name__ == "__main__":
    main()
